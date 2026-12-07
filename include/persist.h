#ifndef WLHIOS_PERSIST_H
#define WLHIOS_PERSIST_H
#include "types.h"

// RAMFS 持久化（P3）：RAMFS 树序列化到 ATA 磁盘固定区（LBA 2000 起）。
// 布局：LBA2000 头 [magic "WLHP"][ver][nfiles]，LBA2001+ 逐文件
// [名字 32B][大小 4B][数据（扇区对齐填充）]。预算 500 扇区=256KB。
// 保存：persist_save；恢复：persist_load（启动自动尝试 + 手动命令）。

void persist_init(void);     // 启动时尝试自动恢复（无盘/无签名静默跳过）
int  persist_save(void);     // 全树保存；返回文件数，负值=失败
int  persist_load(void);     // 从盘恢复；返回文件数，负值=失败
void persist_status(void);   // 打印签名/文件数/上次操作
void persist_wipe(void);     // 清签名（下盘作废）

#endif
