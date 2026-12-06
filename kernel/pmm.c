#include "pmm.h"
#include "console.h"
#include "multiboot2.h"
#include "vmm.h"

// 物理内存管理器（位图分配器）
// 每个 bit 代表一个 4KB 物理页；1 = 已占用。
//
// v0.3 修复了旧版的关键缺陷：
//   旧版把 1MB 以上的所有页都视为可用，而内核本身就被加载在 1MB 处，
//   导致第一次 pmm_alloc_page() 拿到的就是内核自己的 .text，堆初始化
//   直接踩进内核代码段。
//   现在按 multiboot2 内存映射精确保留：非 available 区域、0-1MB 实模式
//   区、内核映像 [kernel_start, kernel_end)、multiboot 信息区。

// 内核映像首尾（由 linker.ld 提供，.bss 结束处即 kernel_end，
// 因此页表、位图等静态大数组天然落在保留范围内）
extern uint8_t kernel_start[];
extern uint8_t kernel_end[];

static uint32_t bitmap[MAX_PAGES / 32];
static uint32_t total_pages = 0;   // 参与管理的页数（4GB 封顶）
static uint32_t used_pages = 0;
static uint32_t first_free_page = 0; // 分配扫描起点

static void set_bit(uint32_t i) {
    bitmap[i / 32] |= (1u << (i % 32));
}

static void clear_bit(uint32_t i) {
    bitmap[i / 32] &= ~(1u << (i % 32));
}

static int test_bit(uint32_t i) {
    return (bitmap[i / 32] & (1u << (i % 32))) != 0;
}

// 保留 [start, end) 字节区间（自动页对齐；超过 4GB 的部分忽略）
static void reserve_range(uint64_t start, uint64_t end) {
    uint32_t p_start = (uint32_t)(start / PAGE_SIZE);
    uint32_t p_end = (uint32_t)((end + PAGE_SIZE - 1) / PAGE_SIZE);
    if (p_end > MAX_PAGES) p_end = MAX_PAGES;
    for (uint32_t p = p_start; p < p_end; p++) {
        if (!test_bit(p)) {
            set_bit(p);
            used_pages++;
        }
    }
}

// 公共初始化：给定可用内存顶部，完成保留与位图设置
static void pmm_common(uint64_t avail_top) {
    for (uint32_t i = 0; i < MAX_PAGES / 32; i++) bitmap[i] = 0;
    used_pages = 0;

    total_pages = (uint32_t)(avail_top / PAGE_SIZE);
    if (total_pages > MAX_PAGES) total_pages = MAX_PAGES;

    // v0.6.10 N3：管理范围不得超过静态 1:1 映射（128MB，VMM_STATIC_MAP_BYTES）。
    // 内核访问物理地址依赖 1:1 映射，超出范围的页分配了也无法安全访问；
    // 动态页表护栏同样要求页表自身 <128MB。大内存机器上封顶并提示。
    if (avail_top > VMM_STATIC_MAP_BYTES) {
        total_pages = VMM_STATIC_MAP_BYTES / PAGE_SIZE;
        console_puts("[PMM] avail top clamped to 128MB static 1:1 map\n");
    }

    // 2) 保留 0-1MB（实模式区、VGA、BIOS 数据）
    reserve_range(0, 0x100000);

    // 3) 保留内核映像（含 .bss 中的页表/位图/栈）
    reserve_range((uint64_t)(uint32_t)kernel_start, (uint64_t)(uint32_t)kernel_end);

    // 分配从内核之后开始，避免踩到保留区
    first_free_page = ((uint32_t)kernel_end + PAGE_SIZE - 1) / PAGE_SIZE;
    if (first_free_page < 256) first_free_page = 256;

    console_puts("[PMM] Managed ");
    console_put_dec(total_pages * 4 / 1024);
    console_puts(" MB, reserved ");
    console_put_dec(used_pages * 4 / 1024);
    console_puts(" MB, free ");
    console_put_dec(pmm_get_free_memory() / 1024);
    console_puts(" MB\n");
}

void pmm_init_top(uint32_t avail_top_bytes) {
    pmm_common((uint64_t)avail_top_bytes);
}

void pmm_init(uint32_t mbi_addr) {
    // 1) 扫描 multiboot2 内存映射：标记非 available 区域
    uint8_t* mbi = (uint8_t*)mbi_addr;
    uint64_t avail_top = 0x100000; // 兜底：GRUB 未给 mmap 时按 ≥1MB 处理
    struct multiboot_tag* tag = (struct multiboot_tag*)(mbi + 8);
    while (tag->type != MULTIBOOT_TAG_TYPE_END) {
        if (tag->type == MULTIBOOT_TAG_TYPE_MMAP) {
            struct multiboot_tag_mmap* mmap = (struct multiboot_tag_mmap*)tag;
            for (uint8_t* entry = (uint8_t*)mmap->entries;
                 entry < (uint8_t*)mmap + mmap->size;
                 entry += mmap->entry_size) {
                struct multiboot_mmap_entry* e = (struct multiboot_mmap_entry*)entry;
                uint64_t end = e->addr + e->len;
                if (e->type == MULTIBOOT_MEMORY_AVAILABLE) {
                    if (e->addr < 0x100000000ULL && end > avail_top) {
                        avail_top = (end > 0x100000000ULL) ? 0x100000000ULL : end;
                    }
                } else {
                    reserve_range(e->addr, end);
                }
            }
        }
        tag = (struct multiboot_tag*)((uint8_t*)tag + ((tag->size + 7) & ~7));
    }

    // 4) 保留 multiboot 信息区（给足 64KB 裕量）
    reserve_range(mbi_addr & ~(uint32_t)(PAGE_SIZE - 1), (uint64_t)mbi_addr + 0x10000);

    pmm_common(avail_top);
}

void* pmm_alloc_page(void) {
    for (uint32_t i = first_free_page; i < total_pages; i++) {
        if (!test_bit(i)) {
            set_bit(i);
            used_pages++;
            return (void*)(i * PAGE_SIZE);
        }
    }
    return 0; // 内存耗尽
}

void pmm_free_page(void* ptr) {
    uint32_t addr = (uint32_t)ptr;
    uint32_t page = addr / PAGE_SIZE;
    if (page < first_free_page || page >= total_pages) return; // 保留区不可释放
    if (test_bit(page)) {
        clear_bit(page);
        used_pages--;
    }
}

uint32_t pmm_get_free_memory(void) {
    return (total_pages - used_pages) * (PAGE_SIZE / 1024); // KB
}

uint32_t pmm_get_total_memory(void) {
    return total_pages * (PAGE_SIZE / 1024); // KB
}

uint32_t pmm_get_used_pages(void) {
    return used_pages;
}
