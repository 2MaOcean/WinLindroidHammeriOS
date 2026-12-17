#include "mouse.h"
#include "console.h"
#include "types.h"

// v0.6.33 PS/2 鼠标驱动（8042 控制器 + IRQ12）。
//
// 初始化序列：标准 PS/2 mouse enable + "Enables data reporting" (0xF4)。
// 数据包 3 字节（bit3=0 的同步字节后跟随 2 字节）：
//   b0: [Y重|X重|Y符号|X符号|恒1|中键|右键|左键]
//   b1: X 位移（8 位，符号由 b0 bit4 决定）
//   b2: Y 位移（8 位，符号由 b0 bit5 决定；PS/2 向上为正，屏幕向下为 +）
//
// 中断里只做：收字节 → 拼包 → 更新全局状态（坐标/按键/边沿）。
// 绘制在主循环做（中断上下文不碰 framebuffer）。

static inline void outb(uint16_t p, uint8_t v) { __asm__ volatile("outb %0, %1" :: "a"(v), "Nd"(p)); }
static inline uint8_t inb(uint16_t p) { uint8_t r; __asm__ volatile("inb %1, %0" : "=a"(r) : "Nd"(p)); return r; }

static int g_mouse_ready = 0;
volatile uint32_t mouse_irq_count = 0;   // IRQ12 次数
volatile uint32_t mouse_pkt_count = 0;   // 完整包数
static volatile int g_mouse_x = 0, g_mouse_y = 0;      // 光标位置（像素）
static volatile int g_mouse_l = 0, g_mouse_r = 0;      // 按键状态（0/1）
static volatile int g_mouse_click_l = 0;               // 左键按下沿（主循环消费）
static volatile int g_mouse_click_r = 0;               // 右键按下沿
static volatile int g_mouse_moved = 0;                 // 移动标记
static int g_mouse_maxx = 1024, g_mouse_maxy = 768;
static uint8_t g_pkt[3];
static int g_pkt_i = 0;
static int g_have_pkt = 0;

int mouse_ready(void) { return g_mouse_ready; }
int mouse_x(void) { return g_mouse_x; }
int mouse_y(void) { return g_mouse_y; }
int mouse_left(void) { return g_mouse_l; }
int mouse_right(void) { return g_mouse_r; }

int mouse_take_click_left(void) { int v = g_mouse_click_l; g_mouse_click_l = 0; return v; }
int mouse_take_click_right(void) { int v = g_mouse_click_r; g_mouse_click_r = 0; return v; }
int mouse_take_moved(void) { int v = g_mouse_moved; g_mouse_moved = 0; return v; }

static void mouse_feed(uint8_t b);

void mouse_set_bounds(int w, int h) {
    g_mouse_maxx = w; g_mouse_maxy = h;
    if (g_mouse_x >= w) g_mouse_x = w - 1;
    if (g_mouse_y >= h) g_mouse_y = h - 1;
}

// 向 8042 控制器发命令（等输入缓冲空）
static void ps2_wait_write(void) {
    for (int i = 0; i < 100000; i++) {
        if (!(inb(0x64) & 0x02)) return;
    }
}

// 向鼠标发命令（经 8042 的 "写鼠标" 0xD4）
static void mouse_cmd(uint8_t cmd) {
    ps2_wait_write();
    outb(0x64, 0xD4);
    ps2_wait_write();
    outb(0x60, cmd);
}

// 等鼠标应答（0xFA）
static int mouse_wait_ack(void) {
    for (int i = 0; i < 100000; i++) {
        if (inb(0x64) & 0x01) {
            return inb(0x60) == 0xFA;
        }
    }
    return 0;
}

