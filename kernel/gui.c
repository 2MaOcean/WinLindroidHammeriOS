#include "gui.h"
#include "gfx.h"
#include "idt.h"
#include "mouse.h"
#include "rtc.h"
#include "pmm.h"
#include "net.h"
#include "vfs.h"
#include "permission.h"
#include "heap.h"
#include "input.h"
#include "console.h"
#include "version.h"
#include "types.h"

// v0.6.33 图形桌面（现代扁平化设计 + 鼠标）。
//
// 设计语言：纯色扁平、无渐变阴影、圆角卡片、高对比留白。
//   背景      #171721（深灰蓝）
//   顶栏      #1F1F2E（32px：左 logo，右权限徽章 + RTC 时钟）
//   卡片      #24243A，选中边框 #4C8DFF（2px），悬停反馈
//   强调      #4C8DFF / #FFB454 / #4CC9A8（图标几何色）
//
// 交互（键盘 + PS/2 鼠标）：
//   ←/→ 或 A/D   切换选中卡片
//   Enter / 左键  打开
//   Esc / 右键    返回桌面 / 关闭窗口
//   ↑/↓          Files 列表滚动
//   Enter 目录   进入目录（Backspace 返回上级）
//
// 应用：Terminal（退出 GUI 回字符 shell）、Files（RAMFS 浏览）、About。

// ---------------- 扁平色板 ----------------
#define C_BG        0x171721u
#define C_BAR       0x1F1F2Eu
#define C_CARD      0x24243Au
#define C_CARD_HOV  0x2E2E4Au
#define C_CARD_SEL  0x2B2B45u
#define C_ACCENT    0x4C8DFFu
#define C_ACCENT2   0xFFB454u
#define C_ACCENT3   0x4CC9A8u
#define C_TEXT      0xEAEAF2u
#define C_DIM       0x9A9AB0u
#define C_SELBRD    0x4C8DFFu
#define C_WIN       0xFAFAFCu
#define C_WINTXT    0x1A1A24u
#define C_HOVER     0x8FB4FFu

// ---------------- 布局 ----------------
#define BAR_H      32
#define CARD_W     132
#define CARD_H     148
#define CARD_GAP   28
#define CARD_Y     140

typedef enum { APP_TERMINAL = 0, APP_FILES, APP_ABOUT, APP_COUNT } app_id_t;
static const char* app_names[APP_COUNT] = { "Terminal", "Files", "About" };
static const char* app_descs[APP_COUNT] = {
    "exit to shell", "browse files", "system info" };

static int sel = 0;          // 选中的卡片
static int running = 0;
static int hover = -1;       // 鼠标悬停的卡片（-1 无）

// ---------------- 鼠标光标（反色矩形，低开销） ----------------
static int cur_x = -1, cur_y = -1;   // 上次光标位置（-1=尚未显示）
static void cursor_hide(void) {
    if (cur_x >= 0) gfx_invert_rect((uint32_t)cur_x, (uint32_t)cur_y, 8, 12);
    cur_x = cur_y = -1;
}
static void cursor_show(int x, int y) {
    if (x < 0) x = 0; if (y < 0) y = 0;
    if (x > (int)gfx_width() - 8) x = (int)gfx_width() - 8;
    if (y > (int)gfx_height() - 12) y = (int)gfx_height() - 12;
    cur_x = x; cur_y = y;
    gfx_invert_rect((uint32_t)x, (uint32_t)y, 8, 12);
}
static void cursor_after_redraw(void);
// 整屏重绘后：旧光标区域已被覆盖，重置状态再按当前鼠标位置画一次
static void cursor_after_redraw(void) {
    cur_x = -1; cur_y = -1;
    if (mouse_ready()) cursor_show(mouse_x(), mouse_y());
}

