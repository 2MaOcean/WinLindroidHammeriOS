#ifndef WLHIOS_MOUSE_H
#define WLHIOS_MOUSE_H
#include "types.h"

// v0.6.33 PS/2 鼠标（IRQ12）。中断里更新状态，主循环消费边沿。
int  mouse_ready(void);
int  mouse_x(void);
int  mouse_y(void);
int  mouse_left(void);
int  mouse_right(void);
int  mouse_take_click_left(void);   // 取走左键按下沿（0/1）
int  mouse_take_click_right(void);  // 取走右键按下沿
int  mouse_take_moved(void);        // 取走"移动过"标记
void mouse_set_bounds(int w, int h);
int  mouse_init(int fb_w, int fb_h);
void mouse_interrupt_handler(void);
void mouse_poll(void);

#endif
extern volatile unsigned int mouse_irq_count;
extern volatile unsigned int mouse_pkt_count;
