#ifndef WLHIOS_TSS_H
#define WLHIOS_TSS_H
#include "types.h"

// i386 Task State Segment（104 字节）+ I/O 位图。
// 不做硬件任务切换，仅用于 Ring3→Ring0 中断/系统调用时的内核栈切换。
//
// v0.6.3 实测（QEMU -d int）: iomap_base=0(未初始化) 时 guest 对
// IDE 端口(0x1F7) 的 in 触发 GPF(err=端口)——I/O 位图检查落到
// TSS 内部数据上。因此 TSS 必须带正确初始化的 I/O 位图：
// iomap_base=104(结构尾)，位图 8KB 全 0(允许全部端口)+0xFF 终止符。
// wlh_tss_block = [TSS 104B][位图 8192B][终止符 1B]。

#define WLH_TSS_STRUCT_SIZE 104
#define WLH_IOMAP_BASE      104
#define WLH_IOMAP_BYTES     8192   // 覆盖端口 0-65535
#define WLH_TSS_LIMIT       (WLH_IOMAP_BASE + WLH_IOMAP_BYTES)  // 描述符 limit(含终止符)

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

// TSS+位图连续内存块（gdt.c 的 TSS 描述符 base/limit 指向它）
extern uint8_t wlh_tss_block[];
// 便捷访问 TSS 结构
#define tss (*(tss_entry_t*)wlh_tss_block)

void tss_init(void);

#endif