// ---------------- 键盘（ESC 序列解析方向键） ----------------
// 状态机版本：3 字符 ESC[C/D/A/B 可能在不同轮询周期到达
// v0.6.32 修复：单按 Esc 是 0x1B 单字节，没有后续 '['——旧状态机
// 会永久等 '[' 把 Esc 吞掉。用 tick 超时：ESC 之后 ~3 tick(30ms)
// 没等到 '[' 就当作 Esc 键返回。
static int esc_state = 0;  // 0=正常, 1=等'[', 2=等方向码
static uint32_t esc_tick = 0;
static int esc_empty = 0;
static char gui_getkey(void) {
    char c = input_getchar();
    if (c == 0) {
        if (esc_state > 0) {
            c = input_getchar();
            if (c == 0) {
                // v0.6.33：单按 Esc 是单字节 0x1B，后面没有 '['。
                // 之前依赖 tick 超时（30ms）——但 tick 在 GUI 忙轮询下
                // 可能不推进（或串口输入与 tick 不同步），Esc 被吞。
                // ESC[ 三字节在串口 FIFO / PS/2 中断里是连续到达的，
                // 两次读空即可判定为单 Esc，立即交回 0x1B。
                if (esc_state == 1) {
                    esc_empty++;
                    if (esc_empty >= 2 || (timer_get_ticks() - esc_tick) >= 3) {
                        esc_state = 0; esc_empty = 0;
                        return 0x1B;
                    }
                }
                return 0;
            }
        } else {
            return 0;
        }
    }
    if (esc_state == 1) {
        esc_state = 0;
        if (c == '[') { esc_state = 2; return 0; }
        return c;
    }
    if (esc_state == 2) {
        esc_state = 0;
        switch (c) {
        case 'A': return 'U';
        case 'B': return 'D';
        case 'C': return 'R';
        case 'D': return 'L';
        default:  return c;
        }
    }
    if (c == 0x1B) { esc_state = 1; esc_empty = 0; esc_tick = timer_get_ticks(); return 0; }  // ESC 开始
    return c;
}

// ---------------- 绘制 ----------------
static uint32_t klen_g(const char* s) { uint32_t n = 0; while (s[n]) n++; return n; }
static void str_cpy(char* d, const char* s, uint32_t cap) {
    uint32_t i = 0; while (s[i] && i + 1 < cap) { d[i] = s[i]; i++; } d[i] = 0;
}
static void str_cat(char* d, const char* s, uint32_t cap) {
    uint32_t i = 0; while (d[i]) i++;
    uint32_t j = 0; while (s[j] && i + 1 < cap) d[i++] = s[j++];
    d[i] = 0;
}
static void u32_to_str(uint32_t v, char* out) {
    char nb[12]; int bi = 0;
    if (!v) nb[bi++] = '0';
    while (v) { nb[bi++] = (char)('0' + v % 10); v /= 10; }
    int k = 0; while (bi) out[k++] = nb[--bi];
    out[k] = 0;
}
static void two_digits(uint32_t v, char* out) {
    out[0] = (char)('0' + (v / 10) % 10);
    out[1] = (char)('0' + v % 10);
    out[2] = 0;
}

static void draw_icon_terminal(uint32_t x, uint32_t y) {
    gfx_fill_round(x, y, 64, 64, 0x10101C, 10);
    gfx_text_trans(x + 14, y + 24, ">_", 0xEAEAF2);
}
static void draw_icon_folder(uint32_t x, uint32_t y) {
    gfx_fill_round(x, y + 8, 64, 48, C_ACCENT2, 8);
    gfx_fill_round(x, y, 28, 16, C_ACCENT2, 6);
    gfx_fill_round(x + 6, y + 24, 52, 26, 0xFFD28A, 4);
}
static void draw_icon_about(uint32_t x, uint32_t y) {
    gfx_fill_round(x, y, 64, 64, C_ACCENT3, 32);
    gfx_text_trans(x + 27, y + 22, "i", 0x10301F);
}

static void draw_card(uint32_t idx, uint32_t x) {
    uint32_t sel_now = ((uint32_t)sel == idx);
    uint32_t hov = ((uint32_t)hover == idx);
    uint32_t bg = sel_now ? C_CARD_SEL : (hov ? C_CARD_HOV : C_CARD);
    gfx_fill_round(x, CARD_Y, CARD_W, CARD_H, bg, 12);
    if (sel_now) {
        for (uint32_t i = 0; i < 2; i++) {
            gfx_fill_rect(x - 2, CARD_Y - 2 + i, CARD_W + 4, 1, C_SELBRD);
            gfx_fill_rect(x - 2, CARD_Y + CARD_H + 1 + i, CARD_W + 4, 1, C_SELBRD);
            gfx_fill_rect(x - 2 + i, CARD_Y - 2, 1, CARD_H + 4, C_SELBRD);
            gfx_fill_rect(x + CARD_W + 1 - i, CARD_Y - 2, 1, CARD_H + 4, C_SELBRD);
        }
    } else if (hov) {
        // 悬停反馈：顶部 2px 主题色细条
        gfx_fill_rect(x + 16, CARD_Y + 1, CARD_W - 32, 2, C_HOVER);
    }
    uint32_t ix = x + (CARD_W - 64) / 2;
    if (idx == APP_TERMINAL) draw_icon_terminal(ix, CARD_Y + 18);
    else if (idx == APP_FILES) draw_icon_folder(ix, CARD_Y + 18);
    else draw_icon_about(ix, CARD_Y + 18);
    uint32_t tw = 8 * klen_g(app_names[idx]);
    gfx_text_trans(x + (CARD_W - tw) / 2, CARD_Y + CARD_H - 44, app_names[idx],
                   sel_now ? 0xFFFFFFu : C_DIM);
    uint32_t dw = 8 * klen_g(app_descs[idx]);
    if (dw < CARD_W)
        gfx_text_trans(x + (CARD_W - dw) / 2, CARD_Y + CARD_H - 26, app_descs[idx],
                       sel_now ? 0x9FB4D8u : 0x6A6A80u);
}

