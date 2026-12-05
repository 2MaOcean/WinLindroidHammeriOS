#ifndef WLHIOS_INPUT_H
#define WLHIOS_INPUT_H
#include "types.h"

// 输入源开关：避免串口与 PS/2 键盘同时有输入时字符双份。
// 默认仅串口（QEMU/UTM 场景），可用 `input` 命令切换。
#define INPUT_SRC_SERIAL   1
#define INPUT_SRC_KEYBOARD 2
#define INPUT_SRC_BOTH     (INPUT_SRC_SERIAL | INPUT_SRC_KEYBOARD)

void input_set_source(int src_flags);
int  input_get_source(void);
int  input_source_active(int src_flag);
uint32_t input_get_drops(void); // 环满丢弃计数

void input_push(char c);
char input_getchar(void);

#endif
