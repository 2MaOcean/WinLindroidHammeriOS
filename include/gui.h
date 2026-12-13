#ifndef WLHIOS_GUI_H
#define WLHIOS_GUI_H

// v0.6.26 图形桌面（现代扁平化）：进入 GUI 主循环，Esc/Terminal 退出回 shell。
// 需要 framebuffer（gfx_ready），否则提示后返回。
void gui_run(void);

#endif