static void draw_bar_time(void) {
    uint32_t W = gfx_width();
    uint8_t hh = 0, mm = 0, ss = 0;
    char tb[16];
    if (rtc_read(&hh, &mm, &ss) == 0) {
        two_digits(hh, tb);
        tb[2] = ':';
        two_digits(mm, tb + 3);
    } else {
        // RTC 不可用：显示 uptime
        uint32_t secs = timer_get_seconds();
        char nb[16]; u32_to_str(secs, nb);
        str_cpy(tb, "up ", sizeof(tb)); str_cat(tb, nb, sizeof(tb)); str_cat(tb, "s", sizeof(tb));
        str_cat(tb, "     ", sizeof(tb));
    }
    uint32_t tw = 8 * klen_g(tb);
    gfx_text_trans(W - tw - 12, 8, tb, C_TEXT);
}

static void draw_desktop_raw(void);
static void draw_desktop(void) {
    draw_desktop_raw();
    cursor_after_redraw();
}
static void draw_desktop_raw(void) {
    uint32_t W = gfx_width(), H = gfx_height();
    gfx_fill_rect(0, 0, W, H, C_BG);
    // 顶栏
    gfx_fill_rect(0, 0, W, BAR_H, C_BAR);
    gfx_text_trans(12, 8, "WLH OS", 0xFFFFFFu);
    {   // 副标题：版本号短形式（第一个空格前）
        char vb[24];
        uint32_t i = 0;
        while (WLH_VERSION[i] && WLH_VERSION[i] != ' ' && i + 1 < sizeof(vb)) {
            vb[i] = WLH_VERSION[i]; i++;
        }
        vb[i] = 0;
        gfx_text_trans(90, 8, vb, C_DIM);
    }
    // 右侧：权限徽章 + 时钟
    const char* lvl = perm_level_name(perm_get_level());
    uint32_t dot = (perm_get_level() >= PERM_ROOT) ? 0xFF6B6Bu :
                   (perm_get_level() == PERM_ADMIN) ? C_ACCENT2 : C_ACCENT3;
    uint32_t lw = 8 * klen_g(lvl);
    gfx_fill_round(W - lw - 120, 9, 12, 12, dot, 6);
    gfx_text_trans(W - lw - 100, 8, lvl, C_TEXT);
    draw_bar_time();
    // 卡片行
    uint32_t total = APP_COUNT * CARD_W + (APP_COUNT - 1) * CARD_GAP;
    uint32_t x0 = (W - total) / 2;
    for (uint32_t i = 0; i < APP_COUNT; i++) draw_card(i, x0 + i * (CARD_W + CARD_GAP));
    // 底部提示
    gfx_text_trans(12, H - 24, "arrows/A D: select   Enter: open   Esc: exit to shell", C_DIM);
}

// 鼠标是否落在某张卡片上
static int card_at(int x, int y) {
    uint32_t W = gfx_width();
    uint32_t total = APP_COUNT * CARD_W + (APP_COUNT - 1) * CARD_GAP;
    uint32_t x0 = (W - total) / 2;
    if (y < (int)CARD_Y || y >= (int)(CARD_Y + CARD_H)) return -1;
    for (uint32_t i = 0; i < APP_COUNT; i++) {
        uint32_t cx = x0 + i * (CARD_W + CARD_GAP);
        if (x >= (int)cx && x < (int)(cx + CARD_W)) return (int)i;
    }
    return -1;
}

