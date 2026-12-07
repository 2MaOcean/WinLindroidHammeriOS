#include "input.h"
#include "console.h"
#include "types.h"

#define INPUT_BUF_SIZE 1024
static char buffer[INPUT_BUF_SIZE];
static volatile int head = 0;
static volatile int tail = 0;
static uint32_t g_drops = 0; // 环满丢弃的字符数（serialstat 可见）
// 图形模式后默认双源：PS/2 键盘（正常使用）+ 串口（脚本自动化）。
// 两路同时有输入会双份字符，可用 `input serial|keyboard` 收窄。
static int source = INPUT_SRC_BOTH;

void input_set_source(int src_flags) {
    if (src_flags >= 0 && src_flags <= INPUT_SRC_BOTH) source = src_flags;
}
int input_get_source(void) { return source; }
int input_source_active(int src_flag) { return (source & src_flag) != 0; }

void input_push(char c) {
    int next = (head + 1) % INPUT_BUF_SIZE;
    if (next != tail) {
        buffer[head] = c;
        head = next;
    } else {
        g_drops++; // 环满：丢弃并计数，不再静默
    }
}

uint32_t input_get_drops(void) { return g_drops; }

char input_getchar(void) {
    // 空闲轮询兜底(v0.6.15)：shell 空闲时本函数被高频调用，主动拉取
    // 让 UART FIFO 尽快清空——纯 IRQ 消费延迟高，QEMU 前端 FIFO 满即丢
    // (0.02s 间隔丢 88% 实测)。拉取路径的 RBR 并发已由 console_getchar
    // 的 cli 保护消除(v0.6.14 的竞态根因)。
    if (head == tail) {
        char sc = console_getchar();
        if (sc) input_push(sc);
    }
    if (head == tail) return 0;
    char c = buffer[tail];
    tail = (tail + 1) % INPUT_BUF_SIZE;
    return c;
}
