#include "proc.h"
#include "user.h"
#include "console.h"

// 进程表：静态槽位数组（NPROC），pid 单调递增不复用。
// v0.6.11 P3 起为协作式两任务：shell 切出 → user 任务独立内核栈运行
// → SYS_EXIT 切回 shell（ZOMBIE 留档退出码）。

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

// ---------- 任务切换基础设施 ----------
// 任务 0 = shell（task_esp[0]；无 proc 表条目）
// 任务 1 = user 程序（task_esp[1]；独立内核栈，proc 表登记 RUNNING/ZOMBIE）
// 切换只用 switch_to（callee-saved + esp）：shell 的全部状态在自己的栈上，
// 与用户程序寄存器完全解耦——v0.6.3-v0.6.5 的 GPR/帧往返难题被绕开。
// Ring3→Ring0 中断走 TSS.esp0 指向的独立 interrupt_stack，不触碰任务栈。
static uint32_t task_esp[NPROC];      // 各任务内核栈指针（0 = 未注册）
static int sched_current = 0;         // 调度视角的当前任务槽
static uint8_t user_kstack[8192] __attribute__((aligned(16)));
static const char* g_pending_name = 0;   // trampoline 取用的程序名

extern void switch_to(uint32_t* prev_esp, uint32_t next_esp);

// user 任务的独立入口：从 switch_to 伪造帧 ret 到此。
// user_start 内部 enter_user_mode→Ring3；SYS_EXIT 在中断栈上处理后
// 直接 switch_to 回 shell——本函数与 user_start 的帧留在任务栈上
// 不再使用（再 spawn 时 task_esp[1] 重置重建，无残留依赖）。
static void user_task_trampoline(void) {
    user_start(g_pending_name);
    for(;;) __asm__ volatile("hlt"); // 防御：正常路径不返回
}

// user 程序 SYS_EXIT 时由 user.c 调用：登记退出并切回 shell（不返回）
void proc_notify_exit(int code) {
    if (current_slot >= 0) {
        procs[current_slot].state = PROC_ZOMBIE;
        procs[current_slot].exit_code = code;
    }
    // 保存中断栈上 handler 的 esp 到任务 1 槽（下次 spawn 重置，无复用），
    // 切回 shell 的 switch_to 调用点。IF 仍为 0（stub cli），由 shell 恢复。
    switch_to(&task_esp[1], task_esp[0]);
    for(;;) __asm__ volatile("hlt"); // 防御：正常不返回（shell 恢复在 spawn 切换点）
}

int proc_spawn_user(const char* name) {
    if (!name || !*name) name = "hello";
    // 防重入：已有 user 任务在跑（协作式单 Ring3 任务模型）
    for (int i = 0; i < NPROC; i++)
        if (procs[i].state == PROC_RUNNING) {
            console_puts("[PROC] a user program is already running\n");
            return -1;
        }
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

    // 伪造任务 1 切换帧：switch_to 加载 esp 后 pop 4 个 callee-saved + ret
    // → 落入 trampoline（构造顺序与 switch_to 的 push 顺序严格相反）
    uint32_t top = ((uint32_t)(user_kstack + sizeof(user_kstack))) & ~0xFu;
    uint32_t* sp = (uint32_t*)top;
    *--sp = (uint32_t)user_task_trampoline;  // ret 目标
    *--sp = 0;                               // ebp
    *--sp = 0;                               // edi
    *--sp = 0;                               // esi
    *--sp = 0;                               // ebx
    task_esp[1] = (uint32_t)sp;
    g_pending_name = name;
    p->state = PROC_RUNNING;

    switch_to(&task_esp[0], task_esp[1]);    // shell 切出；恢复点在下一行
    // 切回 shell：任务 1 已在 SYS_EXIT 中标记 ZOMBIE 并记录退出码。
    // stub 对所有中断 cli，切回后必须恢复 IF，否则 PIT/键盘全停。
    __asm__ volatile("sti");
    user_cleanup(); // 回收本次 user 程序的代码/栈页(防多任务重复 spawn 泄漏)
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

// ---------- 抢占调度（协作式当前不激活，保留地基） ----------
// 注意 task_esp[] 与 procs[] 索引语义不同（0=shell 无条目）：
// runnable 计数依赖 procs[].state，user 任务 RUNNING 时计 1，恒 < 2，
// 快速返回——协作式期间 PIT 不抢占（切换点只发生在 spawn/exit）。
void proc_schedule_tick(void) {
    int runnable = 0;
    for (int i = 0; i < NPROC && runnable < 2; i++)
        if (task_esp[i] && procs[i].state != PROC_ZOMBIE && procs[i].state != PROC_UNUSED)
            runnable++;
    if (runnable < 2) return;
    // 时间片轮转待抢占版本展开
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
