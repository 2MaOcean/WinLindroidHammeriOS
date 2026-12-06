#include "input.h"
#include "console.h"
#include "types.h"

#define INPUT_BUF_SIZE 256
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
    if (head == tail) {
        // v0.6.12 P3 多任务：shell 主循环切走后无人轮询串口，user 程序
        // GETCHAR 时在此直接拉取串口字节（键盘本就 IRQ1 中断驱动不受影响）
        char sc = console_getchar();
        if (sc) input_push(sc);
    }
    if (head == tail) return 0;
    char c = buffer[tail];
    tail = (tail + 1) % INPUT_BUF_SIZE;
    return c;
}
