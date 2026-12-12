#include "vfs.h"
#include "heap.h"
#include "console.h"
#include "ata.h"     // v0.6.17：设备节点读写路由到 ATA
#ifndef WLH_MINIMAL
#include "hello_elf_bin.h"   // 仅 i386 构建（arm64 无 ELF loader，WLH_MINIMAL 跳过）
#include "echo_elf_bin.h"
#include "spin_elf_bin.h"
#include "bad_elf_bin.h"
#include "lnx_elf_bin.h"
#endif

// RAMFS：内存文件系统（内核重启即失）。
// v0.3.2 重构：文件数据改为 512B 块链——
//   旧版 append 需整文件 realloc（50 次追加 = 50 次大块搬移 + 堆碎片，
//   是大文件 cat 异常的最可疑根因）；现在追加只写尾块，O(1)。
// 错误细分：VFS_EEXIST / VFS_ENOCAP / VFS_EOWNER / VFS_ENOMEM / VFS_EINVAL，
// 由 shell 输出精确原因并决定是否写审计日志。

static fs_node_t* root = 0;
static fs_node_t* cwd = 0;
#define PATH_MAX 128

// ---------- 小工具（内核无 libc） ----------
static void k_memcpy(char* d, const char* s, uint32_t n) {
    while (n--) *d++ = *s++;
}
static void k_strcpy(char* dest, const char* src, int max_len) {
    int i = 0;
    while (src[i] && i < max_len - 1) { dest[i] = src[i]; i++; }
    dest[i] = '\0';
}
static int k_streq(const char* a, const char* b) {
    while (*a && *b) { if (*a != *b) return 0; a++; b++; }
    return *a == *b;
}
static int k_strlen(const char* s) { int n = 0; while (s[n]) n++; return n; }

// ---------- 内部 ----------
static fs_node_t* new_node(const char* name, uint32_t flags) {
    fs_node_t* n = (fs_node_t*)kmalloc(sizeof(fs_node_t));
    if (!n) return 0;
    k_strcpy(n->name, name, VFS_MAX_NAME);
    n->flags = flags;
    n->size = 0;
    n->data = 0;
    n->owner = perm_get_level();
    n->dev_id = 0;
    n->parent = 0;
    n->first_child = 0;
    n->next_sibling = 0;
    return n;
}

// v0.6.17：从节点沿 parent 上溯拼出全路径（pwd 与相对 symlink 目标拼接用）
static uint32_t node_path(fs_node_t* n, char* buf, uint32_t buflen) {
    if (!buf || buflen == 0) return 0;
    const char* names[32];
    int depth = 0;
    while (n && n != root && depth < 32) {
        names[depth++] = n->name;
        n = n->parent;
    }
    uint32_t len = 0;
    buf[len++] = '/';
    for (int i = depth - 1; i >= 0 && len < buflen - 1; i--) {
        const char* s = names[i];
        while (*s && len < buflen - 1) buf[len++] = *s++;
        if (i > 0 && len < buflen - 1) buf[len++] = '/';
    }
    buf[len] = '\0';
    return len;
}

// 把节点挂到目录子链表尾（内核初始化专用，不做权限检查）
static void attach(fs_node_t* dir, fs_node_t* n) {
    n->parent = dir;
    if (!dir->first_child) { dir->first_child = n; return; }
    fs_node_t* t = dir->first_child;
    while (t->next_sibling) t = t->next_sibling;
    t->next_sibling = n;
}

// 释放整条数据块链
static void free_blocks(fs_block_t* b) {
    while (b) {
        fs_block_t* next = b->next;
        kfree(b);
        b = next;
    }
}

// 从块链上分配一个新块
static fs_block_t* alloc_block(void) {
    fs_block_t* b = (fs_block_t*)kmalloc(sizeof(fs_block_t));
    if (b) { b->next = 0; b->used = 0; }
    return b;
}

// 取文件最后一个数据块（append 用）
static fs_block_t* last_block(fs_block_t* b) {
    if (!b) return 0;
    while (b->next) b = b->next;
    return b;
}

