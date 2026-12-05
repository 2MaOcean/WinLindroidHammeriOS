#ifndef WLHIOS_ATA_H
#define WLHIOS_ATA_H
#include "types.h"

// ATA/ATAPI PIO 识别（第一步：仅设备发现与信息读取；
// 读写与持久 FS 在后续版本）。
void ata_scan(void); // 扫描 primary/secondary × master/slave，打印识别结果

#endif
