#include "input.h"
#include "console.h"
#include "types.h"

#define INPUT_BUF_SIZE 4096  // v0.6.20：1024→4096（8KB 静态）——单次粘贴
                             // 批量可 >1KB（80 行=1040B 曾直接打满），扩容吸收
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

// v0.6.20：唯一调用方 = IRQ4 serial handler（单生产者铁律恢复）。
// 旧版 shell 上下文（poll/getchar 兜底）也 push——双生产者并发写 head
// 是 v0.6.15-v0.6.19 间歇丢字/丢行边界/误报 drops 的统一根因。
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
    // v0.6.20 重写（修 P0 输入链，用户 oe 取证实锤）：
    // 旧版兜底路径（队列空时 console_getchar 拉到字节再 input_push）使
    // input_push 拥有两个生产者——IRQ4 handler 与 shell 上下文并发
    // 写 head：SPSC 环形被破坏 → 字节覆盖丢失（低速随机丢单字符/丢
    // '\n' 造成行边界丢失，20 行粘贴全部并作错命令）+ head 错乱误判
    // 队满（drops=134 但总字节远小于 1023）。
    // 修复：拉取的字节**直接返回，不经过队列**；且拉取在 cli 窗口内
    // 完成（IRQ 不能插队入队，杜绝"先拉新字节、后消费旧字节"的乱序）。
    // 从此 input_push 仅 IRQ handler 一个生产者，SPSC 前提恢复。
#if defined(__x86__)
    unsigned long f;
    __asm__ volatile("pushfl; popl %0; cli" : "=r"(f));
#else
    unsigned long f = 0;   // aarch64：DAIF 保存/屏蔽（无中断驱动时不必要，恒单核轮询）
#endif
    char c = 0;
    if (head == tail) {
        c = console_getchar();   // cli 窗口内直拉 UART（console_getchar 自身 cli 嵌套安全）
    } else {
        c = buffer[tail];
        tail = (tail + 1) % INPUT_BUF_SIZE;
    }
    // v0.6.23：CRLF 归一化——"\r\n" 作为一个回车递交（消费掉紧跟的 '\n'）。
    // 修复：CI 脚本/粘贴发送 "cmd\r\n" 时，旧逻辑递出 '\r'+('\n') 两个
    // 回车——shell 只吃 '\r'，残留 '\n' 会被下一个读者（如 Linux 程序
    // 的 read(0)）当成空行。Windows 风格换行与 Unix 换行在此归一。
    if (c == '\r') {
        // cli 窗口内消费后续 '\n'（避免与 IRQ 生产者交错）
#if defined(__x86__)
        if (head != tail) {
            char n2 = buffer[tail];
            if (n2 == '\n') tail = (tail + 1) % INPUT_BUF_SIZE;
        } else {
            char n2 = console_getchar();
            if (n2 == '\n') c = '\n';
            else if (n2) {
                // 非 '\n'：塞回队列（仍是单生产者窗口内操作）
                int next = (head + 1) % INPUT_BUF_SIZE;
                if (next != tail) { buffer[head] = n2; head = next; }
            }
            goto done_crlf;
        }
        c = '\n';
done_crlf:;
#else
        if (head != tail && buffer[tail] == '\n')
            tail = (tail + 1) % INPUT_BUF_SIZE;
        c = '\n';
#endif
    }
#if defined(__x86__)
    if (f & 0x200) __asm__ volatile("sti");
#endif
    if (c && !input_source_active(INPUT_SRC_SERIAL)
        && (c == '\r' || c == '\n')) {
        // keyboard-only 下的串口回车紧急恢复（原 console_poll_input 逻辑移入）
        input_set_source(INPUT_SRC_BOTH);
        console_puts("\n[INPUT] Serial Enter detected: input source switched back to both.\n");
    }
    return c;
}
