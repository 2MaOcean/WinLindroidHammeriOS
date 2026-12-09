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
    int exit_code;      // ZOMBIE 时的退出码；crashed 时 = 100+异常号
    int crashed;        // v0.6.19：Ring3 异常退出标志（ps 显示 CRASH(f=N)）
    uint32_t fault_no;  // v0.6.19：崩溃时的异常向量号
} proc_t;

// 登记并运行内置 Ring3 程序（v0.6.11 起任务式：shell 切出→user 任务
// 独立内核栈运行→SYS_EXIT 切回 shell；退出码经 proc 表带回）；
// 返回进程 pid，-1 = 表满或参数未知
int proc_spawn_user(const char* name);
// user 程序退出时由 SYS_EXIT handler 调用：
// 标记 ZOMBIE + 记退出码，然后 switch_to 切回 shell（不返回）
void proc_notify_exit(int code);
// v0.6.19：Ring3 用户程序异常时由 idt_handler 调用（cs&3==3）：
// 标记 ZOMBIE(crashed) 后切回 shell——系统不停机（广义 P3 异常回收）
void proc_notify_crash(uint32_t int_no, uint32_t err, uint32_t eip);
// ps 输出：表内所有非 UNUSED 槽位
void proc_list(void);
// 当前运行任务（无任务返回 0）
const proc_t* proc_current(void);

// v0.6.19 抢占式时间片调度（广义 P3）：
// PIT 每次 tick 由 idt_handler 调用（传当前中断帧 esp）。
// 任务1 运行且时间片耗尽时保存中断帧并切回 shell；
// shell 空闲时经 proc_resume_preempted() 把 CPU 还给任务1。
void proc_schedule_tick(uint32_t frame_esp);
// shell 空闲点调用：有被抢占的任务1 则切回（时间片轮转的另一半）
void proc_resume_preempted(void);
// v0.6.19：shell 下终止当前 user 任务（kill 命令）；1=有任务被终止
int proc_kill_user(void);
// 任务1 是否存活（spawn 后未退出/未崩溃/未被 kill）
int proc_user_active(void);

#endif
