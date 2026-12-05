#ifndef WLHIOS_SYSCALL_H
#define WLHIOS_SYSCALL_H
#include "types.h"
#include "idt.h"

// 系统调用号（int 0x80，eax=调用号，ebx=参数，返回值写回 eax）
#define SYS_PUTCHAR   0 // ebx: 字符
#define SYS_GETCHAR   1 // 无参数；无输入时返回 0
#define SYS_UPTIME    2 // 无参数；返回 ticks

void syscall_handler(registers_t* regs);

#endif
