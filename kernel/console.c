#include "console.h"
#include "input.h"
#include "gfx.h"
// gfx_putc 在 fb 未激活时为空操作（gfx.c 内部判断），console 直接转发即可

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
    outb(SERIAL_PORT + 1, 0x00); // 关中断期间完成波特率配置
    outb(SERIAL_PORT + 3, 0x80);
    outb(SERIAL_PORT + 0, 0x01);
    outb(SERIAL_PORT + 1, 0x00);
    outb(SERIAL_PORT + 3, 0x03);
    // v0.6.15: FIFO trigger 从 14B(0xC7) 改 1B(0xC1)——QEMU 前端突发投递
    // 在 trigger=14 下会塞满 16B FIFO, 溢出丢字节(55 条 0.02s 间隔丢一半实锤);
    // trigger=1 每字节即中断, IRQ handler 读空 FIFO, 不满。
    // v0.6.18 反思（用户质疑"不是 QEMU 问题"复查）：trigger=1 让每个字节
    // 一次 IRQ，TCG 下每次中断都是 vmexit（处理 ~几十 us），字节高速到达时
    // IRQ 积压反而使 16B FIFO 更易溢出——消费端被自己拖慢。
    // trigger=8(0xC9)：8B 触发一次 IRQ，handler while 循环一次读空 16B；
    // IRQ 次数 ÷8，投递批 ≤16B 时 handler 全收（剩余 8B 缓冲垫）。
    // 是否真溢出由 OE 计数取证（handler 读 LSR bit1），不再靠猜。
    outb(SERIAL_PORT + 2, 0xC9);
    outb(SERIAL_PORT + 4, 0x0B);
    // v0.6.14：开接收中断（IER bit0）——多任务后 shell 主循环不再轮询
    // 串口，突发输入（CI 批量喂命令/用户粘贴）靠 IRQ4 中断收进队列，
    // 否则 16B 硬件 FIFO 溢出丢字节（v0.6.14 CI 冒烟实锤）
    outb(SERIAL_PORT + 1, 0x01);
}

// IRQ4(int 36)：串口接收。读空 FIFO 推入输入队列；
// keyboard-only 模式沿用"串口回车紧急恢复"语义（多任务下 shell 不再
// 轮询，此逻辑必须在中断里做）
static uint32_t g_serial_irqs = 0;
static uint32_t g_serial_rx = 0;   // IRQ4 收到的总字节数
static uint32_t g_serial_oe = 0;   // FIFO 溢出（overrun）次数——丢字节取证
uint32_t serial_irq_count(void) { return g_serial_irqs; }
uint32_t serial_rx_count(void) { return g_serial_rx; }
uint32_t serial_oe_count(void) { return g_serial_oe; }
void serial_interrupt_handler(void) {
    g_serial_irqs++;
    while (inb(SERIAL_PORT + 5) & 1) {
        char c = (char)inb(SERIAL_PORT);
        g_serial_rx++;
        if (input_source_active(INPUT_SRC_SERIAL)) {
            input_push(c);
        } else if (c == '\r' || c == '\n') {
            input_set_source(INPUT_SRC_BOTH);
            input_push('\n');
        }
        // keyboard-only 下的其他串口字节：丢弃（与轮询版行为一致）
    }
    // v0.6.18：LSR bit1 = Overrun Error——RBR 里的字节未被及时读走就被
    // 新字节覆盖。这是丢字节在"芯片层"的唯一直接证据：
    //   oe 增长 → FIFO 溢出（消费跟不上或前端批量塞）
    //   oe=0 却丢 → 字节从未到达 UART（前端/宿主侧丢失）
    if (inb(SERIAL_PORT + 5) & 0x02) g_serial_oe++;
}

// 当前 EFLAGS 的 IF 位（中断是否开启）
static inline int interrupts_enabled(void) {
    uint32_t ef;
    __asm__ volatile("pushfl; popl %0" : "=r"(ef));
    return (ef & 0x200) != 0;
}

// 等待 LSR 出现 mask 位。策略（针对部分模拟器前端只在事件循环
// 被踢时消费 chardev 的问题）：
//   1) 先高频自旋：每次 inb 都会退出 TCG 执行块进模拟器主循环，
//      给前端消费机会；输出推进不依赖输入事件。
//   2) 自旋超限后 hlt 短睡（等 PIT），但 hlt 至多 8 次：
//      实测个别前端 PIT 注入偶发丢失，纯 hlt 会睡到下一个输入事件
//      （12s 停摆样本）；超限后回到纯自旋，绝不永久睡死。
//   3) 中断关闭（异常上下文，isr stub 已 cli）：纯忙等，绝不 hlt。
static uint32_t g_tx_bytes = 0;    // 已写字节数
static uint32_t g_wait_events = 0; // uart_wait 实际等待次数
static uint32_t g_hlt_count = 0;   // hlt 次数