// 初始化 PS/2 鼠标。成功后 IRQ12 进入 mouse_interrupt_handler。
int mouse_init(int fb_w, int fb_h) {
    g_mouse_maxx = fb_w > 0 ? fb_w : 1024;
    g_mouse_maxy = fb_h > 0 ? fb_h : 768;
    g_mouse_x = g_mouse_maxx / 2;
    g_mouse_y = g_mouse_maxy / 2;

    // 0. 使能 8042 aux 端口（鼠标）
    ps2_wait_write();
    outb(0x64, 0xA8);
    // 1. 使能 PS/2 设备端口 2（鼠标）中断：命令字节 bit1=1
    ps2_wait_write();
    outb(0x64, 0x20);                     // 读配置字节
    ps2_wait_write();
    // 等输出缓冲有数据
    uint8_t cfg = 0xFF;
    for (int i = 0; i < 100000; i++) {
        if (inb(0x64) & 0x01) { cfg = inb(0x60); break; }
    }
    if (cfg != 0xFF) {
        cfg |= 0x02;                      // bit1: 使能鼠标 IRQ12
        cfg &= (uint8_t)~0x20;            // bit5: 使能鼠标时钟
        ps2_wait_write();
        outb(0x64, 0x60);
        ps2_wait_write();
        outb(0x60, cfg);
    }

    // 2. 让鼠标进入默认参数（可选）+ 开流模式
    mouse_cmd(0xF6);                      // Set Defaults
    mouse_wait_ack();
    mouse_cmd(0xF4);                      // Enable Data Reporting
    if (!mouse_wait_ack()) {
        console_puts("[MOUSE] no PS/2 mouse response\n");
        return -1;
    }
    // 消费可能残留的 0xAA（BAT 完成）/ 0x00 状态字节
    for (int i = 0; i < 4; i++) {
        if (inb(0x64) & 0x01) (void)inb(0x60);
    }
    g_mouse_ready = 1;
    g_pkt_i = 0; g_have_pkt = 0;
    console_puts("[MOUSE] PS/2 mouse ready\n");
    return 0;
}

// v0.6.33 轮询兜底：PIT tick(100Hz) 调用。8042 输出缓冲若有 AUX（鼠标）
// 数据（0x64 bit0=OBF 且 bit5=AUX），读 0x60 交给包状态机。
// 真机/QEMU 上 IRQ12 未接通（配置字节写失败/BIOS 禁用）时仍然可用。
void mouse_poll(void) {
    if (!g_mouse_ready) return;
    for (int guard = 0; guard < 8; guard++) {
        uint8_t st = inb(0x64);
        if (!(st & 0x01)) return;
        if (!(st & 0x20)) return;      // 不是鼠标数据（键盘数据留给 IRQ1）
        uint8_t b = inb(0x60);
        mouse_feed(b);
    }
}

// 收 1 字节：3 字节包状态机
static void mouse_feed(uint8_t b) {
    if (g_pkt_i == 0) {
        // 同步字节：bit3 必须为 1（0x08）
        if (!(b & 0x08)) return;
        g_pkt[0] = b;
        g_pkt_i = 1;
        return;
    }
    g_pkt[g_pkt_i++] = b;
    if (g_pkt_i < 3) return;
    g_pkt_i = 0;
    mouse_pkt_count++;

    uint8_t st = g_pkt[0];
    int dx = (int)(int8_t)g_pkt[1];
    int dy = (int)(int8_t)g_pkt[2];
    // v0.6.33 符号修正：PS/2 数据包 b1/b2 本身已是 8 位补码
    //（status bit4/bit5 是符号位的副本，不是额外取反标志）。
    // 之前 `if (st & 0x10) dx = -dx` 把负位移翻正，x 方向反了。
    if (dx < -127 || dx > 127 || dy < -127 || dy > 127) { dx = 0; dy = 0; }

    if (dx || dy) {
        int nx = g_mouse_x + dx;
        int ny = g_mouse_y - dy;          // PS/2: 上为正 → 屏幕 y 向下
        if (nx < 0) nx = 0;
        if (ny < 0) ny = 0;
        if (nx >= g_mouse_maxx) nx = g_mouse_maxx - 1;
        if (ny >= g_mouse_maxy) ny = g_mouse_maxy - 1;
        g_mouse_x = nx;
        g_mouse_y = ny;
        g_mouse_moved = 1;
    }

    int l = st & 0x01;
    int r = st & 0x02;
    if (l && !g_mouse_l) g_mouse_click_l = 1;
    if (r && !g_mouse_r) g_mouse_click_r = 1;
    g_mouse_l = l;
    g_mouse_r = r;
}

// IRQ12 处理：收 1 字节
void mouse_interrupt_handler(void) {
    if (!g_mouse_ready) { (void)inb(0x60); return; }
    mouse_irq_count++;
    mouse_feed(inb(0x60));
}
