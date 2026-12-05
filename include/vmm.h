#ifndef WLHIOS_VMM_H
#define WLHIOS_VMM_H
#include "types.h"

// 1:1 恒等映射：静态 128MB（32 张页表）+ 128MB~1GB 按需动态建 1:1。
// 内核堆/RAMFS 的分配页须落在此窗口（<1GB）；
// 1GB 之外的映射（framebuffer 等）走 vmm_map_page 任意映射。
#define VMM_LINEAR_LIMIT 0x40000000u // 1GB
#define VMM_STATIC_MAP_BYTES 0x08000000u // 静态 1:1 覆盖量（128MB），之外按需动态建

void vmm_init(void);
// 将物理页映射到虚拟地址（要求 virt 已落在已建页表的范围内）
// 返回 0 成功，-1 失败（越界/页表未建）
int vmm_map_page(uint32_t virt, uint32_t phys);
uint32_t vmm_get_mapped_mb(void); // 已映射的内存大小（MB），用于启动打印

#endif
