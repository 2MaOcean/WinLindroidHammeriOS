#include "lnxabi.h"
#include "console.h"
#include "input.h"
#include "vfs.h"
#include "user.h"
#include "heap.h"
#include "types.h"

// user.c 的用户页登记映射（brk/mmap2 扩展用户地址空间用）
extern int map_user_page(uint32_t virt);

// v0.6.23 Linux 应用兼容层。
//
// ABI：int 0x80，eax=调用号，ebx/ecx/edx/esi/edi/ebp 依次传参。
// 本内核一直用 int 0x80 + Ring3 门——机制与 Linux i386 相同，
// 差别只在"调用号 → 语义"的映射表，这里按 Linux 定义实现。
//
// 用户内存访问：内核 1:1 恒等映射（<128MB 静态区），Ring0 直接
// 解引用用户 VA 即物理 RAM——无需 copyin/copyout。
//
// 用户堆（brk/mmap2）：从 0x08000000 起（恒等区内、代码 0x400000 之后），
// 页粒度 map_user_page 登记，任务终结时随 user_cleanup 全量回收。

// brk 起点由 ELF 映像末端决定（真实 Linux 程序常链接到 0x08048000，
// 固定在 0x08000000 会让堆向程序段生长并覆盖它）。
#define LNX_BRK_LIMIT 0x20000000u
#define LNX_MMAP_TOP  0x80000000u

static uint32_t g_brk_base = 0;             // 当前程序映像末端（页对齐）
static uint32_t g_brk = 0;                  // 当前 program break
static uint32_t g_mmap_top = LNX_MMAP_TOP;  // mmap 从高往低，远离映像/栈
static volatile int g_stdin_wait = 0;       // Linux 程序正阻塞在 read(0)

// shell 只在 Linux 程序真正等待标准输入时让出键盘/串口；
// 纯计算或 spin 等程序仍可正常抢占并响应 kill。
int lnxabi_stdin_waiting(void) { return g_stdin_wait; }

// ---------------- fd 表 ----------------
// 0/1/2 = 控制台（stdin/stdout/stderr），3+ = VFS 文件。
// 单用户任务内核（同一时刻一个进程），fd 表全局即可。
typedef struct {
    fs_node_t* node;    // 打开的 VFS 节点（0 = 槽空闲）
    uint32_t   off;     // 读写偏移
} lfd_t;
static lfd_t g_fds[16];

static uint32_t klen_ext(const char* s) {
    uint32_t n = 0; while (s[n]) n++; return n;
}

static void fd_table_reset(void) {
    for (int i = 0; i < 16; i++) g_fds[i].node = 0;
}

static int fd_alloc(fs_node_t* n) {
    for (int i = 3; i < 16; i++) {
        if (!g_fds[i].node) {
            g_fds[i].node = n;
            g_fds[i].off = 0;
            return i;
        }
    }
    return -1;
}

// Linux open flags（只实现用到的位）
#define LNX_O_CREAT   0x40u
#define LNX_O_TRUNC   0x200u
#define LNX_O_APPEND  0x400u

// ---------------- 各系统调用 ----------------

// write(fd, buf, len)：fd 1/2 → 控制台；fd 3+ → VFS 节点
static uint32_t sys_write(uint32_t fd, uint32_t ubuf, uint32_t len) {
    if (fd == 1 || fd == 2) {
        if (!ubuf || len > 65536) return (uint32_t)-9;  // -EFAULT
        const char* p = (const char*)(unsigned long)ubuf;
        for (uint32_t i = 0; i < len; i++) console_putc(p[i]);
        return len;
    }
    if (fd >= 3 && fd < 16 && g_fds[fd].node) {
        lfd_t* f = &g_fds[fd];
        if (!ubuf || len > 65536) return (uint32_t)-9;
        // 简化写：整文件覆盖式写需要 write_at——这里用
        // "读旧前缀 + 新数据 + 旧后缀"拼装后 vfs_write（文件小场景足够）
        uint32_t total = f->off + len;
        if (f->node->size > total) total = f->node->size;
        static char wbuf[32768];
        if (total > sizeof(wbuf)) return (uint32_t)-9;
        uint32_t old = vfs_read_at(f->node, 0, wbuf, f->off + 1);
        (void)old;
        // 读出的内容只保留 f->off 前缀（vfs_read_at 会在末尾补 \0，
        // 直接按字节拷新数据更稳）
        const char* src = (const char*)(unsigned long)ubuf;
        for (uint32_t i = 0; i < len; i++) wbuf[f->off + i] = src[i];
        // 后缀保留：旧文件 off+len 之后的部分。
        // 必须静态分配：任务1 的内核栈仅 8KB，栈上放 16KB 会越界。
        static char tail[16384];
        uint32_t tailn = 0;
        if (f->node->size > f->off + len) {
            tailn = f->node->size - (f->off + len);
            if (tailn > sizeof(tail)) tailn = sizeof(tail);
            vfs_read_at(f->node, f->off + len, tail, tailn + 1);
        }
        for (uint32_t i = 0; i < tailn; i++) wbuf[f->off + len + i] = tail[i];
        int rc = vfs_write(f->node, wbuf, f->off + len + tailn);
        if (rc != VFS_OK) return (uint32_t)-5;  // -EIO
        f->off += len;
        return len;
    }
    return (uint32_t)-9;  // -EBADF
}

