#ifndef WLHIOS_HEAP_H
#define WLHIOS_HEAP_H
#include "types.h"

void heap_init(void);
void* kmalloc(size_t size);
void kfree(void* ptr);
uint32_t heap_pages_used(void);
// 堆诊断：空闲块数 / 最大空闲块字节 / 已分配字节（meminfo 用）
void heap_stats(uint32_t* free_blocks, uint32_t* largest_free, uint32_t* used_bytes);

#endif
