#include "vmm.h"
#include "pmm.h"
#include "console.h"

#define PAGE_PRESENT 0x1
#define PAGE_RW      0x2

// 页目录 + 32 张静态页表（.bss 共 128KB，落在 kernel_end 之前，
// 由 PMM 的内核映像保留自动保护），覆盖低 128MB 的 1:1 映射——
// 内核自身、堆常用区都在此范围。
// 128MB 之外的 1:1（如大内存机器的堆后段）与 1GB 之外的映射
// （如 0xFD000000 的 framebuffer）按需走动态页表（PMM 分配页表），
// 全 4GB 虚拟地址可达，且 .bss 不再恒占 1MB。
#define STATIC_TABLES 32
static uint32_t page_directory[1024] __attribute__((aligned(4096)));
static uint32_t page_tables[STATIC_TABLES][1024] __attribute__((aligned(4096)));

#define TABLE_COUNT STATIC_TABLES

void vmm_init(void) {
    // 1. 清空页目录：读写位保留，其余未映射
    for (int i = 0; i < 1024; i++) page_directory[i] = 0x00000002;

    // 2. 建 128MB 的 1:1 恒等映射（32 张页表 × 4MB；v0.6.10 修正过时注释：
    //    旧注释写 64MB/16 张与实际 TABLE_COUNT=32 不符，误导了 N3 排查）
    for (uint32_t t = 0; t < TABLE_COUNT; t++) {
        for (uint32_t i = 0; i < 1024; i++) {
            page_tables[t][i] = ((t * 1024 + i) * 0x1000) | PAGE_PRESENT | PAGE_RW;
        }
        page_directory[t] = ((uint32_t)page_tables[t]) | PAGE_PRESENT | PAGE_RW;
    }

    // 3. 加载页目录到 CR3
    __asm__ volatile("mov %0, %%cr3" :: "r"(page_directory));

    // 4. 置 CR0.PG 开启分页
    uint32_t cr0;
    __asm__ volatile("mov %%cr0, %0" : "=r"(cr0));
    cr0 |= 0x80000000;
    __asm__ volatile("mov %0, %%cr0" :: "r"(cr0));

    console_puts("[VMM] Paging enabled. Identity-mapped ");
    console_put_dec(vmm_get_mapped_mb());
    console_puts(" MB.\n");
}

// 解除虚拟页映射并返回原物理页地址（供 caller pmm_free_page 回收）。
// 返回 0 = 该虚拟页本就未映射或越界。v0.6.12：user 程序退出回收用
uint32_t vmm_unmap_page(uint32_t virt) {
    if (virt & (PAGE_SIZE - 1)) return 0;
    uint32_t t = virt / 0x400000;
    uint32_t i = (virt % 0x400000) / 0x1000;
    if (t >= 1024) return 0;
    if (!(page_directory[t] & PAGE_PRESENT)) return 0;
    uint32_t* pte = (t < TABLE_COUNT)
        ? &page_tables[t][i]
        : (uint32_t*)(page_directory[t] & ~0xFFFu) + i;
    if (!(*pte & PAGE_PRESENT)) return 0;
    uint32_t phys = *pte & ~0xFFFu;
    *pte = 0;
    __asm__ volatile("invlpg (%0)" :: "r"(virt) : "memory");
    return phys;
}

// 查询虚拟页当前映射的物理地址（未映射/越界返回 0）。
// v0.6.12 P3：ELF loader 用它避免同页重复映射/重复分配
uint32_t vmm_translate(uint32_t virt) {
    if (virt & (PAGE_SIZE - 1)) return 0;
    uint32_t t = virt / 0x400000;
    uint32_t i = (virt % 0x400000) / 0x1000;
    if (t >= 1024) return 0;
    if (!(page_directory[t] & PAGE_PRESENT)) return 0;
    uint32_t* pte = (t < TABLE_COUNT)
        ? &page_tables[t][i]
        : (uint32_t*)(page_directory[t] & ~0xFFFu) + i;
    if (!(*pte & PAGE_PRESENT)) return 0;
    return *pte & ~0xFFFu;
}

int vmm_map_page(uint32_t virt, uint32_t phys, int user) {
    if (phys & (PAGE_SIZE - 1)) return -1; // 物理页必须 4KB 对齐
    uint32_t t = virt / 0x400000;          // 4MB 目录项
    uint32_t i = (virt % 0x400000) / 0x1000;
    uint32_t user_bit = user ? 0x4 : 0;    // PTE/PDE 的 U/S 位
    if (t < TABLE_COUNT) {
        // 静态区（低 1GB）：直接写预建页表
        page_tables[t][i] = phys | PAGE_PRESENT | PAGE_RW | user_bit;
        if (user) page_directory[t] |= 0x4; // x86：PDE U/S 与 PTE 相与，须同步
        __asm__ volatile("invlpg (%0)" :: "r"(virt) : "memory");
        return 0;
    }
    // 静态区之外（最高 4GB，如 0xFD000000 的 VBE framebuffer）：
    // 从 PMM 动态分配一张页表挂到目录，页表本身清零后填映射。
    // 防御：页表自身必须落在 1:1 静态映射区内（<128MB），否则内核
    // 无法清零它——PMM 顺序分配天然满足，仅作护栏。
    if (t >= 1024) return -1;
    if (!(page_directory[t] & PAGE_PRESENT)) {
        // v0.6.25 修复：动态页表从静态预留池分配，不再走 PMM。
        // PMM 分配的页可能被 RAMFS 块链重新分配（PMM 不会重新分配已
        // 用页，但内核的 kmalloc 块链/ELF/堆与 PMM 页的边界如果计算
        // 不精确，或用户程序 brk/mmap2 的 map_user_page 新增页表页
        // 后又触发了 RAMFS 块分配——两者都走 pmm_alloc_page，
        // PMM 位图应防重复——但 vmm_map_page 的页表分配发生在
        // installmnt 的 fat_mount 导入期间，此时大量 kmalloc 同时
        // 进行，如果 pmm_alloc_page 返回的页表物理页被 heap 的
        // kmalloc 块链覆盖（heap_init 的块与 PMM 页边界计算不精确），
        // 页表内容被破坏 → 0x3F00xxxx 映射消失 → PF
        // 修复：预留 16 张动态页表在 .bss（与静态 32 张同一区域），
        // 不走 PMM——彻底消除冲突可能。
        static uint32_t dyn_tables[16][1024] __attribute__((aligned(4096)));
        static int dyn_table_count = 0;
        if (dyn_table_count >= 16) return -1;
        uint32_t* pt = dyn_tables[dyn_table_count++];
        for (int j = 0; j < 1024; j++) pt[j] = 0;
        page_directory[t] = ((uint32_t)pt) | PAGE_PRESENT | PAGE_RW | user_bit;
        // PDE 变更需刷新 TLB：重载 CR3。
        // 必须带 "memory" clobber：否则 O2 可能重排后续 PTE 写/invlpg，
        // invlpg 先于 PTE 写执行时 TLB 永久缓存 not-present（fb 绘制
        // #PF@0xE0010000 实锤，v0.6.13 侥幸未触发）
        __asm__ volatile("mov %0, %%cr3" :: "r"(page_directory) : "memory");
    }
    uint32_t* pt = (uint32_t*)(page_directory[t] & 0xFFFFF000);
    pt[i] = phys | PAGE_PRESENT | PAGE_RW | user_bit;
    __asm__ volatile("invlpg (%0)" :: "r"(virt) : "memory");
    return 0;
}

uint32_t vmm_get_mapped_mb(void) {
    return (uint32_t)TABLE_COUNT * 4;
}
