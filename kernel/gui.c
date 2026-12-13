#include "gui.h"
#include "gfx.h"
#include "vfs.h"
#include "permission.h"
#include "heap.h"
#include "input.h"
#include "console.h"
#include "version.h"
#include "types.h"

// v0.6.26 图形桌面（现代扁平化设计）。
//
// 设计语言：纯色扁平、无渐变阴影、圆角卡片、高对比留白。
//   背景      #171721（深灰蓝）
//   顶栏      #1F1F2E（32px：左 logo，右权限徽章）
//   卡片      #24243A，选中边框 #4C8DFF（2px）
//   强调      #4C8DFF / #FFB454 / #4CC9A8（图标几何色）
//
// 交互（键盘优先；鼠标驱动后续版本）：
//   ←/→ 或 A/D   切换选中卡片
//   Enter        打开
//   Esc          返回桌面 / 关闭窗口
//   ↑/↓          Files 列表滚动
//
// 应用：Terminal（退出 GUI 回字符 shell）、Files（RAMFS 浏览）、About。

// ---------------- 扁平色板 ----------------
#define C_BG       0x171721u
#define C_BAR      0x1F1F2Eu
#define C_CARD     0x24243Au
#define C_CARD_SEL 0x2B2B45u
#define C_ACCENT   0x4C8DFFu
#define C_ACCENT2  0xFFB454u
#define C_ACCENT3  0x4CC9A8u
#define C_TEXT     0xEAEAF2u
#define C_DIM      0x9A9AB0u
#define C_SELBRD   0x4C8DFFu
#define C_WIN      0xFAFAFCu
#define C_WINTXT   0x1A1A24u

// ---------------- 布局 ----------------
#define BAR_H      32
#define CARD_W     132
#define CARD_H     148
#define CARD_GAP   28
#define CARD_Y     140

typedef enum { APP_TERMINAL = 0, APP_FILES, APP_ABOUT, APP_COUNT } app_id_t;
static const char* app_names[APP_COUNT] = { "Terminal", "Files", "About" };
static const uint32_t app_colors[APP_COUNT] = { C_ACCENT, C_ACCENT2, C_ACCENT3 };

static int sel = 0;          // 选中的卡片
static int running = 0;

// ---------------- 键盘（ESC 序列解析方向键） ----------------
// 返回：'L'/'R'/'U'/'D'（方向键）、'\n'（Enter）、0x1B（Esc）、普通字符
static char gui_getkey(void) {
    char c = input_getchar();
    if (c == 0) return 0;
    if (c != 0x1B) return c;
    // ESC 序列：等待 '[' 与最终字节（非阻塞轮询拼接）
    char c2 = input_getchar();
    if (c2 != '[') return (c2 == 0) ? 0x1B : c2;
    char c3 = input_getchar();
    switch (c3) {
    case 'A': return 'U';
    case 'B': return 'D';
    case 'C': return 'R';
    case 'D': return 'L';
    default:  return c3;
    }
}

// ---------------- 绘制 ----------------
static uint32_t klen_g(const char* s) { uint32_t n = 0; while (s[n]) n++; return n; }

static void draw_icon_terminal(uint32_t x, uint32_t y) {
    // 深色圆角方块 + 白色 ">_"（扁平终端图标）
    gfx_fill_round(x, y, 64, 64, 0x10101C, 10);
    gfx_text_trans(x + 14, y + 24, ">_", 0xEAEAF2);
}
static void draw_icon_folder(uint32_t x, uint32_t y) {
    // 扁平文件夹：黄背板 + 深色标签舌
    gfx_fill_round(x, y + 8, 64, 48, C_ACCENT2, 8);
    gfx_fill_round(x, y, 28, 16, C_ACCENT2, 6);
    gfx_fill_round(x + 6, y + 24, 52, 26, 0xFFD28A, 4);
}
static void draw_icon_about(uint32_t x, uint32_t y) {
    // 扁平圆 + 白色 "i"
    gfx_fill_round(x, y, 64, 64, C_ACCENT3, 32);
    gfx_text_trans(x + 27, y + 22, "i", 0x10301F);
}

static void draw_card(uint32_t idx, uint32_t x) {
    uint32_t sel_now = ((uint32_t)sel == idx);
    gfx_fill_round(x, CARD_Y, CARD_W, CARD_H, sel_now ? C_CARD_SEL : C_CARD, 12);
    if (sel_now) {
        // 2px 选中边框（外描 1px 内填）
        for (uint32_t i = 0; i < 2; i++) {
            // 上/下/左/右 边线（简化圆角：直边框）
            gfx_fill_rect(x - 2, CARD_Y - 2 + i, CARD_W + 4, 1, C_SELBRD);
            gfx_fill_rect(x - 2, CARD_Y + CARD_H + 1 + i, CARD_W + 4, 1, C_SELBRD);
            gfx_fill_rect(x - 2 + i, CARD_Y - 2, 1, CARD_H + 4, C_SELBRD);
            gfx_fill_rect(x + CARD_W + 1 - i, CARD_Y - 2, 1, CARD_H + 4, C_SELBRD);
        }
    }
    uint32_t ix = x + (CARD_W - 64) / 2;
    if (idx == APP_TERMINAL) draw_icon_terminal(ix, CARD_Y + 18);
    else if (idx == APP_FILES) draw_icon_folder(ix, CARD_Y + 18);
    else draw_icon_about(ix, CARD_Y + 18);
    // 标题居中
    uint32_t tw = 8 * klen_g(app_names[idx]);
    gfx_text_trans(x + (CARD_W - tw) / 2, CARD_Y + CARD_H - 30, app_names[idx],
                   sel_now ? 0xFFFFFFu : C_DIM);
}

