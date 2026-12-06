#include "user.h"
#include "hello_bin.h"
#include "echo_bin.h"
#include "vmm.h"
#include "pmm.h"
#include "console.h"
#include "proc.h"

// Ring3 用户程序加载与往返（v0.6.11 起任务式切换）：
//   进入：enter_user_mode（汇编 iret 到 Ring3），同时保存内核返回点
//   返回：用户 int 0x80 SYS_EXIT 时，syscall 层调 user_exit_return
//         伪造中断帧 iret 回内核（汇编保存的 resume 点），退出码带回
// 内置程序表：user <name> 选择；缺省 hello

#define USER_CODE_VIRT 0x00400000u
#define USER_STACK_TOP 0xBFFFFFF0u // 栈页 0xBFFFF000（用户空间顶）

typedef struct {
    const char* name;
    const unsigned char* bin;
    uint32_t size;
} user_prog_t;

static const user_prog_t k_progs[] = {
    { "hello", hello_bin, HELLO_BIN_SIZE },
    { "echo",  echo_bin,  ECHO_BIN_SIZE  },
};
#define PROG_COUNT (sizeof(k_progs) / sizeof(k_progs[0]))

static volatile int g_in_user = 0;
static int g_exit_code = 0;
// 本次运行的代码/栈物理页（退出后 user_cleanup 统一回收，防泄漏）
static uint32_t g_code_phys = 0, g_stack_phys = 0;
// 汇编（boot/enter_user.asm）写入的内核恢复点与 GPR 镜像
//（顺序对齐 pushad: edi,esi,ebp,orig_esp,ebx,edx,ecx,eax）
uint32_t user_resume_eip = 0;
uint32_t user_resume_esp = 0;
uint32_t user_gpr_mirror[8] = {0};

extern void enter_user_mode(uint32_t entry, uint32_t stack);

int user_start(const char* name) {
    if (g_in_user) return -1;

    const user_prog_t* prog = &k_progs[0]; // 缺省 hello
    if (name && *name) {
        int found = 0;
        for (uint32_t i = 0; i < PROG_COUNT; i++) {
            const char* a = k_progs[i].name;
            const char* b = name;
            int eq = 1;
            while (*a || *b) { if (*a != *b) { eq = 0; break; } a++; b++; }
            if (eq) { prog = &k_progs[i]; found = 1; break; }
        }
        if (!found) {
            console_puts("[USER] unknown program: ");
            console_puts(name);
            console_puts(" (try hello / echo)\n");
            return -1;
        }
    }

    // 用户代码页（程序 <4KB，一页足够）
    uint8_t* code = (uint8_t*)pmm_alloc_page();
    if (!code || (uint32_t)code >= VMM_LINEAR_LIMIT) {
        console_puts("[USER] no memory for user code\n");
        return -1;
    }
    for (uint32_t off = 0; off < prog->size; off += PAGE_SIZE) {
        if (vmm_map_page(USER_CODE_VIRT + off, (uint32_t)code + off, 1) != 0) {
            console_puts("[USER] map user code failed\n");
            pmm_free_page(code);
            return -1;
        }
    }
    for (uint32_t i = 0; i < prog->size; i++) code[i] = prog->bin[i];
    g_code_phys = (uint32_t)code;

    // 用户栈页（映射到用户空间顶）
    uint8_t* st = (uint8_t*)pmm_alloc_page();
    if (!st || (uint32_t)st >= VMM_LINEAR_LIMIT) {
        console_puts("[USER] no memory for user stack\n");
        pmm_free_page(code);
        return -1;
    }
    g_stack_phys = (uint32_t)st;
    if (vmm_map_page(USER_STACK_TOP & ~0xFFFu, (uint32_t)st, 1) != 0) {
        console_puts("[USER] map user stack failed\n");
        pmm_free_page(code);
        pmm_free_page(st);
        return -1;
    }

    console_puts("[USER] launching Ring3 '");
    console_puts(prog->name);
    console_puts("' at 0x00400000 (stack 0xBFFFF000)...\n");
    g_in_user = 1;
    g_exit_code = 0;

    // 进入 Ring3；SYS_EXIT 时 handler 直接 switch_to 切回 shell 任务
    //（本函数与调用者的帧留在任务栈上不再使用，正常不会返回到这里）
    enter_user_mode(USER_CODE_VIRT, USER_STACK_TOP);

    // 防御路径（协作式切换下不可达）：
    g_in_user = 0;
    return 0;
}

void user_exit_return(registers_t* regs) {
    if (!g_in_user) return; // 非用户态的 SYS_EXIT 忽略
    g_exit_code = (int)regs->ebx;
    g_in_user = 0;
    console_puts("[USER] program exited with code ");
    console_put_dec((uint32_t)g_exit_code);
    console_puts(".\n");
    console_flush();
    // v0.6.11 P3：任务式切换回 shell——不再依赖 GPR/帧往返（v0.6.5 难题），
    // 也不再停机（N2/D5 停机语义终结）。proc_notify_exit 标 ZOMBIE 后
    // switch_to 切回 shell 的 spawn 切换点，本调用不返回。
    proc_notify_exit(g_exit_code);
}

// v0.6.12：user 程序退出后回收其代码页/栈页（映射解除+物理页归还）。
// 由 proc_spawn_user 在切回 shell 后调用；此前每次 spawn 泄漏 2 页，
// 多任务下重复 spawn 会累积（长稳必现）
void user_cleanup(void) {
    if (g_code_phys) {
        uint32_t p = vmm_unmap_page(USER_CODE_VIRT);
        if (p) pmm_free_page((void*)p);
        g_code_phys = 0;
    }
    if (g_stack_phys) {
        uint32_t p = vmm_unmap_page(USER_STACK_TOP & ~0xFFFu);
        if (p) pmm_free_page((void*)p);
        g_stack_phys = 0;
    }
}
