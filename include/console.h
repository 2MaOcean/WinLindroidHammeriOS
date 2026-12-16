#ifndef WLHIOS_CONSOLE_H
#define WLHIOS_CONSOLE_H
#include "types.h"

void console_init(void);
void console_clear(void);
void console_putc(char c);
void console_puts(const char* s);
void console_set_fb_silent(int silent); // v0.6.30 GUI 静默
void console_puthex32(uint32_t v);
void console_put_dec(uint32_t v);
void console_flush(void); // 等 UART 全部发完（大块输出后调用）
// 串口输出诊断：已写字节 / 等待事件数 / hlt 次数
void console_get_stats(uint32_t* tx, uint32_t* waits, uint32_t* hlts);

// 新增：专门用于串口输入的轮询
char console_getchar(void);
void console_poll_input(void);
// v0.6.21：两位十六进制输出（MAC 地址等；puthex32 的 8 位版本）
void console_put_hex8(uint8_t v);
// IRQ4 串口接收中断(v0.6.14):读空 FIFO 推入输入队列
void serial_interrupt_handler(void);
uint32_t serial_irq_count(void);
// v0.6.18：UART FIFO 溢出（overrun）计数——丢字节取证：
// oe>0 = 字节到达但 FIFO 溢出（消费慢/批量投递）；oe=0 且丢 = 未到达 UART
uint32_t serial_oe_count(void);

#endif