static void draw_desktop(void) {
    gfx_fill_rect(0, 0, 1024, 768, C_BG);
    // 顶栏
    gfx_fill_rect(0, 0, 1024, BAR_H, C_BAR);
    gfx_text_trans(12, 8, "WLH OS", 0xFFFFFFu);
    gfx_text_trans(90, 8, "flat desktop", C_DIM);
    // 右侧权限徽章（彩色圆点 + 等级名）
    const char* lvl = perm_level_name(perm_get_level());
    uint32_t dot = (perm_get_level() >= PERM_ROOT) ? 0xFF6B6Bu :
                   (perm_get_level() == PERM_ADMIN) ? C_ACCENT2 : C_ACCENT3;
    uint32_t lw = 8 * klen_g(lvl);
    gfx_fill_round(1024 - lw - 40, 8, 14, 14, dot, 7);
    gfx_text_trans(1024 - lw - 18, 8, lvl, C_TEXT);
    // 卡片行
    uint32_t total = APP_COUNT * CARD_W + (APP_COUNT - 1) * CARD_GAP;
    uint32_t x0 = (1024 - total) / 2;
    for (uint32_t i = 0; i < APP_COUNT; i++) draw_card(i, x0 + i * (CARD_W + CARD_GAP));
    // 底部提示
    gfx_text_trans(12, 768 - 24, "arrows/A D: select   Enter: open   Esc: exit to shell", C_DIM);
}

// ---------------- Files 窗口 ----------------
#define FILES_MAX 14
static void run_files(void) {
    fs_node_t* cwd = vfs_get_cwd();
    int sel_i = 0;
    int scroll = 0;
    int redraw = 1;
    int exit_w = 0;
    fs_node_t* entries[FILES_MAX + 1];
    int n = 0;
    // 快照目录条目（单线程：遍历一次缓存）
    for (fs_node_t* ch = cwd->first_child; ch && n < FILES_MAX + 1; ch = ch->next_sibling)
        entries[n++] = ch;
    // 内核消息行（选中文件预览）
    char preview[240]; preview[0] = 0;
    while (!exit_w) {
        if (redraw) {
            gfx_fill_rect(0, 0, 1024, 768, C_BG);
            // 窗口
            gfx_fill_round(112, 60, 800, 560, C_WIN, 10);
            gfx_fill_round(112, 60, 800, 36, 0xE4E4EE, 10);
            gfx_text_trans(128, 68, "Files - ", C_WINTXT);
            char pb[128];
            vfs_get_cwd_path(pb, sizeof(pb));
            gfx_text_trans(128 + 64, 68, pb, C_WINTXT);
            // Esc 提示
            gfx_text_trans(840, 68, "Esc back", 0x8888A0);
            // 列表
            for (int i = 0; i < FILES_MAX; i++) {
                int idx = scroll + i;
                if (idx >= n) break;
                fs_node_t* e = entries[idx];
                uint32_t y = 112 + i * 28;
                if (idx == sel_i) gfx_fill_rect(128, y - 4, 752, 26, 0xDCE8FF);
                if (e->flags == VFS_DIR) {
                    gfx_fill_round(132, y, 18, 14, C_ACCENT2, 3);
                    gfx_text_at(160, y, e->name, C_WINTXT, C_WIN);
                    gfx_text_at(640, y, "<dir>", 0x8888A0, C_WIN);
                } else {
                    gfx_text_at(160, y, e->name, C_WINTXT, C_WIN);
                    // 大小右对齐
                    gfx_text_at(620, y, "bytes:", 0x8888A0, C_WIN);
                    // 数字转文本（简单位）
                    char nb[12]; int bi = 0;
                    uint32_t v = e->size;
                    if (!v) nb[bi++] = '0';
                    while (v) { nb[bi++] = (char)('0' + v % 10); v /= 10; }
                    nb[bi] = 0;
                    char rev[12]; int ri = 0;
                    while (bi) rev[ri++] = nb[--bi];
                    rev[ri] = 0;
                    gfx_text_at(700, y, rev, C_WINTXT, C_WIN);
                }
            }
            if (n == 0) gfx_text_at(160, 120, "(empty)", 0x8888A0, C_WIN);
            // 预览区（选中文件前 27 字符 x 2 行）
            gfx_fill_rect(128, 520, 752, 84, 0xEFEFF6);
            gfx_text_at(140, 528, "preview:", 0x8888A0, 0xEFEFF6);
            gfx_text_at(140, 550, preview, C_WINTXT, 0xEFEFF6);
            gfx_text_at(140, 572, "Enter: preview/open   Up/Down: move", 0x8888A0, 0xEFEFF6);
            redraw = 0;
        }
        char k = gui_getkey();
        if (k == 0x1B) exit_w = 1;
        else if (k == 'D' || k == 'B') { if (sel_i < n - 1 && sel_i < FILES_MAX - 1) { sel_i++; redraw = 1; }
                                         else if (scroll + sel_i < n - 1) { scroll++; redraw = 1; } }
        else if (k == 'U' || k == 'A') { if (sel_i > 0) { sel_i--; redraw = 1; }
                                         else if (scroll > 0) { scroll--; redraw = 1; } }
        else if (k == '\n' || k == '\r') {
            int idx = scroll + sel_i;
            if (idx < n) {
                fs_node_t* e = entries[idx];
                // 预览前 27 字节（文本可打印化）
                for (int i = 0; i < 27; i++) preview[i] = 0;
                if (e->flags == VFS_FILE && e->size > 0) {
                    char pb2[32];
                    vfs_read_at(e, 0, pb2, 27);
                    for (int i = 0; i < 27; i++) {
                        char c = pb2[i];
                        preview[i] = (c >= ' ' && c <= '~') ? c : '.';
                    }
                } else if (e->flags == VFS_DIR) {
                    for (int i = 0; i < 10; i++) preview[i] = "<dir>    "[i];
                }
                redraw = 1;
            }
        }
    }
}

