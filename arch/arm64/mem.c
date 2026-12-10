// v0.6.22 P3 多架构：aarch64 内存管理（heap.h 接口的 arm64 实现）。
// QEMU virt 机 RAM 充足——静态池：4MB 内核池按 4KB 页切分，
// first-fit 空闲链分配器（与 i386 heap.c 语义一致、接口完全对齐）。
#include "heap.h"
#include "pmm.h"
#include "types.h"

extern char __pool_start[];   // 链接脚本定义（RAM 池范围）
extern char __pool_end[];

#define PAGE 4096u

typedef struct block_header {
    size_t size;
    int is_free;
    struct block_header* next;
} block_header_t;

static block_header_t* head = 0;
static uint32_t g_pool_base = 0, g_pool_end = 0, g_next_page = 0;

// ---- pmm 骨架（供未来扩展；heap 直接走本池） ----
void* pmm_alloc_page(void) {
    if (g_next_page + PAGE > g_pool_end) return 0;
    uint32_t p = g_next_page;
    g_next_page += PAGE;
    for (uint32_t i = 0; i < PAGE; i += 8)
        *(unsigned long*)(unsigned long)(p + i) = 0;
    return (void*)(unsigned long)p;
}
void pmm_free_page(void* p) { (void)p; }
uint32_t pmm_get_free_memory(void) {
    return (uint32_t)((g_pool_end - g_next_page) / 1024u);
}
uint32_t pmm_get_total_memory(void) {
    return (uint32_t)((g_pool_end - g_pool_base) / 1024u);
}
uint32_t pmm_get_used_pages(void) {
    return (g_next_page - g_pool_base) / PAGE;
}

void heap_init(void) {
    g_pool_base = ((uint32_t)(unsigned long)__pool_start + PAGE - 1) & ~(PAGE - 1);
    g_pool_end  = (uint32_t)(unsigned long)__pool_end & ~(PAGE - 1);
    g_next_page = g_pool_base;
    // 第一页作为初始空闲块
    block_header_t* b = (block_header_t*)(unsigned long)g_pool_base;
    b->size = PAGE - sizeof(block_header_t);
    b->is_free = 1;
    b->next = 0;
    head = b;
    g_next_page = g_pool_base + PAGE;
}

void* kmalloc(size_t size) {
    if (size == 0) size = 1;
    // 8 字节对齐
    size = (size + 7u) & ~(size_t)7u;
    for (block_header_t* b = head; b; b = b->next) {
        if (!b->is_free || b->size < size) continue;
        // 分裂（余量足够容纳新头+最小块时）
        if (b->size >= size + sizeof(block_header_t) + 8) {
            block_header_t* nb = (block_header_t*)((uint8_t*)b + sizeof(block_header_t) + size);
            nb->size = b->size - size - sizeof(block_header_t);
            nb->is_free = 1;
            nb->next = b->next;
            b->next = nb;
            b->size = size;
        }
        b->is_free = 0;
        return (void*)((uint8_t*)b + sizeof(block_header_t));
    }
    // 空闲块不足：追加新页
    uint8_t* page = (uint8_t*)pmm_alloc_page();
    if (!page) return 0;
    block_header_t* b = (block_header_t*)page;
    b->size = PAGE - sizeof(block_header_t);
    b->is_free = 0;
    b->next = 0;
    // 挂尾
    if (!head) head = b;
    else { block_header_t* t = head; while (t->next) t = t->next; t->next = b; }
    return (void*)(page + sizeof(block_header_t));
}

void kfree(void* ptr) {
    if (!ptr) return;
    block_header_t* b = (block_header_t*)((uint8_t*)ptr - sizeof(block_header_t));
    b->is_free = 1;
    // 合并相邻空闲块（前向）
    for (block_header_t* t = head; t && t->next; t = t->next) {
        if (t->is_free && t->next->is_free &&
            (uint8_t*)t + sizeof(block_header_t) + t->size == (uint8_t*)t->next) {
            t->size += sizeof(block_header_t) + t->next->size;
            t->next = t->next->next;
        }
    }
}

uint32_t heap_pages_used(void) {
    return (g_next_page - g_pool_base) / PAGE;
}

void heap_stats(uint32_t* free_blocks, uint32_t* largest_free, uint32_t* used_bytes) {
    uint32_t fb = 0, lg = 0, used = 0;
    for (block_header_t* b = head; b; b = b->next) {
        if (b->is_free) { fb++; if (b->size > lg) lg = (uint32_t)b->size; }
        else used += (uint32_t)b->size;
    }
    if (free_blocks) *free_blocks = fb;
    if (largest_free) *largest_free = lg;
    if (used_bytes) *used_bytes = used;
}
