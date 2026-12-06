#ifndef WLHIOS_PMM_H
#define WLHIOS_PMM_H
#include "types.h"

#define PAGE_SIZE 4096
#define MAX_PAGES 1048576 // 位图容量上限：4GB / 4KB

// mbi_addr: multiboot2 信息区地址（PMM 自行解析其中的内存映射 tag）
void pmm_init(uint32_t mbi_addr);
// 无 multiboot2 信息时的兜底（qemu -kernel / Multiboot1 路径）:
// 直接给定可用内存顶部字节地址
void pmm_init_top(uint32_t avail_top_bytes);
void* pmm_alloc_page(void);
void pmm_free_page(void* ptr);
uint32_t pmm_get_free_memory(void);   // 空闲内存（KB）
uint32_t pmm_get_total_memory(void);  // 管理的内存总量（KB）
uint32_t pmm_get_used_pages(void);

#endif