// ---------------- Files 窗口（支持鼠标 + 进入目录） ----------------
#define FILES_MAX 14
static void run_files(void) {
    fs_node_t* cur_dir = vfs_get_cwd();
    uint32_t W = gfx_width(), H = gfx_height();
    uint32_t win_w = W - 224; if (win_w > 800) win_w = 800;
    uint32_t win_x = (W - win_w) / 2;
    uint32_t win_y = (H - 560) / 2; if (H < 560 + 60) win_y = 60;
    int sel_i = 0;
    int scroll = 0;
    int redraw = 1;
    int exit_w = 0;
    fs_node_t* entries[FILES_MAX + 1];
    int n = 0;
    char preview[240];
    for (int i = 0; i < 240; i++) preview[i] = 0;
    cursor_hide();
    for (;;) {
        // 重扫目录（进入目录/返回上级后）
        n = 0;
        for (fs_node_t* ch = cur_dir->first_child; ch && n < FILES_MAX + 1; ch = ch->next_sibling)
            entries[n++] = ch;
        sel_i = 0; scroll = 0;
        while (!exit_w) {
            if (redraw) {
                gfx_fill_rect(0, 0, W, H, C_BG);
                gfx_fill_round(win_x, win_y, win_w, 560, C_WIN, 10);
                gfx_fill_round(win_x, win_y, win_w, 36, 0xE4E4EE, 10);
                gfx_text_trans(win_x + 16, win_y + 8, "Files - ", C_WINTXT);
                char pb[128];
                {
                    const char* comps[16];
                    int nc = 0;
                    fs_node_t* dn = cur_dir;
                    while (dn && dn->parent && nc < 16) { comps[nc++] = dn->name; dn = dn->parent; }
                    uint32_t pi = 0;
                    for (int ci = nc - 1; ci >= 0; ci--) {
                        if (pi + 1 < sizeof(pb)) pb[pi++] = '/';
                        const char* nm = comps[ci];
                        for (int k = 0; nm[k] && pi + 1 < sizeof(pb); k++) pb[pi++] = nm[k];
                    }
                    if (pi == 0) { pb[0] = '/'; pi = 1; }
                    pb[pi] = 0;
                }
                gfx_text_trans(win_x + 80, win_y + 8, pb, C_WINTXT);
                gfx_text_trans(win_x + win_w - 90, win_y + 8, "Esc back", 0x8888A0);
                for (int i = 0; i < FILES_MAX; i++) {
                    int idx = scroll + i;
                    if (idx >= n) break;
                    fs_node_t* e = entries[idx];
                    uint32_t y = win_y + 52 + i * 28;
                    if (idx == sel_i) gfx_fill_rect(win_x + 16, y - 4, win_w - 32, 26, 0xDCE8FF);
                    if (e->flags == VFS_DIR) {
                        gfx_fill_round(win_x + 20, y, 18, 14, C_ACCENT2, 3);
                        gfx_text_at(win_x + 48, y, e->name, C_WINTXT, C_WIN);
                        gfx_text_at(win_x + win_w - 160, y, "<dir>", 0x8888A0, C_WIN);
                    } else {
                        gfx_text_at(win_x + 48, y, e->name, C_WINTXT, C_WIN);
                        gfx_text_at(win_x + win_w - 200, y, "bytes:", 0x8888A0, C_WIN);
                        char nb[16]; u32_to_str(e->size, nb);
                        gfx_text_at(win_x + win_w - 140, y, nb, C_WINTXT, C_WIN);
                    }
                }
                if (n == 0) gfx_text_at(win_x + 48, win_y + 60, "(empty)", 0x8888A0, C_WIN);
                gfx_fill_rect(win_x + 16, win_y + 460, win_w - 32, 84, 0xEFEFF6);
                gfx_text_at(win_x + 28, win_y + 468, "preview:", 0x8888A0, 0xEFEFF6);
                gfx_text_at(win_x + 28, win_y + 490, preview, C_WINTXT, 0xEFEFF6);
                gfx_text_at(win_x + 28, win_y + 512, "Enter: open   Backspace: up   Esc: back", 0x8888A0, 0xEFEFF6);
                cursor_after_redraw();
                redraw = 0;
            }
            // 鼠标
            int moved = mouse_take_moved();
            int click = mouse_take_click_left();
            int rclick = mouse_take_click_right();
            if (moved && mouse_ready()) {
                cursor_hide();
                cursor_show(mouse_x(), mouse_y());
            }
            if (click && mouse_ready()) {
                int my = mouse_y();
                if (my >= (int)win_y + 52 && my < (int)win_y + 52 + FILES_MAX * 28) {
                    int row = (my - (int)(win_y + 52)) / 28;
                    int idx = scroll + row;
                    if (idx < n) {
                        sel_i = idx;
                        // 预览
                        for (int i = 0; i < 240; i++) preview[i] = 0;
                        fs_node_t* e = entries[idx];
                        if (e->flags == VFS_FILE && e->size > 0) {
                            char pb2[32];
                            vfs_read_raw_at(e, 0, pb2, 27);
                            for (int i = 0; i < 27 && i < (int)e->size; i++) {
                                char c2 = pb2[i];
                                preview[i] = (c2 >= ' ' && c2 <= '~') ? c2 : '.';
                            }
                        } else if (e->flags == VFS_DIR) {
                            str_cpy(preview, "<dir>", sizeof(preview));
                        }
                        redraw = 1;
                    }
                }
            }
            if (rclick) { exit_w = 1; break; }

            char k = gui_getkey();
            if (k == 0x1B) { exit_w = 1; break; }
            else if (k == 'D' || k == 'B' || k == 'd' || k == 's') {
                if (sel_i < n - 1 && sel_i < FILES_MAX - 1) { sel_i++; redraw = 1; }
                else if (scroll + sel_i < n - 1) { scroll++; redraw = 1; }
            }
            else if (k == 'U' || k == 'A' || k == 'u' || k == 'w') {
                if (sel_i > 0) { sel_i--; redraw = 1; }
                else if (scroll > 0) { scroll--; redraw = 1; }
            }
            else if (k == '\b' || k == 0x7F) {
                // 返回上级目录
                if (cur_dir->parent) {
                    cur_dir = cur_dir->parent;
                    cursor_hide(); redraw = 1; break;
                }
            }
            else if (k == '\n' || k == '\r') {
                int idx = scroll + sel_i;
                if (idx < n) {
                    fs_node_t* e = entries[idx];
                    for (int i = 0; i < 240; i++) preview[i] = 0;
                    if (e->flags == VFS_DIR) {
                        // 进入目录
                        if (e->parent == cur_dir) {
                            cur_dir = e;
                            cursor_hide(); redraw = 1; break;
                        }
                    } else if (e->flags == VFS_FILE && e->size > 0) {
                        char pb2[32];
                        vfs_read_raw_at(e, 0, pb2, 27);
                        for (int i = 0; i < 27 && i < (int)e->size; i++) {
                            char c2 = pb2[i];
                            preview[i] = (c2 >= ' ' && c2 <= '~') ? c2 : '.';
                        }
                    }
                    redraw = 1;
                }
            }
        }
        if (exit_w) break;
    }
    cursor_hide();
}

