#include "syscall.h"
#include "console.h"
#include "input.h"

// int 0x80 系统调用入口（IDT 门为 Ring3 可触发，为未来用户态做准备）。
// 约定：eax = 调用号，ebx = 参数；返回值写回 eax。
// 未注册的调用号返回 (uint32_t)-1。

void syscall_handler(registers_t* regs) {
    switch (regs->eax) {
    case SYS_PUTCHAR:
        console_putc((char)(regs->ebx & 0xFF));
        regs->eax = 0;
        break;
    case SYS_GETCHAR:
        regs->eax = (uint32_t)(uint8_t)input_getchar();
        break;
    case SYS_UPTIME:
        regs->eax = timer_get_seconds();
        break;
    default:
        regs->eax = (uint32_t)-1; // ENOSYS
        break;
    }
}
