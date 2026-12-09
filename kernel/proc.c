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

// v0.6.19 抢占调度状态：
// 抢占 = PIT tick 时任务1 正在运行（Ring3 或陷入内核）且时间片耗尽：
//   1) 保存当前中断帧指针（interrupt_stack 上，含完整 GPR+iret 尾）
//   2) 在跳板栈构造 switch_to 伪帧（ret 目标 = preempt_entry_asm，
//      它加载保存的中断帧并重放 stub 尾部 iret 回 Ring3）
//   3) switch_to 切回 shell（恢复点 = shell 上次切出行）
// shell 空闲（无输入）时调 proc_resume_preempted 把 CPU 还给任务1。
#define PREEMPT_SLICE_TICKS 10              // 100ms @ 100Hz
static volatile int preempt_pending = 0;    // 任务1 被抢占等待恢复
static volatile int user_active = 0;        // 任务1 在跑（spawn 置 1，退出/崩溃/kill 清 0）
static uint32_t preempt_ticks = 0;          // 当前时间片已用 tick
uint32_t g_preempt_frame_esp = 0;           // 被抢占中断帧（boot/proc.asm 用）
static uint32_t preempt_scratch_esp = 0;    // 抢占切换的 prev 保存槽（值即作废）
static uint8_t preempt_kstack[512] __attribute__((aligned(16)));

extern void switch_to(uint32_t* prev_esp, uint32_t next_esp);
extern void preempt_entry_asm(void);        // 恢复中断帧并 iret（boot/proc.asm）

int proc_user_active(void) { return user_active; }

// user 任务的独立入口：从 switch_to 伪造帧 ret 到此。
// user_start 内部 enter_user_mode→Ring3；SYS_EXIT 在中断栈上处理后
// 直接 switch_to 回 shell——本函数与 user_start 的帧留在任务栈上
// 不再使用（再 spawn 时 task_esp[1] 重置重建，无残留依赖）。
// v0.6.19：user_start 加载失败（unknown program/ELF 无效）不再卡死——
// 标记退出码 -2 并切回 shell（此前 return -1 落入 hlt 死循环系统假死）。
static void user_task_trampoline(void) {
    int rc = user_start(g_pending_name);
    if (rc != 0) proc_notify_exit(-2); // 不返回
    for(;;) __asm__ volatile("hlt"); // 防御：正常路径不返回
}

// user 程序 SYS_EXIT 时由 user.c 调用：登记退出并切回 shell（不返回）
void proc_notify_exit(int code) {
    if (current_slot >= 0) {
        procs[current_slot].state = PROC_ZOMBIE;
        procs[current_slot].exit_code = code;
    }
    user_active = 0;
    preempt_pending = 0;      // 任何挂起的抢占作废（任务已终结）
    user_cleanup();           // v0.6.19：任务已死，页无引用——终结路径统一回收
                              //（不能放在 spawn 返回点：首次抢占恢复会经过那里，
                              //  此时任务1 还活着，回收会拆它正在跑的页）
    // 保存中断栈上 handler 的 esp 到任务 1 槽（下次 spawn 重置，无复用），
    // 切回 shell 的 switch_to 调用点（spawn 内或 resume 内，均为合法上下文）。
    switch_to(&task_esp[1], task_esp[0]);
    for(;;) __asm__ volatile("hlt"); // 防御：正常不返回（shell 恢复在切换点）
}

// v0.6.19：Ring3 用户程序异常退出（广义 P3 异常回收）。
// 由 idt_handler 在 cs&3==3 时调用：标 ZOMBIE(crashed) 后切回 shell。
void proc_notify_crash(uint32_t int_no, uint32_t err, uint32_t eip) {
    (void)err; (void)eip; // 详细信息已由 idt_handler 打印
    if (current_slot >= 0) {
        procs[current_slot].state = PROC_ZOMBIE;
        procs[current_slot].exit_code = 100 + (int)int_no; // 崩溃码 = 100+异常号
        procs[current_slot].crashed = 1;
        procs[current_slot].fault_no = int_no;
    }
    user_active = 0;
    preempt_pending = 0;
    user_cleanup();           // 同 notify_exit：终结路径统一回收用户页
    switch_to(&task_esp[1], task_esp[0]);   // 切回 shell（与退出同路径）
    for(;;) __asm__ volatile("hlt");        // 防御：正常不返回
}

