#ifndef WLHIOS_FAT_H
#define WLHIOS_FAT_H
#include "types.h"

// v0.6.21 真机支持：FAT32 只读文件系统（MBR 分区解析 + BPB + 簇链 + LFN）。
// 挂载 = 把 FAT32 根目录的文件**导入** RAMFS /mnt 目录（读入内存），
// 之后 ls /mnt、cat /mnt/file 走通用路径。写回 FAT 不在本版（诚实声明）。

// 扫描 MBR 找 FAT32 分区并导入根目录文件（返回导入文件数，负=错误）
int fat_mount(void);
// 已挂载标志
int fat_mounted(void);
// fat_mounted 时返回分区起始 LBA
uint32_t fat_part_lba(void);
// shell 的 mount 命令：重新扫描挂载
void fat_mount_cmd(void);

#endif
