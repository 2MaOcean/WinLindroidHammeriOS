#include "idt.h"
#include "console.h"
#include "syscall.h"
#include "proc.h"
#include "net.h"    // v0.6.21：net_poll（PIT tick 内网卡轮询）
#include "mouse.h"  // v0.6.33：PS/2 鼠标（IRQ12）

struct idt_entry { uint16_t base_low; uint16_t sel; uint8_t always0; uint8_t flags; uint16_t base_high; } __attribute__((packed));
struct idt_ptr { uint16_t limit; uint32_t base; } __attribute__((packed));
static struct idt_entry idt[256];
static struct idt_ptr idtp;

static inline void outb(uint16_t port, uint8_t val) { __asm__ volatile("outb %0, %1"::"a"(val),"Nd"(port)); }
static inline uint8_t inb(uint16_t port) { uint8_t r; __asm__ volatile("inb %1, %0" : "=a"(r) : "Nd"(port)); return r; }
static inline void io_wait(void) { outb(0x80, 0); }

// PIT 时钟计数（100Hz），irq0 累加
static volatile uint32_t g_timer_ticks = 0;
uint32_t timer_get_ticks(void) { return g_timer_ticks; }
uint32_t timer_get_seconds(void) { return g_timer_ticks / 100; }

// PC speaker：PIT 通道 2 驱动 0x61。真机专属最后诊断手段——
// 异常号不同哔声不同（QEMU 无 speaker 静默跳过，真机听声辨异常）。
static void panic_beep(uint32_t beep_count) {
    uint32_t divisor = 1193180 / 880; // 880Hz 方波
    for (uint32_t i = 0; i < beep_count; i++) {
        outb(0x43, 0xB6);                              // ch2, mode 3
        outb(0x42, (uint8_t)(divisor & 0xFF));
        outb(0x42, (uint8_t)((divisor >> 8) & 0xFF));
        uint8_t st = inb(0x61);
        outb(0x61, st | 0x03);                         // 开 gate + 扬声器
        for (volatile uint32_t d = 0; d < 4000000u; d++) __asm__ volatile("nop");
        outb(0x61, st & (uint8_t)~0x03);               // 关扬声器
        for (volatile uint32_t d = 0; d < 500000u; d++) __asm__ volatile("nop");
    }
}

void idt_set_gate(uint8_t num, uint32_t base, uint16_t sel, uint8_t flags) {
    idt[num].base_low = base & 0xFFFF;
    idt[num].base_high = (base >> 16) & 0xFFFF;
    idt[num].sel = sel;
    idt[num].always0 = 0;
    idt[num].flags = flags;
}

void pic_init(void) {
    outb(0x20, 0x11); io_wait(); outb(0xA0, 0x11); io_wait();
    outb(0x21, 0x20); io_wait(); outb(0xA1, 0x28); io_wait();
    outb(0x21, 0x04); io_wait(); outb(0xA1, 0x02); io_wait();
    outb(0x21, 0x01); io_wait(); outb(0xA1, 0x01); io_wait();
    outb(0x21, 0x0);  io_wait(); outb(0xA1, 0x0);  io_wait();
}

void pit_init(void) {
    uint32_t divisor = 1193180 / 100; outb(0x43, 0x36);
    outb(0x40, (uint8_t)(divisor & 0xFF)); outb(0x40, (uint8_t)((divisor >> 8) & 0xFF));
}

extern void isr0(); extern void isr1(); extern void isr2(); extern void isr3(); extern void isr4(); extern void isr5(); extern void isr6(); extern void isr7();
extern void isr8(); extern void isr9(); extern void isr10(); extern void isr11(); extern void isr12(); extern void isr13(); extern void isr14(); extern void isr15();
extern void isr16(); extern void isr17(); extern void isr18(); extern void isr19(); extern void isr20(); extern void isr21(); extern void isr22(); extern void isr23();
extern void isr24(); extern void isr25(); extern void isr26(); extern void isr27(); extern void isr28(); extern void isr29(); extern void isr30(); extern void isr31();
extern void isr32(); extern void isr33(); extern void isr36(); extern void isr44(); extern void isr128();

static const char *exception_messages[] = {
    "Division By Zero", "Debug", "Non Maskable Interrupt", "Breakpoint",
    "Into Detected Overflow", "Out of Bounds", "Invalid Opcode", "No Coprocessor",
    "Double Fault", "Coprocessor Segment Overrun", "Bad TSS", "Segment Not Present",
    "Stack Fault", "General Protection Fault", "Page Fault", "Unknown Interrupt",
    "Coprocessor Fault", "Alignment Check", "Machine Check", "Reserved"
};

