#ifndef WLHIOS_LNXABI_H
#define WLHIOS_LNXABI_H
#include "types.h"
#include "idt.h"

// v0.6.23 Linux 应用兼容层（i386 int 0x80 ABI）。
// Linux 的 32 位用户程序本就用 int 0x80 触发系统调用（eax=号，
// ebx/ecx/edx/esi/edi/ebp 传参）——与本内核的机制完全一致，
// 这里按 Linux 语义实现最小系统调用集，让真实 Linux 静态 ELF 直接运行。
//
// 已支持：exit/exit_group、write、read、open、close、lseek、brk、
//         mmap2（匿名页）、getpid、time、uname（部分字段）。
// fd 约定：0=stdin 1=stdout 2=stderr（控制台），3+=VFS 文件句柄。

// Linux ABI 系统调用分发（syscall.c 的 int 0x80 handler 调用）
void lnxabi_handler(registers_t* regs);

// ELF 加载完成后设置映像末端：brk 从映像之后开始，避免覆盖程序段
void lnxabi_set_image_end(uint32_t end);
// 用户任务结束时释放 fd 表与 brk/mmap 页（notify_exit/crash/kill 路径）
void lnxabi_task_cleanup(void);

#endif
