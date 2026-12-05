#include "gfx.h"
#include "multiboot2.h"
#include "vmm.h"
#include "pmm.h"
#include "console.h"
#include "font8x16.h"

// 图形控制台（VBE framebuffer + 8x16 字体）。
// framebuffer 通常位于 0xFD000000（qemu std VGA），超出静态 1:1 映射区，
// 因此把它逐页映射到固定虚拟窗口 GFX_VFB_VIRT（动态页表）。
// 字符渲染：每字符 8x16 像素格，滚动为整块 memmove 上移一行。

#define GFX_VFB_VIRT 0xC0000000u          // framebuffer 映射窗口起点
#define GFX_MAX_FB_BYTES (8u * 1024 * 1024) // 最多映射 8MB（2048x1536x4 也够）

static uint8_t*  fb = 0;      // 虚拟地址
static uint32_t  fb_pitch = 0;
static uint32_t  fb_w = 0, fb_h = 0;
static uint32_t  bpp = 0;
static uint32_t  cols = 0, rows = 0;
static uint32_t  cx = 0, cy = 0;      // 字符光标
static uint32_t  fg_color = 0xC8C8C8; // 浅灰白
static uint32_t  bg_color = 0x101018; // 深蓝黑
static int       active = 0;

static void k_memset32(uint32_t* d, uint32_t v, uint32_t n) {
    while (n--) *d++ = v;
}

// 画一个 8x16 字符格
static void draw_char(uint32_t col, uint32_t row, char ch) {
    uint32_t base_x = col * 8;
    uint32_t base_y = row * 16;
    const unsigned char* g = font8x16[((unsigned char)ch < FONT8X16_FIRST + FONT8X16_COUNT)
        ? (unsigned char)ch - FONT8X16_FIRST : 0];
    for (uint32_t y = 0; y < 16; y++) {
        uint32_t* line = (uint32_t*)(fb + (base_y + y) * fb_pitch);
        unsigned char bits = g[y];
        for (uint32_t x = 0; x < 8; x++) {
            line[base_x + x] = (bits & (0x80u >> x)) ? fg_color : bg_color;
        }
    }
}

// 屏幕上移一行，清最后一行
static void scroll_up(void) {
    uint32_t line_bytes = fb_pitch * 16;
    uint8_t* dst = fb;
    uint8_t* src = fb + line_bytes;
    uint32_t n = line_bytes * (rows - 1);
    for (uint32_t i = 0; i < n; i++) dst[i] = src[i]; // fb 是映射内存，逐字节搬
    // 清最后一行
    for (uint32_t y = (rows - 1) * 16; y < rows * 16; y++) {
        uint32_t* line = (uint32_t*)(fb + y * fb_pitch);
        k_memset32(line, bg_color, fb_w);
    }
}

void gfx_putc(char c) {
    if (!active) return;
    if (c == '\n') { cx = 0; cy++; }
    else if (c == '\r') { cx = 0; }
    else if (c == '\b') { if (cx > 0) { cx--; draw_char(cx, cy, ' '); } }
    else if (c >= ' ' && c <= '~') {
        draw_char(cx, cy, c);
        cx++;
        if (cx >= cols) { cx = 0; cy++; }
    } else {
        draw_char(cx, cy, '.'); // 不可见字符用占位点（诚实显示）
        cx++;
        if (cx >= cols) { cx = 0; cy++; }
    }
    if (cy >= rows) { scroll_up(); cy = rows - 1; }
}

void gfx_clear(void) {
    if (!active) return;
    for (uint32_t y = 0; y < fb_h; y++) {
        uint32_t* line = (uint32_t*)(fb + y * fb_pitch);
        k_memset32(line, bg_color, fb_w);
    }
    cx = 0; cy = 0;
}

void gfx_set_color(uint32_t fg, uint32_t bg) {
    if (fg != 0xFFFFFFFFu) fg_color = fg & 0x00FFFFFF;
    if (bg != 0xFFFFFFFFu) bg_color = bg & 0x00FFFFFF;
}

int gfx_ready(void) { return active; }
uint32_t gfx_width(void) { return fb_w; }
uint32_t gfx_height(void) { return fb_h; }

int gfx_init(uint32_t mbi_addr) {
    active = 0;
    // 在 multiboot 信息里找 framebuffer tag
    uint8_t* mbi = (uint8_t*)mbi_addr;
    struct multiboot_tag_framebuffer* tfb = 0;
    struct multiboot_tag* tag = (struct multiboot_tag*)(mbi + 8);
    while (tag->type != MULTIBOOT_TAG_TYPE_END) {
        if (tag->type == MULTIBOOT_TAG_TYPE_FRAMEBUFFER) {
            tfb = (struct multiboot_tag_framebuffer*)tag;
            break;
        }
        tag = (struct multiboot_tag*)((uint8_t*)tag + ((tag->size + 7) & ~7));
    }
    if (!tfb) {
        console_puts("[GFX] No framebuffer tag from bootloader, serial-only mode.\n");
        return -1;
    }
    if (tfb->framebuffer_type != 1 || tfb->framebuffer_bpp != 32) {
        console_puts("[GFX] Framebuffer not 32bpp RGB, serial-only mode.\n");
        return -1;
    }

    uint64_t phys = tfb->framebuffer_addr;
    fb_pitch = tfb->framebuffer_pitch;
    fb_w = tfb->framebuffer_width;
    fb_h = tfb->framebuffer_height;
    bpp = tfb->framebuffer_bpp;
    uint32_t fb_bytes = fb_pitch * fb_h;
    if (!phys || !fb_pitch || !fb_w || !fb_h || fb_bytes > GFX_MAX_FB_BYTES) {
        console_puts("[GFX] Framebuffer info invalid, serial-only mode.\n");
        return -1;
    }

    // 逐页映射 framebuffer 到虚拟窗口（动态页表；PDE 建立时已重载 CR3）
    for (uint32_t off = 0; off < fb_bytes; off += PAGE_SIZE) {
        if (vmm_map_page(GFX_VFB_VIRT + off, (uint32_t)(phys + off)) != 0) {
            console_puts("[GFX] Failed to map framebuffer, serial-only mode.\n");
            return -1;
        }
    }

    fb = (uint8_t*)GFX_VFB_VIRT;
    cols = fb_w / 8;
    rows = fb_h / 16;
    cx = 0; cy = 0;
    active = 1;

    // 深蓝背景整屏铺底，打印激活信息（走双输出路径上屏）
    gfx_clear();
    return 0;
}