void idt_handler(registers_t *regs) {
    if (regs->int_no < 32) {
        // v0.6.19（广义 P3 异常回收）：Ring3 用户程序异常不再停机——
        // 标记 ZOMBIE(crashed) 后切回 shell，内核安然无恙。
        // Ring0（内核自身）异常仍走 FATAL（内核栈已坏，无安全回收路径）。
        if ((regs->cs & 3) == 3 && regs->int_no != 8) {
            // 真机听声辨异常保留（QEMU 静默）
            panic_beep(regs->int_no == 14 ? 3 : 1);
            console_puts("\n[USER] crashed: ");
            console_puts(exception_messages[regs->int_no]);
            console_puts("\nError Code: "); console_puthex32(regs->err_code);
            console_puts("\nEIP: "); console_puthex32(regs->eip);
            console_puts("\n");
            console_flush();
            proc_notify_crash(regs->int_no, regs->err_code, regs->eip); // 不返回
        }
        // 真机听声辨异常：页故障 3 短哔，其余 1 短哔（QEMU 静默）
        panic_beep(regs->int_no == 14 ? 3 : 1);

        console_puts("\n[FATAL] CPU Exception: ");
        console_puts(exception_messages[regs->int_no]);
        console_puts("\nError Code: "); console_puthex32(regs->err_code);
        if (regs->int_no == 14) {
            // 页故障：打印引发故障的虚拟地址（CR2）
            uint32_t cr2;
            __asm__ volatile("mov %%cr2, %0" : "=r"(cr2));
            console_puts("\nFaulting Address: "); console_puthex32(cr2);
        }
        console_puts("\nEIP: "); console_puthex32(regs->eip);
        console_puts("\nCS: "); console_puthex32(regs->cs);
        console_puts("  EFLAGS: "); console_puthex32(regs->eflags);
        // 栈顶 16 字（内核栈，从异常帧起）：一次复现即可看到坏帧来源
        console_puts("\nStack dump:");
        {
            const uint32_t* sp = (const uint32_t*)regs;
            for (int i = 0; i < 16; i++) {
                if (i % 4 == 0) console_puts("\n  ");
                console_puthex32(sp[i]);
                console_puts(" ");
            }
        }
        console_puts("\nSystem Halted.\n");
        console_flush(); // 崩溃信息强制落地
        while(1) __asm__ volatile("cli; hlt");
    }

    if (regs->int_no == 32) {
        g_timer_ticks++; // PIT 时钟
        // v0.6.19：抢占调度挂钩——任务1 在跑且时间片耗尽时切回 shell
        //（frame_esp = 当前中断帧，抢占恢复时经 preempt_entry_asm iret）
        proc_schedule_tick((uint32_t)regs);
        // v0.6.21：网卡轮询收包（ARP/ICMP/DHCP 应答）——100Hz 驱动协议栈
        net_poll();
        mouse_poll();  // v0.6.33：鼠标轮询兜底（IRQ12 未通时仍可用）
    }
    else if (regs->int_no == 33) { keyboard_interrupt_handler(); }
    else if (regs->int_no == 36) { serial_interrupt_handler(); } // IRQ4 串口
    else if (regs->int_no == 44) { mouse_interrupt_handler(); }    // IRQ12 PS/2 鼠标
    else if (regs->int_no == 128) { syscall_handler(regs); }

    if (regs->int_no >= 40) outb(0xA0, 0x20);
    if (regs->int_no >= 32) outb(0x20, 0x20);
}

void idt_init(void) {
    idtp.limit = sizeof(struct idt_entry) * 256 - 1;
    idtp.base = (uint32_t)&idt;
    for(int i=0; i<256; i++) idt_set_gate(i, 0, 0, 0);

    uint32_t isrs[] = {
        (uint32_t)isr0, (uint32_t)isr1, (uint32_t)isr2, (uint32_t)isr3, (uint32_t)isr4, (uint32_t)isr5, (uint32_t)isr6, (uint32_t)isr7,
        (uint32_t)isr8, (uint32_t)isr9, (uint32_t)isr10, (uint32_t)isr11, (uint32_t)isr12, (uint32_t)isr13, (uint32_t)isr14, (uint32_t)isr15,
        (uint32_t)isr16, (uint32_t)isr17, (uint32_t)isr18, (uint32_t)isr19, (uint32_t)isr20, (uint32_t)isr21, (uint32_t)isr22, (uint32_t)isr23,
        (uint32_t)isr24, (uint32_t)isr25, (uint32_t)isr26, (uint32_t)isr27, (uint32_t)isr28, (uint32_t)isr29, (uint32_t)isr30, (uint32_t)isr31
    };

    for(int i=0; i<32; i++) idt_set_gate(i, isrs[i], 0x08, 0x8E);

    idt_set_gate(32, (uint32_t)isr32, 0x08, 0x8E);
    idt_set_gate(33, (uint32_t)isr33, 0x08, 0x8E);
    idt_set_gate(36, (uint32_t)isr36, 0x08, 0x8E); // IRQ4 串口接收（v0.6.14）
    idt_set_gate(44, (uint32_t)isr44, 0x08, 0x8E); // IRQ12 PS/2 鼠标（v0.6.33）
    idt_set_gate(128, (uint32_t)isr128, 0x08, 0xEE); // Ring3 可触发的系统调用门

    __asm__ volatile("lidt (%0)"::"r"(&idtp));
    __asm__ volatile("sti");
}