// 内部：预置文件（init 专用，直接构建块链，不查权限——权限尚未初始化）
static int preset_file(fs_node_t* dir, const char* name, const uint8_t* data, uint32_t len) {
    fs_node_t* f = new_node(name, VFS_FILE);
    if (!f) return -1;
    f->owner = PERM_ROOT;
    fs_block_t* head = 0, *tail = 0;
    uint32_t off = 0, newsz = 0;
    while (off < len) {
        fs_block_t* b = (fs_block_t*)kmalloc(sizeof(fs_block_t));
        if (!b) { while (head) { fs_block_t* n = head->next; kfree(head); head = n; } return -1; }
        uint32_t can = len - off; if (can > VFS_BLOCK_SIZE) can = VFS_BLOCK_SIZE;
        for (uint32_t i = 0; i < can; i++) b->data[i] = data[off + i];
        b->used = can; b->next = 0;
        if (tail) tail->next = b; else head = b;
        tail = b; off += can; newsz += can;
    }
    f->data = head; f->size = newsz;
    attach(dir, f);
    return 0;
}

void vfs_init(void) {
    // 预置目录树：直接挂链构建（内核自身初始化，绕过用户态权限检查）
    root = new_node("/", VFS_DIR);
    root->owner = PERM_ROOT;   // 根目录属 Root：普通用户不能在 / 下建文件

    fs_node_t* home = new_node("home", VFS_DIR);
    home->owner = PERM_ROOT;
    attach(root, home);

    fs_node_t* user = new_node("user", VFS_DIR);
    user->owner = PERM_USER;   // /home/user 是 User 的家目录
    attach(home, user);

    // v0.6.17：root 的家目录 + srn 导航目录（Linux /root 语义）
    fs_node_t* roothome = new_node("root", VFS_DIR);
    roothome->owner = PERM_ROOT;
    attach(root, roothome);

    // v0.6.17：srn 导航目录——设备链接由 devfs_refresh_srn 实时填充；
    // 用户放入的文件就是本目录下的普通 RAMFS 文件
    fs_node_t* rsrn = new_node("srn", VFS_DIR);
    rsrn->owner = PERM_ROOT;
    attach(roothome, rsrn);

    fs_node_t* usrn = new_node("srn", VFS_DIR);
    usrn->owner = PERM_USER;   // /home/user/srn 是 User 的导航目录
    attach(user, usrn);

    // v0.6.17：/dev 设备目录（节点由 devfs_populate 按 ATA 扫描结果填充）
    fs_node_t* dev = new_node("dev", VFS_DIR);
    dev->owner = PERM_ROOT;
    attach(root, dev);

    fs_node_t* sys = new_node("system", VFS_DIR);
    sys->owner = PERM_ROOT;
    attach(root, sys);

    fs_node_t* tmp = new_node("tmp", VFS_DIR);
    tmp->owner = PERM_USER;
    attach(root, tmp);

    // P3：/bin 目录 + 预置 ELF 演示程序（`user hello.elf` 走 ELF loader）
    fs_node_t* bin = new_node("bin", VFS_DIR);
    bin->owner = PERM_ROOT;
    attach(root, bin);
#ifndef WLH_MINIMAL
    if (preset_file(bin, "hello.elf", hello_elf_bin, HELLO_ELF_BIN_SIZE) == 0)
        console_puts("[VFS] /bin/hello.elf preset (P3 ELF loader)\n");
    if (preset_file(bin, "echo.elf", echo_elf_bin, ECHO_ELF_BIN_SIZE) == 0)
        console_puts("[VFS] /bin/echo.elf preset\n");
    // v0.6.19 广义 P3 演示：抢占调度（spin 死循环）+ 异常回收（bad #UD）
    if (preset_file(bin, "spin.elf", spin_elf_bin, SPIN_ELF_BIN_SIZE) == 0)
        console_puts("[VFS] /bin/spin.elf preset (preempt demo)\n");
    if (preset_file(bin, "bad.elf", bad_elf_bin, BAD_ELF_BIN_SIZE) == 0)
        console_puts("[VFS] /bin/bad.elf preset (crash-recovery demo)\n");
    // v0.6.23 Linux 应用兼容：真实 Linux i386 ELF（int 0x80 ABI）
    if (preset_file(bin, "lnx.elf", lnx_elf_bin, LNX_ELF_BIN_SIZE) == 0)
        console_puts("[VFS] /bin/lnx.elf preset (Linux app)\n");
#endif

    cwd = user; // 启动即落在 User 家目录
    console_puts("[VFS] RAMFS mounted at / (home/user, root, dev, system, tmp, bin)\n");
}

