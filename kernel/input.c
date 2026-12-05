#include "input.h"
#include "types.h"

#define INPUT_BUF_SIZE 256
static char buffer[INPUT_BUF_SIZE];
static volatile int head = 0;
static volatile int tail = 0;
static int source = INPUT_SRC_SERIAL; // 默认仅串口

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
    }
}

char input_getchar(void) {
    if (head == tail) return 0;
    char c = buffer[tail];
    tail = (tail + 1) % INPUT_BUF_SIZE;
    return c;
}
