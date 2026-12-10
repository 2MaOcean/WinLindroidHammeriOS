// v0.6.22 P3 多架构：aarch64 console（PL011 @ QEMU virt 0x09000000）。
// 实现 console.h 的全部接口（i386 版走 16550 串口+fb，本版纯 PL011）。
#include "console.h"
#include "types.h"

#define UART0_BASE 0x09000000u
#define UART_DR    0x00u
#define UART_FR    0x18u
#define UART_IBRD  0x24u
#define UART_FBRD  0x28u
#define UART_LCRH  0x2Cu
#define UART_CR    0x30u
#define UART_IMSC  0x38u

static volatile unsigned int* const UART = (volatile unsigned int*)UART0_BASE;

static void uart_putc(char c) {
    while (UART[UART_FR / 4] & (1u << 5)) { }   // FR.BUSY/TXFF 等可写
    UART[UART_DR / 4] = (unsigned char)c;
}

void console_init(void) {
    UART[UART_CR / 4] = 0;                      // 禁用
    UART[UART_IBRD / 4] = 13;                   // 24MHz: 115200
    UART[UART_FBRD / 4] = 1;
    UART[UART_LCRH / 4] = (3u << 5) | (1u << 4); // 8N1 + FIFO
    UART[UART_CR / 4] = (1u << 0) | (1u << 8) | (1u << 9); // 使能+TX+RX
    UART[UART_IMSC / 4] = 0;                    // 关中断（轮询）
}

void console_putc(char c) {
    if (c == '\n') uart_putc('\r');
    uart_putc(c);
}

void console_puts(const char* s) { while (*s) console_putc(*s++); }

static const char* HEX = "0123456789ABCDEF";
void console_puthex32(uint32_t v) {
    console_puts("0x");
    for (int i = 7; i >= 0; i--) console_putc(HEX[(v >> (i * 4)) & 0xF]);
}

void console_put_hex8(uint8_t v) {
    console_putc(HEX[(v >> 4) & 0xF]);
    console_putc(HEX[v & 0xF]);
}

void console_put_dec(uint32_t v) {
    char b[10]; int i = 0;
    if (!v) { console_putc('0'); return; }
    while (v && i < 10) { b[i++] = (char)('0' + v % 10); v /= 10; }
    while (i) console_putc(b[--i]);
}

void console_flush(void) { }

// 输入：FR.RXFE（接收 FIFO 空）否？读 DR
char console_getchar(void) {
    if (UART[UART_FR / 4] & (1u << 4)) return 0;   // RXFE 空
    return (char)(UART[UART_DR / 4] & 0xFF);
}

void console_poll_input(void) { }   // 轮询由 input_getchar 兜底完成（无 IRQ）

// serialstat 的统计（arm64 版恒零占位）
static uint32_t g_zero[3];
void console_get_stats(uint32_t* tx, uint32_t* waits, uint32_t* hlts) {
    (void)tx; (void)waits; (void)hlts;
    g_zero[0] = g_zero[1] = g_zero[2] = 0;
    if (tx) *tx = 0; if (waits) *waits = 0; if (hlts) *hlts = 0;
}

// IRQ4 相关接口在 arm64 无对应（无串口中断轮询架构）——空实现
void serial_interrupt_handler(void) { }
uint32_t serial_irq_count(void) { return 0; }
uint32_t serial_rx_count(void) { return 0; }
uint32_t serial_oe_count(void) { return 0; }
