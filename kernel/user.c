#include "user.h"
#include "hello_bin.h"
#include "echo_bin.h"
#include "vmm.h"
#include "pmm.h"
#include "heap.h"
#include "console.h"
#include "proc.h"
#include "vfs.h"
#include "lnxabi.h"
#include "types.h"

// Ring3 用户程序加载与往返（v0.6.11 起任务式切换）：
//   进入：enter_user_mode（汇编 iret 到 Ring3）
//   返回：用户 int 0x80 SYS_EXIT 时 handler 直接 switch_to 切回 shell 任务
// 程序来源（v0.6.12 P3 ELF loader）：
//   1) 内置表（裸机器码内嵌：hello/echo）
//   2) RAMFS ELF 文件（/bin/<name>.elf 或 `user <path>` 直给；ELF32 i386 EXEC）

#define USER_CODE_VIRT 0x00400000u
#define USER_STACK_TOP 0xBFFFFFF0u // 栈页 0xBFFFF000（用户空间顶）
#define USER_VIRT_LIMIT 0xBFFFE000u // 用户段上限（栈页之下）

typedef struct {
    const char* name;
    const unsigned char* bin;
    uint32_t size;
} user_prog_t;

static const user_prog_t k_progs[] = {
    { "hello", hello_bin, HELLO_BIN_SIZE },
    { "echo",  echo_bin,  ECHO_BIN_SIZE  },
};
#define PROG_COUNT (sizeof(k_progs) / sizeof(k_progs[0]))

static volatile int g_in_user = 0;
static int g_lnxabi = 0;   // v0.6.23：所有 RAMFS ELF 统一 Linux ABI；裸内置程序走旧号段
static int g_exit_code = 0;
// 本次运行登记的 (虚拟页, 物理页) 对——退出后 user_cleanup 统一回收。
// ELF 段可跨多页，单 code/stack 变量不再够用（v0.6.12 防泄漏扩展）
#define USER_PAGES_MAX 128
static uint32_t g_map_virt[USER_PAGES_MAX];
static uint32_t g_map_phys[USER_PAGES_MAX];
static int g_map_n = 0;

// 汇编（boot/enter_user.asm）写入的内核恢复点与 GPR 镜像
//（顺序对齐 pushad: edi,esi,ebp,orig_esp,ebx,edx,ecx,eax）
uint32_t user_resume_eip = 0;
uint32_t user_resume_esp = 0;
uint32_t user_gpr_mirror[8] = {0};

extern void enter_user_mode(uint32_t entry, uint32_t stack);

// ---- 页登记/映射/回收（统一走这里，保证 cleanup 全量回收） ----
int map_user_page(uint32_t virt) {
    if (g_map_n >= USER_PAGES_MAX) return -1;
    // 注意：不能用 vmm_translate 做"已映射复用"——vmm_init 建了 128MB
    // 恒等映射，任何用户地址的 PTE 都 present（U/S=0），复用会跳过
    // 用户页映射 → Ring3 取指 #PF(err=5)（v0.6.13 实测）。必须强制覆盖。
    uint32_t phys = (uint32_t)pmm_alloc_page();
    if (!phys || phys >= VMM_LINEAR_LIMIT) return -1;
    // 清零（pmm 页含旧数据；BSS 语义与未覆盖区都需要零页）
    uint8_t* kp = (uint8_t*)phys;
    for (uint32_t j = 0; j < PAGE_SIZE; j++) kp[j] = 0;
    if (vmm_map_page(virt, phys, 1) != 0) { pmm_free_page((void*)phys); return -1; }
    g_map_virt[g_map_n] = virt;
    g_map_phys[g_map_n] = phys;
    g_map_n++;
    return 0;
}

static void user_pages_reset(void) {
    g_map_n = 0;
}