fs_node_t* vfs_get_root(void) { return root; }
fs_node_t* vfs_get_cwd(void) { return cwd; }

fs_node_t* vfs_find_in_dir(fs_node_t* dir, const char* name) {
    if (!dir || dir->flags != VFS_DIR) return 0;
    fs_node_t* child = dir->first_child;
    while (child) {
        if (k_streq(child->name, name)) return child;
        child = child->next_sibling;
    }
    return 0;
}

// 路径解析（v0.6.17 重写）：
//   '/' 开头为绝对路径，否则相对 cwd；仅支持逐级下行（不支持 ".."）。
//   路径中的符号链接自动展开：遇到 LINK 节点即读出目标路径，
//   与未消费的剩余路径拼接后重新解析（expand_tail=0 时不展开最后一个
//   组件——rm/存在性检查需要链接节点本身）。
//   防环：展开深度上限 8 层（a→b→c→...→a 之类的链接环返回失败）。
#define VFS_LINK_MAX_DEPTH 8
#define VFS_TGT_MAX 96   // symlink 目标字符串上限

static fs_node_t* resolve_impl(const char* path, int depth, int expand_tail);

fs_node_t* vfs_resolve(const char* path)      { return resolve_impl(path, 0, 1); }
fs_node_t* vfs_resolve_link(const char* path) { return resolve_impl(path, 0, 0); }

// 读链接目标（内部版：直接走块链，无类型防御——调用方已确认是 LINK）
static void link_target(fs_node_t* n, char* buf, uint32_t buflen) {
    for (uint32_t i = 0; i < buflen; i++) buf[i] = 0;
    if (!n || n->flags != VFS_SYMLINK || !n->data) return;
    uint32_t copied = 0;
    for (fs_block_t* b = n->data; b && copied < buflen - 1; b = b->next) {
        for (uint32_t i = 0; i < b->used && copied < buflen - 1; i++)
            buf[copied++] = b->data[i];
    }
    buf[copied] = '\0';
}

static fs_node_t* resolve_impl(const char* path, int depth, int expand_tail) {
    if (depth > VFS_LINK_MAX_DEPTH) return 0;   // 链接环/过深
    if (!path || !*path) return cwd;
    fs_node_t* node = (*path == '/') ? root : cwd;
    char token[VFS_MAX_NAME];
    char tgt[VFS_TGT_MAX];
    char joined[VFS_TGT_MAX + PATH_MAX];

    const char* p = path;
    while (*p) {
        while (*p == '/') p++;
        if (!*p) break;
        int tlen = 0;
        while (*p && *p != '/') {
            if (tlen < VFS_MAX_NAME - 1) token[tlen++] = *p;
            p++;
        }
        token[tlen] = '\0';
        if (node->flags != VFS_DIR) return 0; // 中间路径必须是目录
        node = vfs_find_in_dir(node, token);
        if (!node) return 0;

        // 符号链接展开：最后一个组件按 expand_tail 决定
        int is_tail = (*p == '\0');
        if (node->flags == VFS_SYMLINK && (expand_tail || !is_tail)) {
            link_target(node, tgt, sizeof(tgt));
            if (!tgt[0]) return 0;
            // 拼接：目标 + 未消费的剩余路径（p 指向剩余部分，含前导 '/'）
            uint32_t j = 0;
            const char* s = tgt;
            if (tgt[0] != '/') {
                // 相对目标：相对链接所在目录
                char pbuf[PATH_MAX];
                node_path(node->parent, pbuf, sizeof(pbuf));
                s = pbuf;
                while (*s && j < sizeof(joined) - 1) joined[j++] = *s++;
                if (j < sizeof(joined) - 1) joined[j++] = '/';
                s = tgt;
            }
            while (*s && j < sizeof(joined) - 1) joined[j++] = *s++;
            if (*p && j < sizeof(joined) - 1) {
                while (*p && j < sizeof(joined) - 1) joined[j++] = *p++;
            }
            joined[j] = '\0';
            return resolve_impl(joined, depth + 1, expand_tail);
        }
    }
    return node;
}

