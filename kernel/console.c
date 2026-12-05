#include "console.h"
#include "input.h"

#define SERIAL_PORT 0x3F8

static inline void outb(uint16_t port, uint8_t val) {
    __asm__ volatile ("outb %0, %1" : : "a"(val), "Nd"(port));
}
static inline uint8_t inb(uint16_t port) {
    uint8_t ret;
    __asm__ volatile ("inb %1, %0" : "=a"(ret) : "Nd"(port));
    return ret;
}

static void serial_init(void) {
    outb(SERIAL_PORT + 1, 0x00);    
    outb(SERIAL_PORT + 3, 0x80);    
    outb(SERIAL_PORT + 0, 0x01);    
    outb(SERIAL_PORT + 1, 0x00);    
    outb(SERIAL_PORT + 3, 0x03);    
    outb(SERIAL_PORT + 2, 0xC7);    
    outb(SERIAL_PORT + 4, 0x0B);
}

static void serial_putc(char c) {
    while ((inb(SERIAL_PORT + 5) & 0x20) == 0);
    outb(SERIAL_PORT, c);
    while ((inb(SERIAL_PORT + 5) & 0x40) == 0);
}

void console_init(void) { serial_init(); }

void console_clear(void) { console_puts("\033[2J\033[H"); }

void console_putc(char c) {
    if (c == '\n') serial_putc('\r');
    serial_putc(c);
}

void console_puts(const char* s) { while (*s) console_putc(*s++); }

void console_puthex32(uint32_t v) {
    const char* h = "0123456789ABCDEF";
    console_puts("0x");
    for (int i = 7; i >= 0; i--) console_putc(h[(v >> (i * 4)) & 0xF]);
}

void console_put_dec(uint32_t v) {
    char b[10]; int i = 0;
    if (!v) { console_putc('0'); return; }
    while (v && i < 10) { b[i++] = '0' + (v % 10); v /= 10; }
    while (i) console_putc(b[--i]);
}

// ==========================================
// 串口输入专门接口 (与键盘驱动解耦)
// ==========================================
char console_getchar(void) {
    if (inb(SERIAL_PORT + 5) & 1) {
        return inb(SERIAL_PORT);
    }
    return 0;
}

// 这个函数可以由中断或主循环调用
void console_poll_input(void) {
    if (!input_source_active(INPUT_SRC_SERIAL)) {
        // 键盘专属模式下的串口紧急通道：
        // 在串口上按回车自动恢复"串口+键盘"双源，避免从串口永远失联。
        char c = console_getchar();
        if (c == '\r' || c == '\n') {
            input_set_source(INPUT_SRC_BOTH);
            console_puts("\n[INPUT] Serial Enter detected: input source switched back to both.\n");
            input_push('\n'); // 让 shell 立即处理一次回车
        }
        return;
    }
    char c = console_getchar();
    if (c != 0) {
        input_push(c); // 统一送入输入子系统
    }
}
