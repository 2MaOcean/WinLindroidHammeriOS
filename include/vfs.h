#ifndef WLHIOS_VFS_H
#define WLHIOS_VFS_H
#include "types.h"
#include "permission.h"

#define VFS_FILE 0
#define VFS_DIR  1
#define VFS_MAX_NAME 32

typedef struct fs_node {
    char name[VFS_MAX_NAME];
    uint32_t flags;       // VFS_FILE / VFS_DIR
    uint32_t size;        // 文件大小（字节）
    void* data;           // 文件内容（RAMFS：kmalloc 缓冲）
    uint32_t owner;       // 创建者最低权限等级（写入/删除需要 >= owner）

    struct fs_node* parent;
    struct fs_node* first_child;
    struct fs_node* next_sibling;
} fs_node_t;

void vfs_init(void);
fs_node_t* vfs_get_root(void);

// 路径解析：以 '/' 开头为绝对路径，否则相对当前目录。
// 仅支持逐级下行（不支持 ".."）。
fs_node_t* vfs_resolve(const char* path);
fs_node_t* vfs_find_in_dir(fs_node_t* dir, const char* name);
// 在指定目录下创建节点；权限不足返回 0（ denied 由调用方区分）
fs_node_t* vfs_create_in(fs_node_t* dir, const char* name, uint32_t flags);
fs_node_t* vfs_create(const char* path, uint32_t flags);
int vfs_delete(const char* path); // 0=成功 -1=拒绝或失败

int vfs_write(fs_node_t* node, const char* data, uint32_t len);   // 覆盖
int vfs_append(fs_node_t* node, const char* data, uint32_t len);  // 追加
int vfs_read(fs_node_t* node, char* buf, uint32_t buflen);        // 从头读；返回读取字节数
// 从 offset 读，供 cat 分块循环读取大文件；返回拷贝字节数（0=到文件尾）
int vfs_read_at(fs_node_t* node, uint32_t offset, char* buf, uint32_t buflen);

void vfs_list(const char* path);          // ls [path]
int  vfs_set_cwd(const char* path);       // cd；0=成功
fs_node_t* vfs_get_cwd(void);
uint32_t vfs_get_cwd_path(char* buf, uint32_t buflen); // pwd；返回长度

#endif