static void uart_wait(uint8_t mask) {
    uint32_t spin = 0;
    uint32_t sleeps = 0;
    if ((inb(SERIAL_PORT + 5) & mask) == 0) g_wait_events++;
    while ((inb(SERIAL_PORT + 5) & mask) == 0) {
        if (!interrupts_enabled()) continue;  // 异常上下文：纯忙等
        // v0.6.15 注：曾试 hlt 优先（spin 1000/hlt 60）解决输出期间输入丢字，
        // 但 CI 实测启动日志([GFX])在 qemu.log 缺失（输出方向丢字），回滚。
        // 输入丢字是 QEMU 前端在输出期间的投递丢失，缓解：trigger=1 + 队列
        // 1024 + 轮询兜底（input.c/console_getchar cli 已入），建议用户
        // 批量输入 >=0.1s/行。
        if (++spin < 200000u) continue;       // 自旋段：高频 inb 踢前端
        spin = 0;
        if (++sleeps > 8) continue;           // hlt 至多 8 次，防 PIT 不投递睡死
        g_hlt_count++;
        __asm__ volatile("hlt");
    }
}

void console_get_stats(uint32_t* tx, uint32_t* waits, uint32_t* hlts) {
    if (tx) *tx = g_tx_bytes;
    if (waits) *waits = g_wait_events;
    if (hlts) *hlts = g_hlt_count;
}

static void serial_putc(char c) {
    uart_wait(0x20);        // THR/FIFO 有空间即可写（不再额外等 TEMT）
    outb(SERIAL_PORT, c);
    g_tx_bytes++;
}

// 强制排空：等 UART 把所有字节物理发完（TEMT）。
// 大块输出（cat）每个分块末尾调用，保证内容真正离开内核。
void console_flush(void) {
    uart_wait(0x40);
}

void console_init(void) { serial_init(); }

void console_clear(void) {
    // 安全清屏语义：两侧都让旧内容不可再看——
    // 屏幕：gfx_clear 覆写整个 framebuffer（含 EDID 协商裕量行），
    //       旧内容被背景色物理覆盖，不可恢复
    // 串口：\033[2J 清可视区 + \033[3J 清宿主终端回滚缓冲
    //       （没有 3J 的话，向上翻终端历史仍能看到清屏前内容）
    gfx_clear();
    console_puts("\033[2J\033[3J\033[H");
}

// 双路输出：串口（脚本/调试）+ framebuffer 屏幕（正常使用）。
// gfx_ready() 之前只走串口（gfx 初始化本身也要打印状态）。
// v0.6.30：GUI 模式静默——内核日志不再画到 framebuffer（U3 残留根因：
// GUI 运行期间 console_puts 的日志直接绘制在桌面上）。串口照常输出。
static int console_fb_silent = 0;
void console_set_fb_silent(int silent) { console_fb_silent = silent; }

void console_putc(char c) {
    if (c == '\n') serial_putc('\r');
    serial_putc(c);
    if (console_fb_silent) return;
    if (c == '\n') gfx_putc('\n');
    gfx_putc(c);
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

void console_put_hex8(uint8_t v) {
    const char* h = "0123456789ABCDEF";
    console_putc(h[(v >> 4) & 0xF]);
    console_putc(h[v & 0xF]);
}

// ==========================================
// 串口输入专门接口 (与键盘驱动解耦)
// ==========================================
char console_getchar(void) {
    // v0.6.15：cli 保护读 RBR——本函数与 IRQ4 handler 并发读同一寄存器
    // 会双读/重复（v0.6.14 实锤）。短关中断窗口（两条 inb）安全。
    unsigned long f;
    __asm__ volatile("pushfl; popl %0; cli" : "=r"(f));
    char c = 0;
    if (inb(SERIAL_PORT + 5) & 1) {
        c = (char)inb(SERIAL_PORT);
    }
    if (f & 0x200) __asm__ volatile("sti");
    return c;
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
    // v0.6.15：恢复串口轮询(RBR 读已在 console_getchar 内 cli 保护，
    // 与 IRQ4 无并发竞态)。轮询让 shell 空闲期 FIFO 消费更快，
    // IRQ4 则覆盖多任务下 shell 不轮询的场景——双通道互补。
    if (input_source_active(INPUT_SRC_SERIAL)) {
        char c = console_getchar();
        if (c != 0) input_push(c);
    }
}