// ---- 最小 ELF32 i386 EXEC 加载器（P3，流式） ----
// 从 RAMFS 节点直接读（vfs_read_at 分块），不做大缓冲——堆单块连续
// 分配上限小（~8KB），ELF 8KB+ 无法整块 kmalloc。
// 头/段头读栈缓冲，段数据按页直读物理页（1:1 可写）。
// BSS 清零由零页语义提供。入口返回 e_entry。
static int elf_load_user(fs_node_t* f, uint32_t* out_entry) {
    uint8_t hdr[52];
    if (f->size < 52) return -1;
    if (vfs_read_raw_at(f, 0, (char*)hdr, 52) != 52) return -1;
    if (hdr[0] != 0x7F || hdr[1] != 'E' || hdr[2] != 'L' || hdr[3] != 'F') return -1;
    if (hdr[4] != 1 || hdr[5] != 1) return -1;             // ELF32 / 2's complement LE
    uint16_t e_type    = (uint16_t)(hdr[16] | (hdr[17] << 8));
    uint16_t e_machine = (uint16_t)(hdr[18] | (hdr[19] << 8));
    if (e_type != 2 || e_machine != 3) return -1;          // EXEC / i386
    uint32_t e_entry     = *(const uint32_t*)(hdr + 24);
    uint32_t e_phoff     = *(const uint32_t*)(hdr + 28);
    uint16_t e_phentsize = *(const uint16_t*)(hdr + 42);
    uint16_t e_phnum     = *(const uint16_t*)(hdr + 44);
    if (e_phentsize < 32 || e_phnum > 16) return -1;
    if (e_phoff + (uint32_t)e_phnum * e_phentsize > f->size) return -1;
    if (!e_entry || e_entry < 0x1000u || e_entry >= USER_VIRT_LIMIT) return -1;
    uint32_t image_end = 0;

    for (uint16_t i = 0; i < e_phnum; i++) {
        uint8_t ph[32];
        if (vfs_read_raw_at(f, e_phoff + (uint32_t)i * e_phentsize, (char*)ph, 32) != 32) return -1;
        uint32_t p_type   = *(const uint32_t*)(ph + 0);
        if (p_type != 1) continue;                          // 只加载 PT_LOAD
        uint32_t p_offset = *(const uint32_t*)(ph + 4);
        uint32_t p_vaddr  = *(const uint32_t*)(ph + 8);
        uint32_t p_filesz = *(const uint32_t*)(ph + 16);
        uint32_t p_memsz  = *(const uint32_t*)(ph + 20);
        if (p_vaddr < 0x1000u || p_memsz == 0) return -1;
        if (p_vaddr + p_memsz > USER_VIRT_LIMIT) return -1;
        if (p_offset > f->size || p_filesz > f->size - p_offset) return -1;
        if (p_vaddr + p_memsz > image_end) image_end = p_vaddr + p_memsz;

        for (uint32_t off = 0; off < p_memsz; off += PAGE_SIZE) {
            uint32_t va = (p_vaddr + off) & ~0xFFFu;
            if (map_user_page(va) != 0) return -1;
            uint32_t pa = vmm_translate(va);
            uint32_t page_off = (p_vaddr + off) - va;
            uint32_t can = PAGE_SIZE - page_off;
            if (off + can > p_filesz) can = (p_filesz > off) ? (p_filesz - off) : 0;
            if (!can) continue;
            // 文件数据 → 物理页（1:1 可写），跨块由 vfs_read_at 处理
            if (vfs_read_raw_at(f, p_offset + off, (char*)(pa + page_off), can) != (int)can)
                return -1;
        }
    }
    *out_entry = e_entry;
    // Linux ABI：brk 从最高 PT_LOAD 的末端起，不能覆盖程序段
    lnxabi_set_image_end(image_end);
    return 0;
}

int user_is_lnxabi(void) { return g_lnxabi; }

