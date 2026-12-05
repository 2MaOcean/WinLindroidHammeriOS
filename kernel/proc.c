#include "proc.h"
#include "user.h"
#include "console.h"

// 进程表：静态槽位数组（NPROC），pid 单调递增不复用。
// spawn_user：登记 RUNNING → 阻塞跑完（无调度器）→ ZOMBIE 留档退出码。
// 抢占调度落地后，RUNNING/切换逻辑移入时钟中断，本表结构不变。

static proc_t procs[NPROC];
static int next_pid = 1;
static int current_slot = -1;

static int alloc_slot(void) {
    for (int i = 0; i < NPROC; i++)
        if (procs[i].state == PROC_UNUSED) return i;
    return -1;
}

static void set_name(proc_t* p, const char* name) {
    int i = 0;
    while (name[i] && i < PROC_NAME_LEN - 1) { p->name[i] = name[i]; i++; }
    p->name[i] = '\0';
}

int proc_spawn_user(const char* name) {
    if (!name || !*name) name = "hello";
    int slot = alloc_slot();
    if (slot < 0) {
        console_puts("[PROC] process table full\n");
        return -1;
    }
    proc_t* p = &procs[slot];
    p->pid = next_pid++;
    set_name(p, name);
    p->entry = 0x00400000u;
    p->exit_code = 0;

    current_slot = slot;
    int rc = user_start(name);
    p->state = (rc == 0) ? PROC_ZOMBIE : PROC_UNUSED;
    p->exit_code = (rc == 0) ? 0 : -1;
    return p->pid;
}

void proc_list(void) {
    int any = 0;
    for (int i = 0; i < NPROC; i++) {
        if (procs[i].state == PROC_UNUSED) continue;
        any = 1;
        console_put_dec((uint32_t)procs[i].pid);
        console_puts("  ");
        switch (procs[i].state) {
        case PROC_RUNNABLE: console_puts("RUNNABLE"); break;
        case PROC_RUNNING:  console_puts("RUNNING "); break;
        case PROC_ZOMBIE:   console_puts("ZOMBIE  "); break;
        default:            console_puts("?       "); break;
        }
        console_puts("  ");
        console_puts(procs[i].name);
        if (procs[i].state == PROC_ZOMBIE) {
            console_puts("  exit=");
            console_put_dec((uint32_t)procs[i].exit_code);
        }
        console_puts("\n");
    }
    if (!any) console_puts("(no processes)\n");
}

const proc_t* proc_current(void) {
    return (current_slot >= 0) ? &procs[current_slot] : 0;
}

// ---------- 抢占调度基础设施（本版不激活多任务） ----------
// 每任务内核栈顶保存区：switch_to 把 callee-saved 寄存器与返回点
// 存在各自栈上，切回时恢复。当前仅 shell 主任务注册（N=1，
// schedule_tick 走快速返回路径，行为与无调度器完全一致）。
static uint32_t task_esp[NPROC];      // 各任务内核栈指针（0 = 未注册）
static int sched_current = 0;         // 调度视角的当前任务槽

extern void switch_to(uint32_t* prev_esp, uint32_t next_esp);

void proc_schedule_tick(void) {
    // 快速路径：可运行任务 < 2 直接返回（当前恒成立，单任务）
    int runnable = 0;
    for (int i = 0; i < NPROC && runnable < 2; i++)
        if (task_esp[i] && procs[i].state != PROC_ZOMBIE && procs[i].state != PROC_UNUSED)
            runnable++;
    if (runnable < 2) return;
    // 多任务激活后的时间片轮转在此展开（下一版本）
}

void task_yield(void) {
    int next = -1;
    for (int i = 1; i <= NPROC; i++) {
        int s = (sched_current + i) % NPROC;
        if (task_esp[s]) { next = s; break; }
    }
    if (next < 0 || next == sched_current) return; // 单任务：无事可做
    int prev = sched_current;
    sched_current = next;
    switch_to(&task_esp[prev], task_esp[next]);
}
