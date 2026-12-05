#include "console.h"
#include "permission.h"
#include "shell.h"
#include "gdt.h"
#include "idt.h"
#include "pmm.h"
#include "vmm.h"
#include "heap.h"
#include "vfs.h"
#include "types.h"

#define WLH_VERSION "v0.3.3-beta (P2)"

// 内核入口：GRUB 通过 Multiboot2 跳入 _start 后调用到这里
void kernel_main(uint32_t magic, uint32_t mb_info) {
    console_init();
    console_puts("\nWinLindroidHammeriOS ");
    console_puts(WLH_VERSION);
    console_puts("\n===============================\n");

    if (magic != 0x36d76289) {
        console_puts("[WARN] Bad multiboot2 magic, boot info may be invalid.\n");
    }

    gdt_init();
    pmm_init(mb_info);   // 解析 mmap，精确保留内核/保留区
    vmm_init();          // 开启分页，1:1 映射低 64MB
    heap_init();
    vfs_init();          // RAMFS + 预置 /home/user /system /tmp

    pic_init();
    idt_init();          // 异常 + PIT/键盘中断 + int 0x80 系统调用门
    pit_init();          // 100Hz 时钟

    console_puts("\n[SYS] Kernel init complete. Type 'help' for commands.\n");
    shell_run();
}
