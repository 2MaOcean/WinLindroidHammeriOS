#ifndef WLHIOS_GFX_H
#define WLHIOS_GFX_H
#include "types.h"

// VBE framebuffer 图形控制台：8x16 位图字体自绘，
// 由 GRUB（Multiboot2 framebuffer tag）预设 1024x768x32 模式。

int  gfx_init(uint32_t mbi_addr);       // 0=成功（fb 可用） -1=无 fb（串口 fallback）
int  gfx_ready(void);                   // framebuffer 控制台是否已激活
void gfx_putc(char c);                  // 带光标推进与滚动
void gfx_clear(void);
void gfx_set_color(uint32_t fg, uint32_t bg); // 0x00RRGGBB
uint32_t gfx_width(void);
uint32_t gfx_height(void);

#endif

// ============ v0.6.26 图形桌面绘图原语 ============
void gfx_fill_rect(uint32_t x, uint32_t y, uint32_t w, uint32_t h, uint32_t rgb);
void gfx_fill_round(uint32_t x, uint32_t y, uint32_t w, uint32_t h, uint32_t rgb, uint32_t r);
void gfx_text_at(uint32_t x, uint32_t y, const char* s, uint32_t fg, uint32_t bg);
void gfx_text_trans(uint32_t x, uint32_t y, const char* s, uint32_t fg);

// v0.6.33 鼠标光标（反色矩形）
void gfx_invert_rect(uint32_t x, uint32_t y, uint32_t w, uint32_t h);
