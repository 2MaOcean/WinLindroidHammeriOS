#ifndef WLHIOS_IDT_H
#define WLHIOS_IDT_H
#include "types.h"

void idt_init(void);
void pic_init(void);
void pit_init(void);
extern void keyboard_interrupt_handler(void);

// 中断帧布局（与 boot/interrupt.asm 的压栈顺序一致）
typedef struct registers {
    uint32_t ds;
    uint32_t edi, esi, ebp, esp, ebx, edx, ecx, eax;
    uint32_t int_no, err_code;
    uint32_t eip, cs, eflags, useresp, ss;
} registers_t;

// PIT 时钟（100Hz）
uint32_t timer_get_ticks(void);
uint32_t timer_get_seconds(void);

#endif
