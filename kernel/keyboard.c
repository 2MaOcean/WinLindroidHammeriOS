#include "keyboard.h"
#include "input.h"
#include "types.h"

static inline uint8_t inb(uint16_t port) {
    uint8_t r;
    __asm__ volatile ("inb %1, %0" : "=a"(r) : "Nd"(port));
    return r;
}

static int shift_pressed = 0;
static int e0_prefix = 0;
// v0.6.30 诊断：0xE0 路径计数（serialstat 的 kbd 行可见）
volatile uint32_t kbd_ext_events = 0;    // 0xE0 前缀收到次数
volatile uint32_t kbd_ext_mapped = 0;    // 扩展键成功映射次数
volatile uint32_t kbd_last_scancode = 0; // 最后一个 scancode
// v0.6.30：scancode 历史环形（最近 8 个）——诊断 QEMU sendkey 注入
// 是否携带 0xE0 前缀（本环境实测疑似丢失，serialstat 的 kbd_hist 行）
volatile unsigned int kbd_hist[8] = {0};
volatile int kbd_hist_pos = 0;

// 标准 US 键盘映射表
static const char keymap_lower[] = {
    0,  27, '1', '2', '3', '4', '5', '6', '7', '8', '9', '0', '-', '=', '\b',
    '\t', 'q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p', '[', ']', '\n',
    0, 'a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l', ';', '\'', '`', 0,
    '\\', 'z', 'x', 'c', 'v', 'b', 'n', 'm', ',', '.', '/', 0, '*', 0, ' '
};

static const char keymap_upper[] = {
    0,  27, '!', '@', '#', '$', '%', '^', '&', '*', '(', ')', '_', '+', '\b',
    '\t', 'Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P', '{', '}', '\n',
    0, 'A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L', ':', '"', '~', 0,
    '|', 'Z', 'X', 'C', 'V', 'B', 'N', 'M', '<', '>', '?', 0, '*', 0, ' '
};

void keyboard_interrupt_handler(void) {
    if (!input_source_active(INPUT_SRC_KEYBOARD)) return; // 键盘源被关闭时不采集
    uint8_t scancode = inb(0x60);

    // Shift 按下与释放
    if (scancode == 0x2A || scancode == 0x36) { shift_pressed = 1; return; }
    if (scancode == 0xAA || scancode == 0xB6) { shift_pressed = 0; return; }

    // 忽略按键释放（高位为1）
    if (scancode & 0x80) return;

    // v0.6.28：0xE0 扩展键前缀——方向键/End/Home 等
    kbd_last_scancode = scancode;
    kbd_hist[kbd_hist_pos] = scancode;
    kbd_hist_pos = (kbd_hist_pos + 1) & 7;
    if (scancode == 0xE0) {
        // break 序列的 0xE0（如 0xE0 0xCD）与 make 相同——无法区分，
        // 但 break 的第二字节高位为 1 会被"忽略释放"分支吃掉，
        // e0_prefix 会残留 → 下一个真实按键被误判。用释放分支清零：
        e0_prefix = 1;
        kbd_ext_events++;
        return;
    }

    if (e0_prefix) {
        e0_prefix = 0;
        if (scancode & 0x80) return;  // 扩展键释放——丢弃（prefix 已清）
        kbd_ext_mapped++;
        switch (scancode) {
        case 0x48: input_push(0x1B); input_push('['); input_push('A'); return;
        case 0x50: input_push(0x1B); input_push('['); input_push('B'); return;
        case 0x4B: input_push(0x1B); input_push('['); input_push('D'); return;
        case 0x4D: input_push(0x1B); input_push('['); input_push('C'); return;
        case 0x4F: input_push(0x1B); input_push('['); input_push('F'); return;
        case 0x47: input_push(0x1B); input_push('['); input_push('H'); return;
        default: return;
        }
    }

    // 忽略按键释放（高位为1）——移到 e0_prefix 处理之后（扩展键释放
    // 需要 prefix 清零逻辑）
    if (scancode & 0x80) return;

    char c = 0;
    if (scancode < sizeof(keymap_lower)) {
        c = shift_pressed ? keymap_upper[scancode] : keymap_lower[scancode];
    }

    if (c != 0) {
        input_push(c); // 统一送入输入子系统
    }
}

// 保留这个空函数是为了兼容旧接口，但逻辑已移至 input.c
char keyboard_getchar(void) {
    return input_getchar();
}