int user_start(const char* name) {
    if (g_in_user) return -1;
    g_lnxabi = 0;

    uint32_t entry = USER_CODE_VIRT;
    const user_prog_t* prog = &k_progs[0]; // 缺省 hello
    int found = 0;
    if (name && *name) {
        for (uint32_t i = 0; i < PROG_COUNT; i++) {
            const char* a = k_progs[i].name;
            const char* b = name;
            int eq = 1;
            while (*a || *b) { if (*a != *b) { eq = 0; break; } a++; b++; }
            if (eq) { prog = &k_progs[i]; found = 1; break; }
        }
    }
    user_pages_reset();

    if (found) {
        // 内置裸机器码：单段平铺到 USER_CODE_VIRT（原路径不变）
        for (uint32_t off = 0; off < prog->size; off += PAGE_SIZE) {
            if (map_user_page(USER_CODE_VIRT + off) != 0) {
                console_puts("[USER] map user code failed\n");
                return -1;
            }
        }
        for (uint32_t i = 0; i < prog->size; i++) {
            uint32_t va = (USER_CODE_VIRT + i) & ~0xFFFu;
            uint32_t pa = vmm_translate(va);
            ((uint8_t*)pa)[(USER_CODE_VIRT + i) - va] = prog->bin[i];
        }
    } else {
        // P3：RAMFS ELF——/bin/<name>.elf，或 name 以 '/' 开头时直接当路径
        char path[64];
        const char* n = (name && *name) ? name : "hello.elf";
        uint32_t pi = 0;
        if (n[0] != '/') {
            const char* pre = "/bin/";
            while (*pre && pi < sizeof(path) - 1) path[pi++] = *pre++;
        }
        while (*n && pi < sizeof(path) - 2) path[pi++] = *n++;
        // v0.6.28：大小写不敏感后缀检测 + 多候选查找
        // installmnt 从 FAT 装入的文件名可能是 MYTOOL.ELF（大写后缀）
        int haself = pi > 4 && path[pi-4] == '.'
                   && (path[pi-3] | 32) == 'e' && (path[pi-2] | 32) == 'l'
                   && (path[pi-1] | 32) == 'f';
        if (!haself && pi + 4 < sizeof(path)) {
            path[pi++] = '.'; path[pi++] = 'e'; path[pi++] = 'l'; path[pi++] = 'f';
        }
        path[pi] = '\0';

        fs_node_t* f = vfs_resolve(path);
        if (!f) {
            // 大小写不敏感查找：全路径转小写再试
            char lower[64];
            for (uint32_t k = 0; k <= pi && k < sizeof(lower); k++) {
                char ch = path[k];
                lower[k] = (ch >= 'A' && ch <= 'Z') ? (char)(ch + 32) : ch;
            }
            lower[sizeof(path)-1] = '\0';
            f = vfs_resolve(lower);
            if (f) { for (uint32_t k = 0; k <= pi; k++) path[k] = lower[k]; }
        }
        if (!f || (f->flags & 1) || f->size < 52 || f->size > 32 * 1024) {
            console_puts("[USER] unknown program / not found: ");
            console_puts(path);
            console_puts(" (try hello / echo)\n");
            return -1;
        }
        int r = elf_load_user(f, &entry);
        if (r != 0) {
            console_puts("[USER] invalid or unsupported ELF: ");
            console_puts(path);
            console_puts("\n");
            return -1;
        }
        console_puts("[USER] ELF loaded from ");
        console_puts(path);
        console_puts("\n");
        g_lnxabi = 1;   // Linux ABI 程序：syscall 走 lnxabi_handler
    }

    // 用户栈页（映射到用户空间顶）
    if (map_user_page(USER_STACK_TOP & ~0xFFFu) != 0) {
        console_puts("[USER] no memory for user stack\n");
        return -1;
    }

    console_puts("[USER] launching Ring3 at ");
    console_puthex32(entry);
    console_puts(" (stack 0xBFFFF000)...\n");
    g_in_user = 1;
    g_exit_code = 0;

    // 进入 Ring3；SYS_EXIT 时 handler 直接 switch_to 切回 shell 任务
    enter_user_mode(entry, USER_STACK_TOP);

    // 防御路径（协作式切换下不可达）：
    g_in_user = 0;
    return 0;
}

void user_exit_return(registers_t* regs) {
    if (!g_in_user) return; // 非用户态的 SYS_EXIT 忽略
    g_exit_code = (int)regs->ebx;
    g_in_user = 0;
    console_puts("[USER] program exited with code ");
    console_put_dec((uint32_t)g_exit_code);
    console_puts(".\n");
    console_flush();
    // 任务式切换回 shell：标 ZOMBIE 后 switch_to，本调用不返回
    proc_notify_exit(g_exit_code);
}

// 退出后回收用户全部页（映射解除+物理页归还）。
// v0.6.19：由终结路径统一调用（notify_exit / notify_crash / kill）。
// ★同时清 g_in_user——崩溃/kill 路径不经过 user_exit_return，若不清，
// 标志残留导致后续 user_start 无声失败（spin/hello 全部 exit=-2 实锤）。
void user_cleanup(void) {
    g_in_user = 0;
    extern void lnxabi_task_cleanup(void);
    lnxabi_task_cleanup();
    for (int i = 0; i < g_map_n; i++) {
        uint32_t p = vmm_unmap_page(g_map_virt[i]);
        if (p) pmm_free_page((void*)p);
    }
    g_map_n = 0;
}
