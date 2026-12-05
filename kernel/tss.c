#include "tss.h"

tss_entry_t tss;

// Ring3 中断/系统调用专用的 Ring0 栈（与内核主栈隔离，
// 单核 + 中断门自动关中断，无嵌套，固定顶栈安全）
static uint8_t interrupt_stack[4096] __attribute__((aligned(16)));

void tss_init(void) {
    uint8_t* p = (uint8_t*)&tss;
    for (uint32_t i = 0; i < sizeof(tss_entry_t); i++) p[i] = 0;
    tss.ss0 = 0x10;   // 内核数据段
    tss.esp0 = (uint32_t)(interrupt_stack + sizeof(interrupt_stack));
}
