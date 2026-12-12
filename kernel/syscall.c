#include "syscall.h"
#include "console.h"
#include "input.h"
#include "user.h"
#include "lnxabi.h"

// v0.6.23 Linux 兼容：内置程序使用旧号段 0-4（保持兼容），
// Linux ABI 程序（/bin/*.elf，int 0x80 标准 Linux 号）走 lnxabi_handler。
// 冲突号（1/2/3/4）以"当前任务是否为 Linux ELF 程序"区分：
// user_start 设置 g_lnx_abi 标志，handler 据此分派。

// int 0x80 系统调用入口（IDT 门 DPL=3，Ring3 可触发）。
// 约定：eax = 调用号，ebx = 参数；返回值写回 eax。
// 未注册的调用号返回 (uint32_t)-1。

extern int user_is_lnxabi(void);

void syscall_handler(registers_t* regs) {
    // v0.6.23：Linux ELF 程序走标准 Linux ABI 表
    if (user_is_lnxabi()) {
        lnxabi_handler(regs);
        return;
    }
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
    case SYS_EXIT:
        // 无调度器：直接伪造中断帧返回内核（enter_user_mode 保存的 resume 点）
        user_exit_return(regs);
        regs->eax = 0;
        break;
    case SYS_WRITE: {
        // ebx=用户缓冲，ecx=长度；控制台输出（fb+串口）
        const char* buf = (const char*)regs->ebx;
        uint32_t n = regs->ecx;
        if (!buf || n > 4096) { regs->eax = (uint32_t)-1; break; }
        for (uint32_t i = 0; i < n; i++) console_putc(buf[i]);
        regs->eax = n;
        break;
    }
    default:
        regs->eax = (uint32_t)-1; // ENOSYS
        break;
    }
}
