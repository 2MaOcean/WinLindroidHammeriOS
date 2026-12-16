#ifndef WLHIOS_KEYBOARD_H
#define WLHIOS_KEYBOARD_H
char keyboard_getchar(void);
void keyboard_push(char c);
#endif

// v0.6.30 诊断计数器（serialstat 可见）
extern volatile unsigned int kbd_ext_events;
extern volatile unsigned int kbd_ext_mapped;
extern volatile unsigned int kbd_last_scancode;
extern volatile unsigned int kbd_hist[8];
extern volatile int kbd_hist_pos;
