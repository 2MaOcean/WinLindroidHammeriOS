// v0.6.22：arm64 最小内核的设备层 stub——vfs.c 的设备节点路由引用这些
// 符号，arm64 版无盘/网卡驱动层（节点不存在因此永不调用），返回错误即可。
#include "types.h"

int ata_read_lba_d(int d, uint32_t lba, uint16_t* buf) { (void)d; (void)lba; (void)buf; return -1; }
int ata_write_lba_d(int d, uint32_t lba, const uint16_t* buf) { (void)d; (void)lba; (void)buf; return -1; }
int ata_read_lba(uint32_t lba, uint16_t* buf) { (void)lba; (void)buf; return -1; }
int ata_write_lba(uint32_t lba, const uint16_t* buf) { (void)lba; (void)buf; return -1; }
int ahci_read_lba48(int d, uint64_t lba, uint16_t* buf) { (void)d; (void)lba; (void)buf; return -1; }
int ahci_write_lba48(int d, uint64_t lba, const uint16_t* buf) { (void)d; (void)lba; (void)buf; return -1; }
int ahci_disk_count(void) { return 0; }
uint32_t ahci_disk_sectors(int d) { (void)d; return 0; }
int ata_disk_count(void) { return 0; }
uint32_t ata_disk_sectors(int d) { (void)d; return 0; }
void ata_scan(void) { }
