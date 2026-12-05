#ifndef WLHIOS_SYSCALL_H
#define WLHIOS_SYSCALL_H
#include "types.h"
#include "idt.h"

// 系统调用号（int 0x80，eax=调用号，ebx/ecx=参数，返回值写回 eax）
#define SYS_PUTCHAR   0 // ebx: 字符
#define SYS_GETCHAR   1 // 无参数；无输入时返回 0
#define SYS_UPTIME    2 // 无参数；返回 ticks
#define SYS_EXIT      3 // ebx: 退出码；终结用户程序（往返回内核）
#define SYS_WRITE     4 // ebx=缓冲指针(用户区), ecx=长度；返回写出字节数
// 注意：单页表系统，内核直接按用户指针访问；用户传内核指针无保护
// （诚实限制，进程级隔离随调度器 + 独立页表引入）

void syscall_handler(registers_t* regs);

#endif
