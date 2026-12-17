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
#include "persist.h"
#include "devfs.h"   // v0.6.17：/dev 设备枚举 + srn 导航目录
#include "pci.h"     // v0.6.21：真机 PCI 枚举（AHCI/e1000）
#include "ahci.h"    // v0.6.21：AHCI/SATA 真机驱动
#include "net.h"     // v0.6.21：e1000 + ARP/IP/ICMP/DHCP
#include "fat.h"     // v0.6.21：FAT32 只读导入挂载
#include "pkgs.h"    // v0.6.24：ISO /pkgs 软件装载
#include "gfx.h"
#include "mouse.h"  // v0.6.33：PS/2 鼠标
#include "types.h"

#include "version.h"   // 版本单一来源（banner 与 ver 共用，v0.6.10 N4 修复）
#define MB2_BOOT_MAGIC  0x36d76289u
#define MB1_BOOT_MAGIC  0x2BADB002u  // qemu -kernel(Multiboot1)路径

// POST 码：每个启动阶段写 0x80，配合 debug 卡/主板 debug LED 真机定位
static inline void post_code(uint8_t code) {
    __asm__ volatile("outb %0, $0x80" :: "a"(code));
}
// 早期 COM1 打点：不依赖任何初始化（UART 由 GRUB serial 配好）
static inline void early_putc(char c) {
    __asm__ volatile("outb %0, $0x3F8" :: "a"(c));
}

// 内核入口：GRUB(Multiboot2) 或 qemu -kernel(Multiboot1) 跳入到这里
void kernel_main(uint32_t magic, uint32_t mb_info) {
    early_putc('2'); // 入口诊断（_start 的 '1' 之后）：到达 C 入口
    post_code(0x01);

    console_init();
    console_puts("\nWinLindroidHammeriOS ");
    console_puts(WLH_VERSION);
    console_puts("\n===============================\n");

    int have_mbi = (magic == MB2_BOOT_MAGIC);
    if (have_mbi) {
        // v0.6.11：成功路径也打 magic（可观测性；回应 v0.6.10 测试 T2 疑问——
        // 此前 magic 只在 fallback 分支打印，成功路径看起来"没打点"）
        console_puts("[BOOT] multiboot2 ok, mbi=");
        console_puthex32(mb_info);
        console_puts("\n");
        gdt_init();          post_code(0x10);
        tss_init();          post_code(0x14);
        pmm_init(mb_info);   post_code(0x20);   // 解析 mmap，精确保留
    } else if (magic == MB1_BOOT_MAGIC) {
        // qemu -kernel(Multiboot1)：从 MB1 信息结构偏移 8 取 mem_upper(KB)
        uint32_t* info = (uint32_t*)mb_info;
        uint32_t mem_upper_kb = info[2];
        console_puts("[BOOT] multiboot1 path, mem_upper ");
        console_put_dec(mem_upper_kb / 1024);
        console_puts(" MB\n");
        gdt_init();          post_code(0x10);
        tss_init();          post_code(0x14);
        pmm_init_top(0x100000u + mem_upper_kb * 1024u); post_code(0x20);
    } else {
        // v0.6.10 N5 诊断：打印真实 magic。实测 GRUB 2.14 对含 PVH note
        // 的 ELF 走 PVH 启动（不传 multiboot2 magic），此分支才会被触发
        console_puts("[BOOT] unknown boot protocol, magic=");
        console_puthex32(magic);
        console_puts(", fallback 64MB\n");
        gdt_init();          post_code(0x10);
        tss_init();          post_code(0x14);
        pmm_init_top(0x100000u + 63u * 1024u * 1024u); post_code(0x20);
    }

    vmm_init();          post_code(0x30);   // 分页：1:1 128MB + 动态页表到 4GB
    heap_init();         post_code(0x40);
    vfs_init();          post_code(0x50);   // RAMFS + 预置 /home/user /system /tmp
    // v0.6.24：ISO /pkgs 软件装载（MB2 module；MB1/fallback 无 module tag 时自动空过）
    if (have_mbi) pkgs_install_from_mbi(mb_info);
    post_code(0x55);

    post_code(0x60);
    // v0.6.10：fallback/MB1 路径（无 multiboot2 信息）也尝试点亮屏幕——
    // gfx_init 传 0 时跳过 tag 扫描，直接走 Bochs DISPI 直设（N5 修复）
    if (gfx_init(have_mbi ? mb_info : 0) == 0) {
        console_puts("[GFX] Framebuffer console active on screen.\n");
        console_puts("[GFX] Serial (COM1) remains active for scripting.\n");
    }
    post_code(0x70);

    pic_init();
    idt_init();          // 异常 + PIT/键盘中断 + int 0x80 系统调用门
    persist_init();      // P3：ATA 扫描 + 磁盘有签名则自动恢复 RAMFS（须在 IDT/PIC 之后，IRQ14）
    // v0.6.21 真机支持：PCI 枚举 → AHCI/SATA → e1000 网卡 → FAT32 挂载
    pci_scan();          post_code(0x6A);
    ahci_init();         post_code(0x6B);
    net_init();          post_code(0x6C);
    fat_mount();         post_code(0x6D);
    devfs_populate();    // v0.6.17：/dev/sdX 设备节点 + srn 导航目录设备链接（须在 ata_scan 后）
    pit_init();          // 100Hz 时钟
    if (gfx_ready()) mouse_init((int)gfx_width(), (int)gfx_height());
    post_code(0x80);

    console_puts("\n[SYS] Kernel init complete. Type 'help' for commands.\n");
    post_code(0x90);
    shell_run();
}
