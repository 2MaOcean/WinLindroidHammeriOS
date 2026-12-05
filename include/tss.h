#ifndef WLHIOS_TSS_H
#define WLHIOS_TSS_H
#include "types.h"

// i386 Task State Segment（104 字节）。
// 不做硬件任务切换，仅用于 Ring3→Ring0 中断/系统调用时的内核栈切换
// （CPU 从 ss0:esp0 取内核栈）。
typedef struct {
    uint32_t prev;    // 链接（未用）
    uint32_t esp0;    // Ring0 栈指针
    uint32_t ss0;     // Ring0 栈段
    uint32_t esp1, ss1;
    uint32_t esp2, ss2;
    uint32_t cr3;
    uint32_t eip, eflags;
    uint32_t eax, ecx, edx, ebx, esp, ebp, esi, edi;
    uint32_t es, cs, ss, ds, fs, gs, ldt;
    uint16_t trap, iomap_base;
} __attribute__((packed)) tss_entry_t;

extern tss_entry_t tss;

void tss_init(void);

#endif
