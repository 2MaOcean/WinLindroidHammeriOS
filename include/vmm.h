#ifndef WLHIOS_VMM_H
#define WLHIOS_VMM_H
#include "types.h"

// 低 1GB 物理内存静态 1:1 映射（256 张页表，.bss 共 1MB，由内核映像保留保护）。
// 内核堆与 RAMFS 的动态分配页必须落在这个范围内。
// qemu/UTM 常见配置（128MB~1GB）均可完整覆盖。
#define VMM_LINEAR_LIMIT 0x40000000u // 1GB

void vmm_init(void);
// 将物理页映射到虚拟地址（要求 virt 已落在已建页表的范围内）
// 返回 0 成功，-1 失败（越界/页表未建）
int vmm_map_page(uint32_t virt, uint32_t phys);
uint32_t vmm_get_mapped_mb(void); // 已映射的内存大小（MB），用于启动打印

#endif