// read(fd, buf, len)：fd 0 → 控制台（阻塞逐字节）；fd 3+ → VFS 节点
static uint32_t sys_read(uint32_t fd, uint32_t ubuf, uint32_t len) {
    if (fd == 0) {
        if (!ubuf || len == 0) return 0;
        g_stdin_wait = 1;
        char* p = (char*)(unsigned long)ubuf;
        uint32_t n = 0;
        for (uint32_t i = 0; i < len; i++) {
            char c;
            // 阻塞等字符：本路径运行于 int 0x80 handler（stub 已 cli），
            // 直接 hlt 会把中断永久关死（read 卡死实证）。先开中断再
            // 睡眠，IRQ4/PIT 任一中断到达即唤醒并继续取输入。
            while ((c = input_getchar()) == 0) __asm__ volatile("sti; hlt");
            if (c == '\r') c = '\n';
            p[n++] = c;
            if (c == '\n') break;   // 行语义：读到换行为止
        }
        g_stdin_wait = 0;
        return n;
    }
    if (fd >= 3 && fd < 16 && g_fds[fd].node) {
        lfd_t* f = &g_fds[fd];
        if (!ubuf || len > 65536) return (uint32_t)-9;
        int got = vfs_read_at(f->node, f->off, (char*)(unsigned long)ubuf, len + 1);
        if (got <= 0) return 0;      // EOF
        if ((uint32_t)got > len) got = (int)len;
        f->off += (uint32_t)got;
        return (uint32_t)got;
    }
    return (uint32_t)-9;  // -EBADF
}

// open(path, flags, mode)：VFS resolve（O_CREAT 时不存在则建）
static uint32_t sys_open(uint32_t upath, uint32_t flags, uint32_t mode) {
    (void)mode;
    if (!upath) return (uint32_t)-9;
    const char* path = (const char*)(unsigned long)upath;
    if (!path[0] || klen_ext(path) >= 78) return (uint32_t)-20; // -ENOTDIR 简化
    fs_node_t* f = vfs_resolve_link(path);
    if (!f) {
        if (flags & LNX_O_CREAT) {
            int rc = vfs_create(path, VFS_FILE, &f);
            if (rc != VFS_OK || !f) return (uint32_t)-2;  // -ENOENT
        } else {
            return (uint32_t)-2;  // -ENOENT
        }
    }
    if (f->flags != VFS_FILE) return (uint32_t)-21;  // -EISDIR
    if (flags & LNX_O_TRUNC) vfs_write(f, "", 0);
    int fd = fd_alloc(f);
    if (fd < 0) return (uint32_t)-23;  // -EMFILE
    if (flags & LNX_O_APPEND) g_fds[fd].off = f->size;
    return (uint32_t)fd;
}

static uint32_t sys_close(uint32_t fd) {
    if (fd < 3 || fd >= 16 || !g_fds[fd].node) return (uint32_t)-9;
    g_fds[fd].node = 0;
    return 0;
}

// lseek(fd, offset, whence)：更新 fd 偏移，返回新位置。
static uint32_t sys_lseek(uint32_t fd, uint32_t off, uint32_t whence) {
    if (fd < 3 || fd >= 16 || !g_fds[fd].node) return (uint32_t)-9; // -EBADF
    lfd_t* f = &g_fds[fd];
    int64_t base;
    if (whence == 0) base = 0;                       // SEEK_SET
    else if (whence == 1) base = (int64_t)f->off;    // SEEK_CUR
    else if (whence == 2) base = (int64_t)f->node->size; // SEEK_END
    else return (uint32_t)-22;                       // -EINVAL
    int64_t pos = base + (int32_t)off;
    if (pos < 0 || pos > 0x7FFFFFFFll) return (uint32_t)-22;
    f->off = (uint32_t)pos;
    return f->off;
}

