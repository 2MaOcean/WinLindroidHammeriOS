#ifndef WLHIOS_AHCI_H
#define WLHIOS_AHCI_H
#include "types.h"

// v0.6.21 真机支持：AHCI（SATA）控制器驱动。
// 真机主流存储接口（Intel/AMD SATA 均为 AHCI）；QEMU 可用
// -device ahci 模拟同硬件。识别（IDENTIFY）与 LBA48 读写。

// 扫描 PCI 上的 AHCI 控制器并初始化端口（返回识别到的 SATA 盘数）
int ahci_init(void);
// 已识别的 SATA 盘数（0 = 无 AHCI 或无盘）
int ahci_disk_count(void);
// 第 d 块盘总扇区数（LBA48 容量）
uint32_t ahci_disk_sectors(int d);
// LBA48 读写一个 512B 扇区（返回 0 成功）
int ahci_read_lba48(int d, uint64_t lba, uint16_t* buf);
int ahci_write_lba48(int d, uint64_t lba, const uint16_t* buf);

#endif