int vfs_create_in(fs_node_t* dir, const char* name, uint32_t flags, fs_node_t** out) {
    if (out) *out = 0;
    if (!dir || dir->flags != VFS_DIR) return VFS_EINVAL;
    if (k_strlen(name) >= VFS_MAX_NAME) return VFS_EINVAL;      // 名字过长
    if (vfs_find_in_dir(dir, name)) return VFS_EEXIST;          // 已存在
    if (!perm_has_cap(CAP_FILESYSTEM)) return VFS_ENOCAP;       // 无文件系统 capability
    if (perm_get_level() < dir->owner) return VFS_EOWNER;       // 低于目录属主

    fs_node_t* n = new_node(name, flags);
    if (!n) return VFS_ENOMEM;
    n->parent = dir;
    attach(dir, n);
    if (out) *out = n;
    return VFS_OK;
}

// 拆出父目录路径与最后一段名字（vfs_create / vfs_symlink / vfs_mknod_dev 共用）。
// 返回 VFS_OK；父路径写在 parent_path，最后一段名字拷贝到 name_buf。
// 注意：父路径解析用 vfs_resolve_link（父目录本身若经链接可达也能找到，
// 但最后一段名字不展开——创建语义针对名字本身）。
static int split_parent(const char* path, char* parent_path,
                        char* name_buf, uint32_t name_buflen) {
    char buf[PATH_MAX];
    k_strcpy(buf, path, PATH_MAX);
    int len = k_strlen(buf);
    while (len > 1 && buf[len - 1] == '/') buf[--len] = '\0'; // 去尾部 '/'

    // 找最后一个 '/'
    int last = -1;
    for (int i = 0; i < len; i++) if (buf[i] == '/') last = i;

    const char* name;
    if (last < 0) {
        parent_path[0] = '\0';
        name = buf;
    } else {
        int plen = (last == 0) ? 1 : last; // "/name" 的父是 "/"
        for (int i = 0; i < plen; i++) parent_path[i] = buf[i];
        parent_path[plen] = '\0';
        name = buf + last + 1;
    }
    k_strcpy(name_buf, name, (int)name_buflen);
    return VFS_OK;
}

// 拆出父目录路径与最后一段名字，然后在父目录下创建
int vfs_create(const char* path, uint32_t flags, fs_node_t** out) {
    if (out) *out = 0;
    char parent_path[PATH_MAX];
    char name[VFS_MAX_NAME];
    split_parent(path, parent_path, name, sizeof(name));

    fs_node_t* parent = (*parent_path) ? vfs_resolve_link(parent_path) : cwd;
    if (!parent) return VFS_EINVAL; // 父路径不存在
    return vfs_create_in(parent, name, flags, out);
}