// brk(addr)：0 = 查询；addr 扩展/收缩 break（页粒度映射）
static uint32_t sys_brk(uint32_t addr) {
    if (addr == 0) return g_brk;
    if (addr < g_brk_base) return g_brk;
    if (addr > LNX_BRK_LIMIT) return g_brk;
    // 页粒度扩展：[旧页界, 新页界) 补映射
    uint32_t old_top = (g_brk + 4095u) & ~4095u;
    uint32_t new_top = (addr + 4095u) & ~4095u;
    if (new_top > old_top) {
        for (uint32_t va = old_top; va < new_top; va += 4096u) {
            if (map_user_page(va) != 0) return g_brk;  // 内存不足：brk 不动
        }
    }
    g_brk = addr;
    return g_brk;   // Linux 语义：成功返回新 break，失败返回原 break
}

// mmap2 匿名页：从 mmap 区顶端向下分配（不回收细粒度，任务终结统一回收）
static uint32_t sys_mmap2(uint32_t len) {
    uint32_t pages = (len + 4095u) / 4096u;
    if (pages == 0 || len > 4096u * 1024u) return (uint32_t)-12; // -ENOMEM
    uint32_t addr = g_mmap_top - pages * 4096u;
    if (addr < g_brk) return (uint32_t)-12;
    for (uint32_t va = 0; va < pages * 4096u; va += 4096u) {
        if (map_user_page(addr + va) != 0) return (uint32_t)-12;
    }
    g_mmap_top = addr;
    return addr;
}

static uint32_t sys_uname(uint32_t ubuf) {
    if (!ubuf) return (uint32_t)-14;  // -EFAULT
    // struct utsname：6 个 65 字节字段
    char* u = (char*)(unsigned long)ubuf;
    const char* f0 = "WLH-Linux";        // sysname（声明 Linux 兼容）
    const char* f1 = "wlhios";           // nodename
    const char* f2 = "0.6.23";           // release
    const char* f3 = "#1 SMP";           // version
    const char* f4 = "i686";             // machine
    const char* f5 = "(none)";           // domainname
    const char* fs[6] = { f0, f1, f2, f3, f4, f5 };
    for (int i = 0; i < 6; i++) {
        char* d = u + (unsigned long)i * 65u;
        const char* s = fs[i];
        uint32_t n = 0;
        while (s[n]) { d[n] = s[n]; n++; }
        d[n] = 0;
        for (uint32_t k = n + 1; k < 65u; k++) d[k] = 0;
    }
    return 0;
}

// ---------------- 分发表 ----------------
void lnxabi_handler(registers_t* regs) {
    switch (regs->eax) {
    case 1:    // exit
    case 252:  // exit_group
        user_exit_return(regs);   // 不返回（切回 shell）
        regs->eax = 0;
        break;
    case 4:    // write(fd, buf, len)
        regs->eax = sys_write(regs->ebx, regs->ecx, regs->edx);
        break;
    case 3:    // read(fd, buf, len)
        regs->eax = sys_read(regs->ebx, regs->ecx, regs->edx);
        break;
    case 5:    // open(path, flags, mode)
        regs->eax = sys_open(regs->ebx, regs->ecx, regs->edx);
        break;
    case 6:    // close(fd)
        regs->eax = sys_close(regs->ebx);
        break;
    case 19:   // lseek(fd, offset, whence)
        regs->eax = sys_lseek(regs->ebx, regs->ecx, regs->edx);
        break;
    case 45:   // brk
        regs->eax = sys_brk(regs->ebx);
        break;
    case 192:  // mmap2（匿名页；old_mmap 90 的聚合参数布局不同，不冒称支持）
        regs->eax = sys_mmap2(regs->ecx);   // len 在 ecx（arg2）
        break;
    case 91:   // munmap
        regs->eax = 0;
        break;
    case 20:   // getpid
        regs->eax = 1;
        break;
    case 13:   // time(tloc)
        regs->eax = 0;
        if (regs->ebx) *(uint32_t*)(unsigned long)regs->ebx = 0;
        break;
    case 122:  // uname
        regs->eax = sys_uname(regs->ebx);
        break;
    default:
        regs->eax = (uint32_t)-38;  // -ENOSYS
        break;
    }
}

// ELF 映像末端（最高 PT_LOAD 的 vaddr+memsz）决定 brk 起点。
void lnxabi_set_image_end(uint32_t end) {
    g_brk_base = (end + 4095u) & ~4095u;
    g_brk = g_brk_base;
    g_mmap_top = LNX_MMAP_TOP;
}

// 任务终结：重置 fd 表与 brk/mmap（页由 user_cleanup 统一回收）
void lnxabi_task_cleanup(void) {
    g_stdin_wait = 0;
    fd_table_reset();
    g_brk = g_brk_base;
    g_mmap_top = LNX_MMAP_TOP;
}
