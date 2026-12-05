#include "heap.h"
#include "pmm.h"
#include "vmm.h"
#include "console.h"

// 内核堆：first-fit 空闲链表分配器。
// v0.3 改进：初始 1 页用满后自动从 PMM 追加新页（仅接受落在
// 已 1:1 映射的 64MB 线性窗口内的物理页）。

typedef struct block_header {
    size_t size;
    int is_free;
    struct block_header* next;
} block_header_t;

static block_header_t* head = 0;
static block_header_t* tail = 0;
static uint32_t total_pages_used = 0;
#define BLOCK_SIZE sizeof(block_header_t)

// 从 PMM 拿一页并作为新的空闲块挂到链表尾
static int heap_grow(void) {
    uint8_t* page = (uint8_t*)pmm_alloc_page();
    if (!page) return -1;
    if ((uint32_t)page >= VMM_LINEAR_LIMIT) {
        // 超出 1:1 映射窗口（1GB）：退回并放弃
        pmm_free_page(page);
        return -1;
    }
    // 静态 1:1 只预建 128MB；之外的页按需动态建立 1:1 映射
    if ((uint32_t)page >= VMM_STATIC_MAP_BYTES) {
        if (vmm_map_page((uint32_t)page, (uint32_t)page, 0) != 0) {
            pmm_free_page(page);
            return -1;
        }
    }
    block_header_t* b = (block_header_t*)page;
    b->size = PAGE_SIZE - BLOCK_SIZE;
    b->is_free = 1;
    b->next = 0;
    if (tail) tail->next = b; else head = b;
    tail = b;
    total_pages_used++;
    return 0;
}

void heap_init(void) {
    if (heap_grow() != 0) {
        console_puts("[HEAP] Failed to allocate initial page!\n");
        return;
    }
    console_puts("[HEAP] Kernel heap initialized (");
    console_put_dec(total_pages_used);
    console_puts(" page).\n");
}

void* kmalloc(size_t size) {
    if (size == 0) return 0;
    // 4 字节对齐，避免跨块未对齐访问
    size = (size + 3) & ~(size_t)3;

    for (int attempt = 0; attempt < 2; attempt++) {
        block_header_t* curr = head;
        while (curr) {
            if (curr->is_free && curr->size >= size) {
                // 剩余空间足够大则切分出新空闲块
                if (curr->size > size + BLOCK_SIZE) {
                    block_header_t* nb = (block_header_t*)((uint8_t*)curr + BLOCK_SIZE + size);
                    nb->size = curr->size - size - BLOCK_SIZE;
                    nb->is_free = 1;
                    nb->next = curr->next;
                    if (tail == curr) tail = nb;
                    curr->size = size;
                    curr->next = nb;
                }
                curr->is_free = 0;
                return (void*)((uint8_t*)curr + BLOCK_SIZE);
            }
            curr = curr->next;
        }
        // 没找到可用块：扩一页再试一轮
        if (heap_grow() != 0) return 0;
    }
    return 0;
}

void kfree(void* ptr) {
    if (!ptr) return;
    block_header_t* block = (block_header_t*)((uint8_t*)ptr - BLOCK_SIZE);
    block->is_free = 1;

    // 合并相邻空闲块
    block_header_t* curr = head;
    while (curr && curr->next) {
        if (curr->is_free && curr->next->is_free) {
            curr->size += BLOCK_SIZE + curr->next->size;
            if (tail == curr->next) tail = curr;
            curr->next = curr->next->next;
        } else {
            curr = curr->next;
        }
    }
}

uint32_t heap_pages_used(void) {
    return total_pages_used;
}

void heap_stats(uint32_t* free_blocks, uint32_t* largest_free, uint32_t* used_bytes) {
    uint32_t fb = 0, largest = 0, used = 0;
    block_header_t* c = head;
    while (c) {
        if (c->is_free) {
            fb++;
            if (c->size > largest) largest = c->size;
        } else {
            used += c->size;
        }
        c = c->next;
    }
    if (free_blocks) *free_blocks = fb;
    if (largest_free) *largest_free = largest;
    if (used_bytes) *used_bytes = used;
}