// v0.6.17：在 linkpath 处创建指向 target 的符号链接。
// 权限语义与创建文件一致（CAP_FILESYSTEM + 不低于目录属主）；
// 链接节点属主 = 当前权限等级（新建文件同款）。
int vfs_symlink(const char* target, const char* linkpath) {
    if (!target || !*target) return VFS_EINVAL;
    if (k_strlen(target) >= VFS_TGT_MAX) return VFS_EINVAL; // 目标过长
    char parent_path[PATH_MAX];
    char name[VFS_MAX_NAME];
    split_parent(linkpath, parent_path, name, sizeof(name));

    fs_node_t* parent = (*parent_path) ? vfs_resolve_link(parent_path) : cwd;
    if (!parent) return VFS_EINVAL;
    fs_node_t* n = 0;
    int rc = vfs_create_in(parent, name, VFS_SYMLINK, &n);
    if (rc != VFS_OK) return rc;

    // 目标路径写入数据块链（复用文件存储；size = 目标长度）
    uint32_t tlen = k_strlen(target);
    fs_block_t* head = 0, *tail = 0;
    uint32_t off = 0;
    while (off < tlen) {
        fs_block_t* b = alloc_block();
        if (!b) { free_blocks(head); n->flags = VFS_FILE; n->size = 0; return VFS_ENOMEM; }
        uint32_t can = tlen - off; if (can > VFS_BLOCK_SIZE) can = VFS_BLOCK_SIZE;
        k_memcpy(b->data, target + off, can);
        b->used = can;
        if (tail) tail->next = b; else head = b;
        tail = b; off += can;
    }
    n->data = head;
    n->size = tlen;
    return VFS_OK;
}

// 内核系统操作专用：在 dir_path 目录下直挂 name→target 链接。
// 不查权限（调用方是 devfs 等系统组件），owner 显式指定——
// srn 里的设备链接属主跟随目录，用户可自行 rm。
int vfs_symlink_at(const char* dir_path, const char* name,
                   const char* target, uint32_t owner) {
    fs_node_t* dir = vfs_resolve_link(dir_path);
    if (!dir || dir->flags != VFS_DIR) return VFS_EINVAL;
    if (k_strlen(name) >= VFS_MAX_NAME) return VFS_EINVAL;
    if (k_strlen(target) >= VFS_TGT_MAX) return VFS_EINVAL;

    fs_node_t* n = new_node(name, VFS_SYMLINK);
    if (!n) return VFS_ENOMEM;
    n->owner = owner;

    // 目标路径写入数据块链
    uint32_t tlen = k_strlen(target);
    fs_block_t* head = 0, *tail = 0;
    uint32_t off = 0;
    while (off < tlen) {
        fs_block_t* b = alloc_block();
        if (!b) { free_blocks(head); kfree(n); return VFS_ENOMEM; }
        uint32_t can = tlen - off; if (can > VFS_BLOCK_SIZE) can = VFS_BLOCK_SIZE;
        k_memcpy(b->data, target + off, can);
        b->used = can;
        if (tail) tail->next = b; else head = b;
        tail = b; off += can;
    }
    n->data = head;
    n->size = tlen;
    attach(dir, n);
    return VFS_OK;
}

// 读链接目标（公开 API）
int vfs_readlink(fs_node_t* node, char* buf, uint32_t buflen) {
    if (!node || node->flags != VFS_SYMLINK || !buf || buflen == 0) return -1;
    link_target(node, buf, buflen);
    return (int)k_strlen(buf);
}

// 内核系统操作专用：创建设备节点（devfs 枚举设备用，不查权限）。
// path 如 "/dev/sda"；读写经 vfs_read_at/vfs_write 路由到驱动。
int vfs_mknod_dev(const char* path, uint32_t dev_id, uint32_t size, uint32_t owner) {
    char parent_path[PATH_MAX];
    char name[VFS_MAX_NAME];
    split_parent(path, parent_path, name, sizeof(name));
    fs_node_t* parent = (*parent_path) ? vfs_resolve_link(parent_path) : cwd;
    if (!parent || parent->flags != VFS_DIR) return VFS_EINVAL;
    if (k_strlen(name) >= VFS_MAX_NAME) return VFS_EINVAL;

    fs_node_t* n = new_node(name, VFS_DEV);
    if (!n) return VFS_ENOMEM;
    n->dev_id = dev_id;
    n->size = size;
    n->owner = owner;
    attach(parent, n);
    return VFS_OK;
}