// ---------------- About 窗口 ----------------
static void run_about(void) {
    uint32_t W = gfx_width(), H = gfx_height();
    uint32_t ab_w = 600, ab_h = 460;
    uint32_t ab_x = (W - ab_w) / 2, ab_y = (H - ab_h) / 2;
    uint32_t bg = C_WIN, fg = C_WINTXT;
    cursor_hide();
    int redraw = 1;
    while (1) {
        if (redraw) {
            gfx_fill_rect(0, 0, W, H, C_BG);
            gfx_fill_round(ab_x, ab_y, ab_w, ab_h, C_WIN, 12);
            gfx_fill_round(ab_x, ab_y, ab_w, 36, 0xE4E4EE, 12);
            gfx_text_trans(ab_x + 16, ab_y + 8, "About WLH OS", C_WINTXT);
            gfx_text_trans(ab_x + ab_w - 90, ab_y + 8, "Esc: close", 0x8888A0);
            gfx_text_at(ab_x + 28, ab_y + 60, "WinLindroidHammeriOS", fg, bg);
            gfx_text_at(ab_x + 28, ab_y + 84, WLH_VERSION, fg, bg);
            gfx_text_at(ab_x + 28, ab_y + 112, "flat desktop / Linux app compat / 5-level perm", C_DIM, bg);
            // 系统信息
            char line[96];
            uint32_t fb2, lg2, us2;
            heap_stats(&fb2, &lg2, &us2);
            str_cpy(line, "heap used=", sizeof(line));
            char nb[16]; u32_to_str(us2, nb); str_cat(line, nb, sizeof(line));
            str_cat(line, " bytes", sizeof(line));
            gfx_text_at(ab_x + 28, ab_y + 148, line, fg, bg);

            str_cpy(line, "free mem=", sizeof(line));
            u32_to_str(pmm_get_free_memory() / 1024, nb);
            str_cat(line, nb, sizeof(line)); str_cat(line, " MB", sizeof(line));
            gfx_text_at(ab_x + 28, ab_y + 172, line, fg, bg);

            str_cpy(line, "permission: ", sizeof(line));
            str_cat(line, perm_level_name(perm_get_level()), sizeof(line));
            gfx_text_at(ab_x + 28, ab_y + 196, line, fg, bg);

            str_cpy(line, "net: ", sizeof(line));
            if (net_ready()) {
                char ipb[24]; net_ip_str(net_get_ip(), ipb, sizeof(ipb));
                str_cat(line, ipb, sizeof(line));
            } else {
                str_cat(line, "offline", sizeof(line));
            }
            gfx_text_at(ab_x + 28, ab_y + 220, line, fg, bg);

            str_cpy(line, "mouse: ", sizeof(line));
            str_cat(line, mouse_ready() ? "PS/2 ready" : "not present", sizeof(line));
            gfx_text_at(ab_x + 28, ab_y + 244, line, fg, bg);

            uint8_t hh, mm, ss;
            if (rtc_read(&hh, &mm, &ss) == 0) {
                char tb[16];
                two_digits(hh, tb); tb[2] = ':'; two_digits(mm, tb + 3);
                str_cpy(line, "clock: ", sizeof(line)); str_cat(line, tb, sizeof(line));
                gfx_text_at(ab_x + 28, ab_y + 268, line, fg, bg);
            }
            gfx_text_at(ab_x + 28, ab_y + 320, "Arrows/A D: nothing   Esc: close", C_DIM, bg);
            cursor_after_redraw();
            redraw = 0;
        }
        int moved = mouse_take_moved();
        if (moved && mouse_ready()) {
            cursor_hide();
            cursor_show(mouse_x(), mouse_y());
        }
        int rclick = mouse_take_click_right();
        if (rclick) break;
        char k = gui_getkey();
        if (k == 0x1B) break;
    }
    cursor_hide();
}

