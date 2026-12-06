#ifndef WLHIOS_USER_H
#define WLHIOS_USER_H
#include "types.h"
#include "idt.h"

// Ring3 用户程序加载器（单任务演示：无调度器，靠 SYS_EXIT 往返回 shell）
// name: 内置程序名（hello/echo），0 或空串取缺省
int user_start(const char* name);
// 退出后回收用户代码/栈页(v0.6.12 防泄漏)
void user_cleanup(void);
// SYS_EXIT 系统调用回调：伪造中断帧返回进入前的内核上下文
void user_exit_return(registers_t* regs);

#endif