int vfs_delete(const char* path) {
    // v0.6.17：用 vfs_resolve_link——删除"链接本身"而不是链接指向的目标
    //（rm srn/sda 删的是 srn 里的链接，绝不能删到 /dev/sda 设备节点）
    fs_node_t* node = vfs_resolve_link(path);
    if (!node || node == root) return VFS_EINVAL;
    if (!perm_has_cap(CAP_FILESYSTEM)) return VFS_ENOCAP;
    if (perm_get_level() < node->owner) return VFS_EOWNER;      // 低于属主
    if (node->flags == VFS_DIR && node->first_child) return VFS_EINVAL; // 目录非空

    // 从父链表摘除
    fs_node_t* parent = node->parent;
    if (!parent) return VFS_EINVAL;
    if (parent->first_child == node) {
        parent->first_child = node->next_sibling;
    } else {
        fs_node_t* prev = parent->first_child;
        while (prev && prev->next_sibling != node) prev = prev->next_sibling;
        if (!prev) return VFS_EINVAL;
        prev->next_sibling = node->next_sibling;
    }
    if (node == cwd) cwd = parent; // 不能留在已删除目录里
    if ((node->flags == VFS_FILE || node->flags == VFS_SYMLINK) && node->data)
        free_blocks(node->data);
    kfree(node);
    return VFS_OK;
}

// ---------- 设备节点读写路由（v0.6.17） ----------
// VFS_DEV 节点不走 RAMFS 块链，按 dev_id 转发到驱动：
//   WLH_DEV_ATA0/1 → ata_read_lba_d/ata_write_lba_d（512B 对齐）
//   WLH_DEV_LP0    → 虚拟打印机：写入 = 输出到控制台+串口；读无数据
static int dev_read(fs_node_t* node, uint32_t offset, char* buf, uint32_t buflen) {
    if (node->dev_id == WLH_DEV_LP0) return 0; // 打印机无输出数据
    // 设备数据是系统敏感面（Linux：/dev/sda 属 root:disk）——
    // 低于属主等级的读取直接拒绝（cat 显示 read error）
    if (perm_get_level() < node->owner) return -1;
    if (offset % VFS_BLOCK_SIZE != 0) return -1; // 设备读按 512B 对齐
    // v0.6.21：盘源路由——dev_id 16+d = AHCI/SATA，0-1 = ATA PIO
    extern int ahci_read_lba48(int d, uint64_t lba, uint16_t* buf);
    int use_ahci = node->dev_id >= 16;
    uint32_t copied = 0;
    while (copied < buflen) {
        uint16_t sect[256];
        uint32_t lba = (offset + copied) / VFS_BLOCK_SIZE;
        int r = use_ahci
            ? ahci_read_lba48((int)(node->dev_id - 16), (uint64_t)lba, sect)
            : ata_read_lba_d((int)node->dev_id, lba, sect);
        if (r != 0) return copied ? (int)copied : -1;
        uint32_t can = buflen - copied;
        if (can > VFS_BLOCK_SIZE) can = VFS_BLOCK_SIZE;
        k_memcpy(buf + copied, (const char*)sect, can);
        copied += can;
        if (offset + copied >= node->size) break; // 设备容量到头
    }
    return (int)copied;
}

static int dev_write(fs_node_t* node, const char* data, uint32_t len) {
    if (node->dev_id == WLH_DEV_LP0) {
        // 虚拟打印机：把收到的数据逐行"打印"到控制台（同步可见于串口）
        console_puts("[lp0] PRINT: ");
        for (uint32_t i = 0; i < len; i++) {
            if (data[i] == '\n') break; // echo 已按行写入
            console_putc(data[i]);
        }
        console_puts("\n");
        return VFS_OK;
    }
    // ATA/AHCI 盘整段写：512B 对齐（保护：设备节点属主 Root 已挡普通用户）
    if (len % VFS_BLOCK_SIZE != 0) return VFS_EINVAL;
    extern int ahci_write_lba48(int d, uint64_t lba, const uint16_t* buf);
    int use_ahci = node->dev_id >= 16;
    for (uint32_t off = 0; off < len; off += VFS_BLOCK_SIZE) {
        uint32_t lba = off / VFS_BLOCK_SIZE;
        int r = use_ahci
            ? ahci_write_lba48((int)(node->dev_id - 16), (uint64_t)lba,
                               (const uint16_t*)(data + off))
            : ata_write_lba_d((int)node->dev_id, lba, (const uint16_t*)(data + off));
        if (r != 0) return VFS_EINVAL;
    }
    return VFS_OK;
}

