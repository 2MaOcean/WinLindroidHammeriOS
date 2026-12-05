#include "user.h"
#include "userprog_bin.h"
#include "vmm.h"
#include "pmm.h"
#include "console.h"

// Ring3 用户程序加载与往返（无调度器的最小实现）：
//   进入：enter_user_mode（汇编 iret 到 Ring3），同时保存内核返回点
//   返回：用户 int 0x80 SYS_EXIT 时，syscall 层调 user_exit_return
//         伪造中断帧 iret 回内核（汇编保存的 resume 点），退出码带回

#define USER_CODE_VIRT 0x00400000u
#define USER_STACK_TOP 0xBFFFFFF0u // 栈页 0xBFFFF000（用户空间顶）

static volatile int g_in_user = 0;
static int g_exit_code = 0;
// 汇编（boot/enter_user.asm）写入的内核恢复点
uint32_t user_resume_eip = 0;
uint32_t user_resume_esp = 0;

extern void enter_user_mode(uint32_t entry, uint32_t stack);

int user_start(void) {
    if (g_in_user) return -1;

    // 用户代码页（程序 <4KB，一页足够）
    uint8_t* code = (uint8_t*)pmm_alloc_page();
    if (!code || (uint32_t)code >= VMM_LINEAR_LIMIT) {
        console_puts("[USER] no memory for user code\n");
        return -1;
    }
    for (uint32_t off = 0; off < USERPROG_SIZE; off += PAGE_SIZE) {
        if (vmm_map_page(USER_CODE_VIRT + off, (uint32_t)code + off, 1) != 0) {
            console_puts("[USER] map user code failed\n");
            pmm_free_page(code);
            return -1;
        }
    }
    for (uint32_t i = 0; i < USERPROG_SIZE; i++) code[i] = userprog_bin[i];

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

    console_puts("[USER] launching Ring3 program at 0x00400000 (stack 0xBFFFF000)...\n");
    g_in_user = 1;
    g_exit_code = 0;

    // 一次性进入 Ring3；SYS_EXIT 时从内核伪造帧跳回这一行之后
    enter_user_mode(USER_CODE_VIRT, USER_STACK_TOP);

    g_in_user = 0;
    console_puts("[USER] program exited with code ");
    console_put_dec((uint32_t)g_exit_code);
    console_puts("\n");
    return 0;
}

void user_exit_return(registers_t* regs) {
    if (!g_in_user) return; // 非用户态的 SYS_EXIT 忽略
    g_exit_code = (int)regs->ebx;
    // 伪造中断帧：Ring0 / 进入前保存的内核返回点
    regs->ds = 0x10;
    regs->cs = 0x08;
    regs->eflags = 0x202;
    regs->eip = user_resume_eip;
    regs->useresp = user_resume_esp;
    regs->ss = 0x10;
}
