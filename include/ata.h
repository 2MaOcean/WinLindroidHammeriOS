#ifndef WLHIOS_ATA_H
#define WLHIOS_ATA_H
#include "types.h"

// v0.6.17：多盘枚举——扫描到的 ATA 盘依次登记（sda/sdb/...），
// devfs 据此创建 /dev/sdX 设备节点。
#define ATA_MAX_DISKS 4

// ATA/ATAPI PIO 识别（第一步：仅设备发现与信息读取；
// 读写与持久 FS 在后续版本）。
void ata_scan(void); // 扫描 primary/secondary × master/slave，打印识别结果

// 已识别的 ATA 盘数（0 = 无盘）
int ata_disk_count(void);
// 第 d 块盘的总扇区数（512B/扇区；d 越界返回 0）
uint32_t ata_disk_sectors(int d);

// LBA PIO 读一个 512B 扇区（28 位 LBA；仅 ATA 盘，ATAPI 返回 -2）。
// buf 需 256 字(512B)。返回 0 成功，负=错误/无设备。
// 不带盘号 = 第 0 块盘（persist 沿用此语义）。
int ata_read_lba(uint32_t lba, uint16_t* buf);
// 指定盘号版本（devfs 设备节点用；d = sda 的序号）
int ata_read_lba_d(int d, uint32_t lba, uint16_t* buf);
// LBA PIO 写一个 512B 扇区（28 位 LBA；仅 ATA 盘）。返回 0 成功。
int ata_write_lba(uint32_t lba, const uint16_t* buf);
// 指定盘号版本（devfs 设备节点用）
int ata_write_lba_d(int d, uint32_t lba, const uint16_t* buf);
// 打印 LBA 扇区前 256 字的 hexdump（ataread 命令用）
void ata_dump_lba(uint32_t lba);

#endif
