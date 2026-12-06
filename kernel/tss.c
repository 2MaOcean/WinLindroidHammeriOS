#include "tss.h"

// TSS + I/O 位图连续块（地址连续由同一数组保证——位图必须紧跟
// TSS 结构，描述符 limit 覆盖两者）。
uint8_t wlh_tss_block[WLH_TSS_STRUCT_SIZE + WLH_IOMAP_BYTES + 1] __attribute__((aligned(16)));

// Ring3 中断/系统调用专用的 Ring0 栈（与内核主栈隔离，
// 单核 + 中断门自动关中断，无嵌套，固定顶栈安全）
static uint8_t interrupt_stack[4096] __attribute__((aligned(16)));

void tss_init(void) {
    uint8_t* p = wlh_tss_block;
    for (uint32_t i = 0; i < sizeof(wlh_tss_block); i++) p[i] = 0;

    tss.ss0 = 0x10;   // 内核数据段
    tss.esp0 = (uint32_t)(interrupt_stack + sizeof(interrupt_stack));

    // I/O 位图：基址=结构尾；位全 0=允许 Ring0 使用全部端口；
    // 末尾 0xFF 是位图终止符（硬件要求）。
    tss.iomap_base = WLH_IOMAP_BASE;
    p[WLH_TSS_STRUCT_SIZE + WLH_IOMAP_BYTES] = 0xFF;
}