// v0.6.19：kill 命令——shell 下终止 user 任务。
// 只在 shell 上下文调用（此时任务1 必然不在跑：要么没 spawn，要么
// 被抢占挂起等待恢复），故用户页回收安全。
int proc_kill_user(void) {
    if (!user_active) return 0;
    user_active = 0;
    preempt_pending = 0;
    preempt_ticks = 0;
    if (current_slot >= 0) {
        procs[current_slot].state = PROC_ZOMBIE;
        procs[current_slot].exit_code = -1; // killed
    }
    user_cleanup(); // 任务1 不在运行，页表引用已无，直接回收
    return 1;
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
    p->crashed = 0;
    p->fault_no = 0;
    user_active = 1;          // v0.6.19：抢占调度开始跟踪任务1
    preempt_pending = 0;
    preempt_ticks = 0;

    switch_to(&task_esp[0], task_esp[1]);    // shell 切出；恢复点在下一行
    // 恢复点语义（v0.6.19）：
    //   a) 任务1 快速退出/崩溃（未到时间片）→ notify 路径恢复到这里：
    //      任务已终结，页已在 notify 中回收，spawn 直接返回。
    //   b) 首次时间片抢占 → 抢占路径恢复到这里：任务1 还在跑（挂起等待
    //      resume），spawn 返回让 shell 回主循环；页回收延后到终结路径。
    //   两种情况都不在此处清理——stub 对所有中断 cli，恢复 IF 由
    //   notify/抢占路径保证（抢占恢复后主循环 idle 点 resume 返回有 sti）。
    __asm__ volatile("sti");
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
        case PROC_ZOMBIE:
            if (procs[i].crashed) {
                console_puts("CRASH(f=");   // v0.6.19：Ring3 异常退出
                console_put_dec(procs[i].fault_no);
                console_puts(")  ");
            } else {
                console_puts("ZOMBIE  ");
            }
            break;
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

// ---------- 抢占式时间片调度（v0.6.19 广义 P3） ----------
// PIT tick（idt_handler，中断栈上）调用。任务1 在跑且时间片耗尽时抢占：
// 保存中断帧 → 跳板栈构造 switch_to 伪帧 → 切回 shell。
// 注意：切走前必须发 PIT EOI，否则 PIC 以为 IRQ0 仍在服务，后续时钟全堵。
static inline void outb_p(uint16_t port, uint8_t val) {
    __asm__ volatile("outb %0, %1" : : "a"(val), "Nd"(port));
}

void proc_schedule_tick(uint32_t frame_esp) {
    if (!user_active || preempt_pending) return;  // 任务1 没跑或已挂起：零开销
    if (++preempt_ticks < PREEMPT_SLICE_TICKS) return;
    preempt_ticks = 0;

    // 时间片耗尽：保存中断帧（pusha 起点，preempt_entry_asm 重放 iret 用）
    g_preempt_frame_esp = frame_esp;

    // 跳板栈构造 switch_to 伪帧（与 spawn 的 trampoline 帧同构）
    uint32_t top = ((uint32_t)(preempt_kstack + sizeof(preempt_kstack))) & ~0xFu;
    uint32_t* sp = (uint32_t*)top;
    *--sp = (uint32_t)preempt_entry_asm;  // ret 目标
    *--sp = 0;                            // ebp
    *--sp = 0;                            // edi
    *--sp = 0;                            // esi
    *--sp = 0;                            // ebx
    task_esp[1] = (uint32_t)sp;

    preempt_pending = 1;                  // shell 空闲时经 resume 恢复任务1
    outb_p(0x20, 0x20);                   // 先 EOI 再切走（否则 PIT 堵死）
    switch_to(&preempt_scratch_esp, task_esp[0]);  // 切回 shell（不返回）
    for(;;) __asm__ volatile("hlt");      // 防御：正常不返回
}

// shell 空闲点（主循环无输入、hlt 前）调用：把 CPU 还给被抢占的任务1。
// 恢复点即本函数的 switch_to 返回行——任务1 时间片到时 PIT 抢占切回这里。
void proc_resume_preempted(void) {
    if (!preempt_pending || !user_active) return;
    preempt_pending = 0;
    preempt_ticks = 0;
    unsigned long f;
    __asm__ volatile("pushfl; popl %0; cli" : "=r"(f));
    switch_to(&task_esp[0], task_esp[1]); // 切任务1（恢复到 preempt_entry_asm→iret）
    // 恢复点：任务1 时间片耗尽被抢占切回（或 kill 场景不会走这里——
    // kill 只清 pending，不切换）。切换全程 IF=0，恢复后开中断。
    if (f & 0x200) __asm__ volatile("sti");
}

// ps 输出中 ZOMBIE 的崩溃标注由 proc_list 直接读 crashed/fault_no
