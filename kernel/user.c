#include "user.h"
#include "hello_bin.h"
#include "echo_bin.h"
#include "vmm.h"
#include "pmm.h"
#include "console.h"

// Ring3 用户程序加载与往返（无调度器的最小实现）：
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

    // 用户栈页（映射到用户空间顶）
    uint8_t* st = (uint8_t*)pmm_alloc_page();
    if (!st || (uint32_t)st >= VMM_LINEAR_LIMIT) {
        console_puts("[USER] no memory for user stack\n");
        pmm_free_page(code);
        return -1;
    }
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

    // 一次性进入 Ring3；SYS_EXIT 时从内核伪造帧跳回这一行之后
    enter_user_mode(USER_CODE_VIRT, USER_STACK_TOP);

    g_in_user = 0;
    console_puts("[USER] program '");
    console_puts(prog->name);
    console_puts("' exited with code ");
    console_put_dec((uint32_t)g_exit_code);
    console_puts("\n");
    return 0;
}

void user_exit_return(registers_t* regs) {
    if (!g_in_user) return; // 非用户态的 SYS_EXIT 忽略
    g_exit_code = (int)regs->ebx;
    // 调试:打印将恢复的内核返回点(确认 resume 值是否被污染)
    console_puts("[USER] resume eip=0x");
    console_puthex32(user_resume_eip);
    console_puts(" esp=0x");
    console_puthex32(user_resume_esp);
    console_puts("\n");
    // 伪造中断帧：Ring0 / 进入前保存的内核返回点
    // 并从 GPR 镜像恢复全部通用寄存器（stub 的 popa 会加载它们）
    regs->ds = 0x10;
    regs->edi = user_gpr_mirror[0];
    regs->esi = user_gpr_mirror[1];
    regs->ebp = user_gpr_mirror[2];
    regs->ebx = user_gpr_mirror[4];
    regs->edx = user_gpr_mirror[5];
    regs->ecx = user_gpr_mirror[6];
    regs->cs = 0x08;
    regs->eflags = 0x202;
    regs->eip = user_resume_eip;
    regs->useresp = user_resume_esp;
    regs->ss = 0x10;
}
