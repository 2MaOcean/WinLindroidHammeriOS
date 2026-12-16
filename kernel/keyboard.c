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

    // v0.6.32 修复：0xE0 扩展键前缀必须在"按键释放"判断**之前**处理。
    // 0xE0 & 0x80 非零——旧代码先 `if (scancode & 0x80) return;` 把 0xE0
    // 当成 break 丢弃，扩展键分支永远到不了（v0.6.28 的修复从未生效）。
    // 历史诊断 hist 也被这行拦掉，导致误判成"QEMU sendkey 不发 0xE0"。
    kbd_last_scancode = scancode;
    kbd_hist[kbd_hist_pos] = scancode;
    kbd_hist_pos = (kbd_hist_pos + 1) & 7;
    if (scancode == 0xE0) {
        e0_prefix = 1;
        kbd_ext_events++;
        return;
    }

    if (e0_prefix) {
        e0_prefix = 0;
        if (scancode & 0x80) return;  // 扩展键释放（0xE0 0xCD 等）——丢弃
        kbd_ext_mapped++;
        switch (scancode) {
        case 0x48: input_push(0x1B); input_push('['); input_push('A'); return;
        case 0x50: input_push(0x1B); input_push('['); input_push('B'); return;
        case 0x4B: input_push(0x1B); input_push('['); input_push('D'); return;
        case 0x4D: input_push(0x1B); input_push('['); input_push('C'); return;
        case 0x4F: input_push(0x1B); input_push('['); input_push('F'); return;
        case 0x47: input_push(0x1B); input_push('['); input_push('H'); return;
        case 0x1C: input_push('\n'); return;   // 小键盘 Enter
        default: return;
        }
    }

    // 忽略按键释放（高位为1）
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