int vfs_write(fs_node_t* node, const char* data, uint32_t len) {
    if (!node) return VFS_EINVAL;
    if (node->flags == VFS_DEV) {
        // 设备节点：权限检查沿用属主模型，然后路由驱动
        if (!perm_has_cap(CAP_FILESYSTEM)) return VFS_ENOCAP;
        if (perm_get_level() < node->owner) return VFS_EOWNER;
        return dev_write(node, data, len);
    }
    if (node->flags != VFS_FILE) return VFS_EINVAL; // symlink 只读（目标经 resolve 后才是文件）
    if (!perm_has_cap(CAP_FILESYSTEM)) return VFS_ENOCAP;
    if (perm_get_level() < node->owner) return VFS_EOWNER;

    // 原子写：先完整构建新块链，成功后才替换旧链。
    // 旧实现先 free 旧数据再逐块分配，中途 ENOMEM 会留下半损文件。
    fs_block_t* newhead = 0;
    fs_block_t* newtail = 0;
    uint32_t newsz = 0;

    uint32_t off = 0;
    while (off < len) {
        fs_block_t* b = alloc_block();
        if (!b) { free_blocks(newhead); return VFS_ENOMEM; }
        uint32_t n = len - off;
        if (n > VFS_BLOCK_SIZE) n = VFS_BLOCK_SIZE;
        k_memcpy(b->data, data + off, n);
        b->used = n;
        if (!newhead) newhead = b;
        else newtail->next = b;
        newtail = b;
        off += n;
        newsz += n;
    }

    free_blocks(node->data);
    node->data = newhead;
    node->size = newsz;
    return VFS_OK;
}

int vfs_append(fs_node_t* node, const char* data, uint32_t len) {
    if (!node) return VFS_EINVAL;
    if (node->flags == VFS_DEV) {
        // 设备：lp0 追加 = 继续打印；ATA 盘不支持追加语义（避免歧义）
        if (!perm_has_cap(CAP_FILESYSTEM)) return VFS_ENOCAP;
        if (perm_get_level() < node->owner) return VFS_EOWNER;
        if (node->dev_id == WLH_DEV_LP0) return dev_write(node, data, len);
        return VFS_EINVAL;
    }
    if (node->flags != VFS_FILE) return VFS_EINVAL;
    if (!perm_has_cap(CAP_FILESYSTEM)) return VFS_ENOCAP;
    if (perm_get_level() < node->owner) return VFS_EOWNER;

    uint32_t off = 0;
    while (off < len) {
        fs_block_t* tail = last_block(node->data);
        uint32_t space = (tail && tail->used < VFS_BLOCK_SIZE)
            ? VFS_BLOCK_SIZE - tail->used : 0;
        if (space == 0) {
            // 尾块满或无块：分配新块挂尾
            fs_block_t* b = alloc_block();
            if (!b) return VFS_ENOMEM;
            if (!node->data) node->data = b;
            else last_block(node->data)->next = b;
            tail = b;
            space = VFS_BLOCK_SIZE;
        }
        uint32_t n = len - off;
        if (n > space) n = space;
        k_memcpy(tail->data + tail->used, data + off, n);
        tail->used += n;
        node->size += n;
        off += n;
    }
    return VFS_OK;
}

int vfs_read(fs_node_t* node, char* buf, uint32_t buflen) {
    return vfs_read_at(node, 0, buf, buflen);
}

