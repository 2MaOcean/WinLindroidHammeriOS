#include "gdt.h"
#include "tss.h"

struct gdt_entry {
    uint16_t limit_low;
    uint16_t base_low;
    uint8_t  base_middle;
    uint8_t  access;
    uint8_t  granularity;
    uint8_t  base_high;
} __attribute__((packed));

struct gdt_ptr {
    uint16_t limit;
    uint32_t base;
} __attribute__((packed));

// 0=空 1=内核代码 2=内核数据 3=用户代码 4=用户数据 5=TSS
static struct gdt_entry gdt[6];
static struct gdt_ptr gp;

extern void gdt_flush(uint32_t);
extern void tss_flush(void);

static void gdt_set_gate(int32_t num, uint32_t base, uint32_t limit, uint8_t access, uint8_t gran) {
    gdt[num].base_low = (base & 0xFFFF);
    gdt[num].base_middle = (base >> 16) & 0xFF;
    gdt[num].base_high = (base >> 24) & 0xFF;
    gdt[num].limit_low = (limit & 0xFFFF);
    gdt[num].granularity = ((limit >> 16) & 0x0F);
    gdt[num].granularity |= (gran & 0xF0);
    gdt[num].access = access;
}

void gdt_init(void) {
    gp.limit = (sizeof(struct gdt_entry) * 6) - 1;
    gp.base = (uint32_t)&gdt;

    // 0. 空描述符
    gdt_set_gate(0, 0, 0, 0, 0);
    // 1/2. 内核代码/数据（Ring0）
    gdt_set_gate(1, 0, 0xFFFFFFFF, 0x9A, 0xCF);
    gdt_set_gate(2, 0, 0xFFFFFFFF, 0x92, 0xCF);
    // 3/4. 用户代码/数据（Ring3：access bit5-6 = DPL3，0x9A|0x60=0xFA）
    gdt_set_gate(3, 0, 0xFFFFFFFF, 0xFA, 0xCF);
    gdt_set_gate(4, 0, 0xFFFFFFFF, 0xF2, 0xCF);
    // 5. TSS（Ring3 中断时 CPU 由此取 Ring0 栈 ss0:esp0；
    //    limit 覆盖 TSS 结构 + I/O 位图 + 终止符）
    gdt_set_gate(5, (uint32_t)wlh_tss_block, WLH_TSS_LIMIT, 0x89, 0x00);

    gdt_flush((uint32_t)&gp);
    tss_flush();
}
