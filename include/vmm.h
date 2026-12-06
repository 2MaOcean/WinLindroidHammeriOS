#ifndef WLHIOS_VMM_H
#define WLHIOS_VMM_H
#include "types.h"

// 1:1 恒等映射：静态 128MB（32 张页表）+ 128MB~1GB 按需动态建 1:1。
// 内核堆/RAMFS 的分配页须落在此窗口（<1GB）；
// 1GB 之外的映射（framebuffer 等）走 vmm_map_page 任意映射。
#define VMM_LINEAR_LIMIT 0x40000000u // 1GB
#define VMM_STATIC_MAP_BYTES 0x08000000u // 静态 1:1 覆盖量（128MB），之外按需动态建

void vmm_init(void);
// 将物理页映射到虚拟地址；user=1 时页标记 U/S（Ring3 可访问，
// 同步置位所在 PDE）。返回 0 成功，-1 失败（越界/无页表内存）
int vmm_map_page(uint32_t virt, uint32_t phys, int user);
// 解除映射并返回原物理页(0=未映射);caller 负责回收该物理页
uint32_t vmm_unmap_page(uint32_t virt);
// 查询虚拟页映射的物理地址(0=未映射)
uint32_t vmm_translate(uint32_t virt);
uint32_t vmm_get_mapped_mb(void); // 已映射的内存大小（MB），用于启动打印

#endif