int vfs_read_at(fs_node_t* node, uint32_t offset, char* buf, uint32_t buflen) {
    if (!node || !buf || buflen == 0) return -1;
    if (node->flags == VFS_DEV) return dev_read(node, offset, buf, buflen);
    if (node->flags != VFS_FILE && node->flags != VFS_SYMLINK) return -1;
    if (offset >= node->size) return 0; // 到文件尾
    if (!node->data) return 0;

    // 跳过 offset 所在块之前的块
    uint32_t skip = offset / VFS_BLOCK_SIZE;
    uint32_t in_off = offset % VFS_BLOCK_SIZE;
    fs_block_t* b = node->data;
    while (skip && b) { b = b->next; skip--; }
    if (!b) return 0;

    uint32_t copied = 0;
    while (copied < buflen - 1 && b) {
        if (in_off < b->used) {
            uint32_t n = b->used - in_off;
            uint32_t cap = (buflen - 1) - copied;
            if (n > cap) n = cap;
            k_memcpy(buf + copied, b->data + in_off, n);
            copied += n;
        }
        in_off = 0;
        if (copied >= buflen - 1) break;
        b = b->next; // 已读完当前块有效数据则继续下一块
    }
    buf[copied] = '\0';
    return (int)copied;
}

// 二进制精确读（不补 '\0'、不少读末字节；ELF loader 等二进制用途）。
// v0.6.13：vfs_read_at 是文本语义（少读 1 字节补 '\0'），读 52B ELF 头
// 只得 51B——曾被 P3 loader 撞上，读多少校验多少必败
int vfs_read_raw_at(fs_node_t* node, uint32_t offset, char* buf, uint32_t buflen) {
    if (!node || !buf || buflen == 0) return -1;
    if (node->flags == VFS_DEV) return dev_read(node, offset, buf, buflen);
    if (node->flags != VFS_FILE && node->flags != VFS_SYMLINK) return -1;
    if (offset >= node->size) return 0;
    if (!node->data) return 0;
    uint32_t skip = offset / VFS_BLOCK_SIZE;
    uint32_t in_off = offset % VFS_BLOCK_SIZE;
    fs_block_t* b = node->data;
    while (skip && b) { b = b->next; skip--; }
    if (!b) return 0;
    uint32_t copied = 0;
    while (copied < buflen && b) {
        if (in_off < b->used) {
            uint32_t n = b->used - in_off;
            uint32_t cap = buflen - copied;
            if (n > cap) n = cap;
            k_memcpy(buf + copied, b->data + in_off, n);
            copied += n;
        }
        in_off = 0;
        if (copied >= buflen) break;
        b = b->next;
    }
    return (int)copied;
}

void vfs_list(const char* path) {
    fs_node_t* dir = (*path) ? vfs_resolve(path) : cwd;
    if (!dir) { console_puts("ls: path not found\n"); return; }
    if (dir->flags != VFS_DIR) { console_puts("ls: not a directory\n"); return; }
    fs_node_t* child = dir->first_child;
    if (!child) { console_puts("(empty directory)\n"); return; }
    while (child) {
        if (child->flags == VFS_DIR) {
            console_puts("[DIR]  ");
            console_puts(child->name);
        } else if (child->flags == VFS_SYMLINK) {
            // v0.6.17：符号链接显示目标（ls -l 风格）
            console_puts("[LINK] ");
            console_puts(child->name);
            console_puts(" -> ");
            char tgt[VFS_TGT_MAX];
            link_target(child, tgt, sizeof(tgt));
            console_puts(tgt);
        } else if (child->flags == VFS_DEV) {
            // v0.6.17：设备节点显示容量（size 字节 → MB，除以 1MB）
            console_puts("[DEV]  ");
            console_puts(child->name);
            console_puts("  ");
            console_put_dec(child->size / 1024u / 1024u);
            console_puts(" MB");
        } else {
            console_puts("[FILE] ");
            console_puts(child->name);
            console_puts("  ");
            console_put_dec(child->size);
            console_puts(" bytes");
        }
        console_puts("  owner:");
        console_puts(perm_level_name((perm_level_t)child->owner));
        console_puts("\n");
        child = child->next_sibling;
    }
}

int vfs_set_cwd(const char* path) {
    fs_node_t* node = vfs_resolve(path);
    if (!node || node->flags != VFS_DIR) return VFS_EINVAL;
    cwd = node;
    return VFS_OK;
}

// pwd：从 cwd 沿 parent 上溯收集名字再倒序输出（v0.6.17 复用 node_path）
uint32_t vfs_get_cwd_path(char* buf, uint32_t buflen) {
    return node_path(cwd, buf, buflen);
}
