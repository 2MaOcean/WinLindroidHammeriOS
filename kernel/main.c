#include "console.h"
#include "permission.h"
#include "shell.h"
#include "gdt.h"
#include "tss.h"
#include "idt.h"
#include "pmm.h"
#include "vmm.h"
#include "heap.h"
#include "vfs.h"
#include "gfx.h"
#include "types.h"

#define WLH_VERSION "v0.5.6-beta (P3 sched groundwork)"

// POST 码：每个启动阶段写 0x80，配合 debug 卡/主板 debug LED 真机定位
static inline void post_code(uint8_t code) {
    __asm__ volatile("outb %0, $0x80" :: "a"(code));
}
// 早期 COM1 打点：不依赖任何初始化（UART 由 GRUB serial 配好）
static inline void early_putc(char c) {
    __asm__ volatile("outb %0, $0x3F8" :: "a"(c));
}

// 内核入口：GRUB 通过 Multiboot2 跳入 _start 后调用到这里
void kernel_main(uint32_t magic, uint32_t mb_info) {
    early_putc('2'); // 入口诊断（_start 的 '1' 之后）：到达 C 入口
    post_code(0x01);

    console_init();
    console_puts("\nWinLindroidHammeriOS ");
    console_puts(WLH_VERSION);
    console_puts("\n===============================\n");

    if (magic != 0x36d76289) {
        console_puts("[WARN] Bad multiboot2 magic, boot info may be invalid.\n");
    }

    gdt_init();          post_code(0x10);   // 6 项 GDT（用户段 + TSS）
    tss_init();          post_code(0x14);   // Ring3 中断内核栈
    pmm_init(mb_info);   post_code(0x20);   // 解析 mmap，精确保留内核/保留区
    vmm_init();          post_code(0x30);   // 开启分页，1:1 映射低 1GB + 动态页表
    heap_init();         post_code(0x40);
    vfs_init();          post_code(0x50);   // RAMFS + 预置 /home/user /system /tmp

    post_code(0x60);
    if (gfx_init(mb_info) == 0) {
        console_puts("[GFX] Framebuffer console active on screen.\n");
        console_puts("[GFX] Serial (COM1) remains active for scripting.\n");
    }
    post_code(0x70);

    pic_init();
    idt_init();          // 异常 + PIT/键盘中断 + int 0x80 系统调用门
    pit_init();          // 100Hz 时钟
    post_code(0x80);

    console_puts("\n[SYS] Kernel init complete. Type 'help' for commands.\n");
    post_code(0x90);
    shell_run();
}