// ---------------- 主循环 ----------------
void gui_run(void) {
    if (!gfx_ready()) {
        console_puts("gui: framebuffer not available\n");
        return;
    }
    console_set_fb_silent(1);   // v0.6.30：内核日志不上屏（U3）
    running = 1;
    sel = 0;
    hover = -1;
    cursor_hide();
    if (mouse_ready()) mouse_set_bounds((int)gfx_width(), (int)gfx_height());
    draw_desktop();
    while (running) {
        // 鼠标移动：重绘悬停
        int moved = mouse_take_moved();
        if (moved && mouse_ready()) {
            cursor_hide();
            cursor_show(mouse_x(), mouse_y());
            int h = card_at(mouse_x(), mouse_y());
            if (h != hover) { hover = h; draw_desktop(); }
        }
        int click = mouse_take_click_left();
        if (click && mouse_ready()) {
            int c = card_at(mouse_x(), mouse_y());
            if (c >= 0) {
                sel = c; draw_desktop();
                // 单击卡片即打开（桌面图标语义）
                if (sel == APP_FILES) run_files();
                else if (sel == APP_ABOUT) run_about();
                else if (sel == APP_TERMINAL) { running = 0; break; }
                if (running) draw_desktop();
            }
        }
        (void)mouse_take_click_right();   // 桌面右键无动作（窗口内右键=关闭）
        char k = gui_getkey();
        if (k == 0) continue;
        if (k == 0x1B) { running = 0; break; }
        else if (k == 'R' || k == 'D' || k == 'r' || k == 'd') { sel = (sel + 1) % APP_COUNT; hover = -1; draw_desktop(); }
        else if (k == 'L' || k == 'U' || k == 'l' || k == 'u') { sel = (sel + APP_COUNT - 1) % APP_COUNT; hover = -1; draw_desktop(); }
        else if (k == '\n' || k == '\r') {
            if (sel == APP_FILES) run_files();
            else if (sel == APP_ABOUT) run_about();
            else if (sel == APP_TERMINAL) {
                running = 0;
                break;
            }
            if (running) { draw_desktop(); }
        }
    }
    cursor_hide();
    gfx_clear();
    console_set_fb_silent(0);
    console_puts("\n[GUI] exited to shell\n");
}
