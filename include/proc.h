#ifndef WLHIOS_PROC_H
#define WLHIOS_PROC_H
#include "types.h"

// 进程表雏形（调度器的数据结构地基）。
// 当前为协作式单任务登记：spawn 登记 → 运行（阻塞内核）→ ZOMBIE 留档。
// 抢占调度（PIT 驱动上下文切换、每进程页表）将在此表之上演进。

#define NPROC 8
#define PROC_NAME_LEN 16

typedef enum {
    PROC_UNUSED = 0,
    PROC_RUNNABLE,
    PROC_RUNNING,
    PROC_ZOMBIE
} proc_state_t;

typedef struct {
    int pid;
    proc_state_t state;
    char name[PROC_NAME_LEN];
    uint32_t entry;     // 用户入口（用户任务；内核任务为 0）
    int exit_code;      // ZOMBIE 时的退出码
} proc_t;

// 登记并运行内置 Ring3 程序（v0.6.11 起任务式：shell 切出→user 任务
// 独立内核栈运行→SYS_EXIT 切回 shell；退出码经 proc 表带回）；
// 返回进程 pid，-1 = 表满或参数未知
int proc_spawn_user(const char* name);
// user 程序退出时由 SYS_EXIT handler 调用：
// 标记 ZOMBIE + 记退出码，然后 switch_to 切回 shell（不返回）
void proc_notify_exit(int code);
// ps 输出：表内所有非 UNUSED 槽位
void proc_list(void);
// 当前运行任务（无任务返回 0）
const proc_t* proc_current(void);

// 抢占调度基础设施（本版仅挂接，未激活多任务）：
// PIT 每次 tick 调用；可运行任务 < 2 时立即返回（单任务零开销路径）
void proc_schedule_tick(void);
// 协作式让出：切到下一个 RUNNABLE 任务（当前仅单任务，直接返回）
void task_yield(void);

#endif
