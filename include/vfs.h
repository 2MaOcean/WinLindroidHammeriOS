#ifndef WLHIOS_VFS_H
#define WLHIOS_VFS_H
#include "types.h"
#include "permission.h"

#define VFS_FILE 0
#define VFS_DIR  1
#define VFS_SYMLINK 2   // v0.6.17：符号链接——data 块链存目标路径字符串
#define VFS_DEV 3       // v0.6.17：设备节点——读写路由到驱动（dev_id 选择设备）
#define VFS_MAX_NAME 32
#define VFS_BLOCK_SIZE 512 // RAMFS 文件数据块大小

// 设备节点 dev_id（VFS_DEV 用）
#define WLH_DEV_ATA0 0  // /dev/sda
#define WLH_DEV_ATA1 1  // /dev/sdb
#define WLH_DEV_LP0  2  // /dev/lp0 虚拟打印机（写入 = 打印到控制台/串口）

// 统一返回码（shell 据此输出精确错误并决定是否记审计）
#define VFS_OK      0
#define VFS_EINVAL -1 // 参数/路径不存在/类型错误
#define VFS_EEXIST -2 // 目标已存在
#define VFS_ENOCAP -3 // 缺少 CAP_FILESYSTEM
#define VFS_EOWNER -4 // 权限等级低于节点属主
#define VFS_ENOMEM -5 // 内核内存不足

// 文件数据块：512B 数据 + 链指针；append O(1)，不再整文件重分配
typedef struct fs_block {
    struct fs_block* next;
    uint32_t used; // 本块有效字节数
    char data[VFS_BLOCK_SIZE];
} fs_block_t;

typedef struct fs_node {
    char name[VFS_MAX_NAME];
    uint32_t flags;       // VFS_FILE / VFS_DIR / VFS_SYMLINK / VFS_DEV
    uint32_t size;        // 文件总大小（字节）；设备节点 = 容量
    fs_block_t* data;     // 数据块链（目录为 0；symlink 存目标路径）
    uint32_t owner;       // 属主权限等级（写入/删除需要 >= owner）
    uint32_t dev_id;      // 设备号（仅 VFS_DEV；WLH_DEV_*）

    struct fs_node* parent;
    struct fs_node* first_child;
    struct fs_node* next_sibling;
} fs_node_t;

void vfs_init(void);
fs_node_t* vfs_get_root(void);

// 路径解析：以 '/' 开头为绝对路径，否则相对当前目录。
// 仅支持逐级下行（不支持 ".."）。
// v0.6.17：路径中的符号链接自动展开（防环上限 8 层）——
//   cat /home/user/srn/sda 实际读到 /dev/sda 设备数据。
fs_node_t* vfs_resolve(const char* path);
// 不展开"最后一个组件"的符号链接（rm 链接本身、检查存在性用）
fs_node_t* vfs_resolve_link(const char* path);
fs_node_t* vfs_find_in_dir(fs_node_t* dir, const char* name);
// 在指定目录下创建节点；返回 VFS_OK 或负错误码，*out 带出新节点
int vfs_create_in(fs_node_t* dir, const char* name, uint32_t flags, fs_node_t** out);
int vfs_create(const char* path, uint32_t flags, fs_node_t** out);
int vfs_delete(const char* path); // VFS_OK 或错误码

// v0.6.17 符号链接：
// 在 linkpath 处创建指向 target 的链接（权限同创建文件：CAP + 属主检查）
int vfs_symlink(const char* target, const char* linkpath);
// 内核系统操作专用：在 dir_path 目录下直挂 name→target 链接（不查权限，
// owner 显式指定；devfs 刷新 srn 导航目录用）
int vfs_symlink_at(const char* dir_path, const char* name,
                   const char* target, uint32_t owner);
// 读链接目标到 buf（返回拷贝字节数，负=错误/不是链接）
int vfs_readlink(fs_node_t* node, char* buf, uint32_t buflen);
// v0.6.17 设备节点：内核系统操作专用（devfs 枚举设备用，不查权限）。
// dev_id = WLH_DEV_*；size = 设备容量（字节）；owner = 属主等级
int vfs_mknod_dev(const char* path, uint32_t dev_id, uint32_t size, uint32_t owner);

int vfs_write(fs_node_t* node, const char* data, uint32_t len);   // 覆盖
int vfs_append(fs_node_t* node, const char* data, uint32_t len);  // O(1) 追加
int vfs_read(fs_node_t* node, char* buf, uint32_t buflen);        // 从头读；返回拷贝字节数
// 从 offset 读；返回拷贝字节数（0=到文件尾，负=错误）
int vfs_read_at(fs_node_t* node, uint32_t offset, char* buf, uint32_t buflen);
// 二进制精确读(不补 \0,不少读)——ELF loader 等二进制用途
int vfs_read_raw_at(fs_node_t* node, uint32_t offset, char* buf, uint32_t buflen);

void vfs_list(const char* path);          // ls [path]
int  vfs_set_cwd(const char* path);       // cd；VFS_OK 或错误码
fs_node_t* vfs_get_cwd(void);
uint32_t vfs_get_cwd_path(char* buf, uint32_t buflen); // pwd；返回长度

#endif