// ---------------- About 窗口 ----------------
static void run_about(void) {
    gfx_fill_rect(0, 0, 1024, 768, C_BG);
    gfx_fill_round(212, 100, 600, 400, C_WIN, 12);
    gfx_fill_round(212, 100, 600, 36, 0xE4E4EE, 12);
    gfx_text_trans(228, 108, "About WLH OS", C_WINTXT);
    gfx_text_trans(820 - 90, 108, "Esc back", 0x8888A0);
    gfx_text_trans(240, 170, "WinLindroidHammeriOS " WLH_VERSION, C_WINTXT);
    gfx_text_trans(240, 200, "flat desktop / Linux app compat / 5-level perm", C_DIM);
    char memline[96];
    uint32_t fb2, lg2, us2;
    heap_stats(&fb2, &lg2, &us2);
    // 简单拼接（避免 snprintf）
    const char* p1 = "heap used=";
    int q = 0;
    for (int i = 0; p1[i]; i++) memline[q++] = p1[i];
    char nb[12]; int bi = 0; uint32_t v = us2;
    if (!v) nb[bi++] = '0';
    while (v) { nb[bi++] = (char)('0' + v % 10); v /= 10; }
    while (bi) memline[q++] = nb[--bi];
    const char* p2 = " bytes";
    for (int i = 0; p2[i]; i++) memline[q++] = p2[i];
    memline[q] = 0;
    gfx_text_at(240, 240, memline, C_WINTXT, C_WIN);
    const char* lvl = perm_level_name(perm_get_level());
    gfx_text_at(240, 280, "permission: ", C_WINTXT, C_WIN);
    gfx_text_at(336, 280, lvl, C_WINTXT, C_WIN);
    gfx_text_at(240, 330, "arrows/A D: nothing   Esc: close", C_DIM, C_WIN);
    while (1) {
        char k = gui_getkey();
        if (k == 0x1B) break;
    }
}

// ---------------- 主循环 ----------------
void gui_run(void) {
    if (!gfx_ready()) {
        console_puts("gui: framebuffer not available\n");
        return;
    }
    running = 1;
    sel = 0;
    draw_desktop();
    while (running) {
        char k = gui_getkey();
        if (k == 0) continue;
        if (k == 0x1B) { running = 0; break; }
        else if (k == 'R' || k == 'D') { sel = (sel + 1) % APP_COUNT; draw_desktop(); }
        else if (k == 'L' || k == 'U') { sel = (sel + APP_COUNT - 1) % APP_COUNT; draw_desktop(); }
        else if (k == '\n' || k == '\r') {
            if (sel == APP_FILES) run_files();
            else if (sel == APP_ABOUT) run_about();
            else if (sel == APP_TERMINAL) {
                // Terminal = 回字符 shell（GUI 退出）
                running = 0;
                console_puts("\n[GUI] terminal mode: back to character shell\n");
                break;
            }
            if (running) draw_desktop();   // 子窗口关闭后重绘
        }
    }
    // 退出：恢复字符控制台
    console_puts("\n[GUI] exited to shell\n");
}
