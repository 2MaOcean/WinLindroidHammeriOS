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

// 登记并运行内置 Ring3 程序（复用 user_start 的加载/往返）；
// 返回进程 pid，-1 = 表满或参数未知
int proc_spawn_user(const char* name);
// ps 输出：表内所有非 UNUSED 槽位
void proc_list(void);
// 下一轮调度器接口占位（PIT 抢占将使用）
const proc_t* proc_current(void);

#endif
