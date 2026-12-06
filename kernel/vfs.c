#include "vfs.h"
#include "hello_elf_bin.h"
#include "echo_elf_bin.h"
#include "heap.h"
#include "console.h"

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
    n->parent = 0;
    n->first_child = 0;
    n->next_sibling = 0;
    return n;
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
    if (preset_file(bin, "hello.elf", hello_elf_bin, HELLO_ELF_BIN_SIZE) == 0)
        console_puts("[VFS] /bin/hello.elf preset (P3 ELF loader)\n");
    if (preset_file(bin, "echo.elf", echo_elf_bin, ECHO_ELF_BIN_SIZE) == 0)
        console_puts("[VFS] /bin/echo.elf preset\n");

    cwd = user; // 启动即落在 User 家目录
    console_puts("[VFS] RAMFS mounted at / (home/user, system, tmp)\n");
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

// 路径解析：'/' 开头为绝对路径，否则相对 cwd；仅支持逐级下行
fs_node_t* vfs_resolve(const char* path) {
    if (!path || !*path) return cwd;
    fs_node_t* node = (*path == '/') ? root : cwd;
    char token[VFS_MAX_NAME];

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

// 拆出父目录路径与最后一段名字，然后在父目录下创建
int vfs_create(const char* path, uint32_t flags, fs_node_t** out) {
    if (out) *out = 0;
    char buf[PATH_MAX];
    k_strcpy(buf, path, PATH_MAX);
    int len = k_strlen(buf);
    while (len > 1 && buf[len - 1] == '/') buf[--len] = '\0'; // 去尾部 '/'

    // 找最后一个 '/'
    int last = -1;
    for (int i = 0; i < len; i++) if (buf[i] == '/') last = i;

    char parent_path[PATH_MAX];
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

    fs_node_t* parent = (*parent_path) ? vfs_resolve(parent_path) : cwd;
    if (!parent) return VFS_EINVAL; // 父路径不存在
    return vfs_create_in(parent, name, flags, out);
}

int vfs_delete(const char* path) {
    fs_node_t* node = vfs_resolve(path);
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
    if (node->flags == VFS_FILE && node->data) free_blocks(node->data);
    kfree(node);
    return VFS_OK;
}

int vfs_write(fs_node_t* node, const char* data, uint32_t len) {
    if (!node || node->flags != VFS_FILE) return VFS_EINVAL;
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
    if (!node || node->flags != VFS_FILE) return VFS_EINVAL;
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
    if (!node || node->flags != VFS_FILE || !buf || buflen == 0) return -1;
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
    if (!node || node->flags != VFS_FILE || !buf || buflen == 0) return -1;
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
        if (child->flags == VFS_DIR) console_puts("[DIR]  ");
        else console_puts("[FILE] ");
        console_puts(child->name);
        if (child->flags == VFS_FILE) {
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

// pwd：从 cwd 沿 parent 上溯收集名字再倒序输出
uint32_t vfs_get_cwd_path(char* buf, uint32_t buflen) {
    if (!buf || buflen == 0) return 0;
    const char* names[32];
    int depth = 0;
    fs_node_t* n = cwd;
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
