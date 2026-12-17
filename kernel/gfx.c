#include "gfx.h"
#include "multiboot2.h"
#include "vmm.h"
#include "pmm.h"
#include "console.h"
#include "font8x16.h"

// 图形控制台（VBE framebuffer + 8x16 字体）。
// 两条取屏路径：
//   1) bootloader 交接：Multiboot2 framebuffer tag（GRUB 预设模式）
//   2) 内核直设：Bochs/QEMU std VGA 的 DISPI 寄存器（0x1CE/0x1CF）
//      + PCI 枚举 1234:1111 拿 BAR0——不依赖 BIOS/GRUB 能否设模式
// framebuffer 物理地址（通常 0xFD000000）超出静态 1:1 映射，
// 逐页映射到虚拟窗口 GFX_VFB_VIRT（v0.6.15 起在静态 1:1 区，见上方定义处说明）。
// 绘制全部按 tag/直设返回的实际 width/height/pitch/bpp，不假设分辨率。

// framebuffer 映射窗口：v0.6.15 从动态区(0xE0000000)移进静态 1:1 区(8MB 处)。
// 动态页表路径存在 TLB/内存不一致的顽固问题(fb 读 #PF@0xE0010000, PTE
// 内存完好, gdb 实锤, clobber 修复后仍偶发)——静态区走 page_tables[]
// 直写 + invlpg, 32 张表覆盖 128MB, 8MB 处 5MB 窗口与用户 4MB 区无冲突
#define GFX_VFB_VIRT 0x00800000u
#define GFX_MAX_FB_BYTES (16u * 1024 * 1024) // 最多映射 16MB
// 清屏高度裕量：GRUB 可能按 EDID 协商到比 tag height 更高的分辨率
// （实测 1024x768 请求 → 真实 1280x800），tag 的高度没有 pitch 那样的
// 自洽修正线索。映射与清屏多盖 32 行（512px），吃掉 768→800/1024/1200
// 的典型偏差；写入均在 fb BAR（≥8MB）内安全。BAR 不足时裕量自动收缩。
#define GFX_CLEAR_EXTRA_ROWS 32

static uint8_t*  fb = 0;      // 虚拟地址
static uint32_t  fb_pitch = 0;
static uint32_t  fb_w = 0, fb_h = 0;
static uint32_t  bpp = 0;
static uint32_t  cols = 0, rows = 0;
static uint32_t  clear_rows = 0;      // 清屏覆盖的像素行数（≥ fb_h，含协商裕量）
static uint32_t  cx = 0, cy = 0;      // 字符光标
static uint32_t  fg_color = 0xC8C8C8; // 逻辑色（0x00RRGGBB，绘制时转换到 fb 布局）
static uint32_t  bg_color = 0x101018;
static uint8_t   rp = 16, gp = 8, bp = 0;   // R/G/B 在 fb 像素中的位偏移（真机 EDID 常见 BGR）
static uint8_t   rs = 8, gs = 8, bs = 8;    // R/G/B 位宽
static uint32_t  fg_p = 0, bg_p = 0;         // 预计算的前景/背景像素值（避免每字符 128 次移位）
static int       active = 0;

// 逻辑色 0x00RRGGBB → fb 像素布局（按 tag color_info 的 position/size）
static inline uint32_t pixel_from_rgb(uint32_t rgb) {
    uint32_t r = (rgb >> 16) & 0xFF;
    uint32_t g = (rgb >> 8) & 0xFF;
    uint32_t b = rgb & 0xFF;
    if (rs && rs != 8) r = r >> (8 - rs);
    if (gs && gs != 8) g = g >> (8 - gs);
    if (bs && bs != 8) b = b >> (8 - bs);
    return (rs ? ((uint32_t)r << rp) : 0)
         | (gs ? ((uint32_t)g << gp) : 0)
         | (bs ? ((uint32_t)b << bp) : 0);
}
static inline uint32_t fg_pixel(void) { return pixel_from_rgb(fg_color); }
static inline uint32_t bg_pixel(void) { return pixel_from_rgb(bg_color); }

static void k_memset32(uint32_t* d, uint32_t v, uint32_t n) {
    while (n--) *d++ = v;
}

// ---------- 端口工具 ----------
static inline void outw_port(uint16_t port, uint16_t v) {
    __asm__ volatile("outw %0, %1" :: "a"(v), "Nd"(port));
}
static inline uint16_t inw_port(uint16_t port) {
    uint16_t r;
    __asm__ volatile("inw %1, %0" : "=a"(r) : "Nd"(port));
    return r;
}
static inline void outl_port(uint16_t port, uint32_t v) {
    __asm__ volatile("outl %0, %1" :: "a"(v), "Nd"(port));
}
static inline uint32_t inl_port(uint16_t port) {
    uint32_t r;
    __asm__ volatile("inl %1, %0" : "=a"(r) : "Nd"(port));
    return r;
}

// ---------- 路径 2：内核直设 Bochs DISPI ----------
// PCI 配置空间读 32 位
static uint32_t pci_read32(uint8_t bus, uint8_t dev, uint8_t fn, uint8_t reg) {
    uint32_t addr = 0x80000000u
        | ((uint32_t)bus << 16) | ((uint32_t)dev << 11)
        | ((uint32_t)fn << 8) | (reg & 0xFC);
    outl_port(0xCF8, addr);
    return inl_port(0xCFC);
}

// 枚举 PCI 找 QEMU VGA（1234:1111），返回 BAR0（LFB 物理地址）；找不到返回 0
static uint32_t pci_find_vga_bar0(void) {
    for (uint32_t bus = 0; bus < 256; bus++) {
        for (uint8_t dev = 0; dev < 32; dev++) {
            for (uint8_t fn = 0; fn < 8; fn++) {
                uint32_t v = pci_read32(bus, dev, fn, 0x00);
                if ((v & 0xFFFF) == 0xFFFF) { if (fn == 0) break; else continue; }
                uint32_t dev_id = v >> 16;
                if (v == 0x11111234u) { // vendor 1234, device 1111
                    uint32_t bar0 = pci_read32(bus, dev, fn, 0x10);
                    return bar0 & 0xFFFFFFF0u;
                }
                (void)dev_id;
            }
        }
    }
    return 0;
}

// Bochs DISPI 直设 1024x768x32；成功返回 0
static int bochs_dispi_setup(uint32_t* out_fb, uint32_t* out_pitch) {
    // 校验 DISPI 接口存在（VBE_DISPI_ID 应为 0xB0C5）
    outw_port(0x1CE, 0x00);
    if (inw_port(0x1CF) != 0xB0C5) return -1;

    uint32_t bar0 = pci_find_vga_bar0();
    if (!bar0) bar0 = 0xFD000000u; // qemu std VGA 默认 LFB（兜底）

    const uint32_t W = 1024, H = 768, BPP = 32;
    outw_port(0x1CE, 0x04); outw_port(0x1CF, 0x00);        // disable
    outw_port(0x1CE, 0x01); outw_port(0x1CF, (uint16_t)W); // XRES
    outw_port(0x1CE, 0x02); outw_port(0x1CF, (uint16_t)H); // YRES
    outw_port(0x1CE, 0x03); outw_port(0x1CF, (uint16_t)BPP); // BPP
    outw_port(0x1CE, 0x07); outw_port(0x1CF, (uint16_t)W); // VIRTUAL WIDTH
    outw_port(0x1CE, 0x09); outw_port(0x1CF, 0x0000);      // X OFFSET
    outw_port(0x1CE, 0x0A); outw_port(0x1CF, 0x0000);      // Y OFFSET
    // enable：bit0 enable | bit6 LFB | bit7 no-clear
    outw_port(0x1CE, 0x04); outw_port(0x1CF, 0x00C1);

    *out_fb = bar0;
    *out_pitch = W * 4;
    return 0;
}

// ---------- 渲染 ----------
static void draw_char(uint32_t col, uint32_t row, char ch) {
    uint32_t base_x = col * 8;
    uint32_t base_y = row * 16;
    const unsigned char* g = font8x16[((unsigned char)ch < FONT8X16_FIRST + FONT8X16_COUNT)
        ? (unsigned char)ch - FONT8X16_FIRST : 0];
    for (uint32_t y = 0; y < 16; y++) {
        uint32_t* line = (uint32_t*)(fb + (base_y + y) * fb_pitch);
        unsigned char bits = g[y];
        for (uint32_t x = 0; x < 8; x++) {
            line[base_x + x] = (bits & (0x80u >> x)) ? fg_p : bg_p;
        }
    }
}

static void scroll_up(void) {
    // 32 位字拷贝：pitch 与 fb 基址均 4 对齐（32bpp），line_bytes 亦 4 整除。
    // 逐字节循环在 TCG 下是滚动卡顿主因，字拷贝快约 4 倍。
    uint32_t line_bytes = fb_pitch * 16;
    uint32_t* dst = (uint32_t*)fb;
    const uint32_t* src = (const uint32_t*)(fb + line_bytes);
    uint32_t n = line_bytes * (rows - 1) / 4;
    for (uint32_t i = 0; i < n; i++) dst[i] = src[i];
    uint32_t bgp = bg_p;
    for (uint32_t y = (rows - 1) * 16; y < rows * 16; y++) {
        uint32_t* line = (uint32_t*)(fb + y * fb_pitch);
        k_memset32(line, bgp, fb_w);
    }
}

void gfx_putc(char c) {
    if (!active) return;
    if (c == '\n') { cx = 0; cy++; }
    else if (c == '\r') { cx = 0; }
    else if (c == '\b') { if (cx > 0) { cx--; draw_char(cx, cy, ' '); } }
    else if (c == '\t') {
        // 制表符：推进到下一个 8 列对齐位置
        cx = (cx + 8u) & ~7u;
        if (cx >= cols) { cx = 0; cy++; }
    }
    else if (c >= ' ' && c <= '~') {
        draw_char(cx, cy, c);
        cx++;
        if (cx >= cols) { cx = 0; cy++; }
    } else if (c == '\a') {
        // 响铃不可见，不画点
    } else {
        draw_char(cx, cy, '.');
        cx++;
        if (cx >= cols) { cx = 0; cy++; }
    }
    if (cy >= rows) { scroll_up(); cy = rows - 1; }
}

void gfx_clear(void) {
    if (!active) return;
    uint32_t bgp = bg_p;
    // 清到协商裕量行：真实分辨率高于 tag height 时（如 800 vs 768），
    // 底部残留带也能真正清掉
    for (uint32_t y = 0; y < clear_rows; y++) {
        uint32_t* line = (uint32_t*)(fb + y * fb_pitch);
        k_memset32(line, bgp, fb_w);
    }
    cx = 0; cy = 0;
}

void gfx_set_color(uint32_t fg, uint32_t bg) {
    if (fg != 0xFFFFFFFFu) fg_color = fg & 0x00FFFFFF;
    if (bg != 0xFFFFFFFFu) bg_color = bg & 0x00FFFFFF;
    fg_p = fg_pixel(); // 重新预计算
    bg_p = bg_pixel();
}

int gfx_ready(void) { return active; }
uint32_t gfx_width(void) { return fb_w; }
uint32_t gfx_height(void) { return fb_h; }

// 映射并激活；addr 为 64 位，高 32 位非零时 32 位内核直接拒绝（诚实回落）
static int gfx_activate(uint64_t phys64, uint32_t w, uint32_t h, uint32_t pitch,
                        uint32_t bits, uint8_t ftype,
                        const uint8_t* color_info) {
    if (phys64 > 0xFFFFFFFFull || (phys64 + (uint64_t)pitch * h) > 0x100000000ull) {
        console_puts("[GFX] framebuffer above 4GB, 32-bit kernel cannot use it, serial-only.\n");
        return -1;
    }
    uint32_t phys = (uint32_t)phys64;
    fb_pitch = pitch;
    fb_w = w;
    fb_h = h;
    bpp = bits;

    // 像素布局：接受 direct RGB(1)/BGR(2)，从 color_info 读实际 position/size。
    // color_info = red_pos, red_size, green_pos, green_size, blue_pos, blue_size
    if (ftype != 1 && ftype != 2) {
        console_puts("[GFX] unsupported framebuffer type, serial-only.\n");
        return -1;
    }
    if (bpp != 32) {
        console_puts("[GFX] only 32bpp supported, serial-only.\n");
        return -1;
    }
    rp = color_info[0]; rs = color_info[1];
    gp = color_info[2]; gs = color_info[3];
    bp = color_info[4]; bs = color_info[5];
    if (!rs || !gs || !bs) {
        // GRUB BIOS/VBE 路径的已知怪癖：color_info 错位填充（red 槽里是
        // RsvdMaskSize=0）。32bpp 下 x86 VBE 唯一现实布局是 B@0/G@8/R@16，
        // 固定假设之（真机 BIOS 同修；UEFI GOP 数据正确走上面正常分支）。
        console_puts("[GFX] color_info misfilled (GRUB VBE quirk), assuming B@0/G@8/R@16\n");
        rp = 16; rs = 8;
        gp = 8;  gs = 8;
        bp = 0;  bs = 8;
    }

    uint32_t fb_bytes = fb_pitch * fb_h;
    if (!phys || !fb_pitch || !fb_w || !fb_h || fb_bytes > GFX_MAX_FB_BYTES) {
        console_puts("[GFX] framebuffer info invalid, serial-only mode.\n");
        return -1;
    }

    // 分辨率自洽检测：GRUB 协商可能切换 EDID preferred 分辨率
    // （如请求 1024x768 实得 1280x800）而 tag 的 width/height 未同步，
    // 但 pitch 永远是硬件行宽真相。pitch/4 > width 时以 pitch 为准，
    // 否则文字只占屏幕左上一块（实测观察）。
    if (fb_pitch / 4 > fb_w) {
        console_puts("[GFX] tag width disagrees with pitch (GRUB EDID negotiation), using pitch width ");
        console_put_dec(fb_pitch / 4);
        console_puts("\n");
        fb_w = fb_pitch / 4;
    }

    // v0.6.32 修复 U1/U2：GRUB tag 的 height 可能与真实屏不符（实测
    // 请求 1024x768 实得 1280x800 / 1920x1080，tag 未同步；pitch 有自洽
    // 修正线索，height 没有）。两条 VBE 通道都试：
    //   a) std VGA：IO 端口 0x1CE/0x1CF（legacy VBE DISPI）
    //   b) bochs-display：PCI BAR2 + 0x500 的 MMIO（QEMU 独立设备，
    //      不响应 0x1CE 端口——v0.6.31 只读端口所以读不到真实高度）
    // 读到后只增不减地校正 fb_w/fb_h 到硬件真值 → gui 的 gfx_height()
    // 才能拿到真高度，消除 U1/U2 的黑边。
    {
        uint32_t dx = 0, dy = 0;
        outw_port(0x1CE, 0x00);
        if (inw_port(0x1CF) == 0xB0C5) {
            outw_port(0x1CE, 0x01); dx = inw_port(0x1CF);
            outw_port(0x1CE, 0x02); dy = inw_port(0x1CF);
        }
        if (dx < 640 || dy < 480) {
            for (uint32_t bus = 0; bus < 256 && (dx < 640 || dy < 480); bus++) {
                for (uint8_t dv = 0; dv < 32; dv++) {
                    for (uint8_t fn = 0; fn < 8; fn++) {
                        uint32_t idv = pci_read32((uint8_t)bus, dv, fn, 0x00);
                        if ((idv & 0xFFFF) == 0xFFFF) { if (fn == 0) break; else continue; }
                        if (idv != 0x11111234u) continue;
                        uint32_t bar2 = pci_read32((uint8_t)bus, dv, fn, 0x18) & 0xFFFFFFF0u;
                        if (!bar2) continue;
                        if (vmm_map_page(0x3E000000u, bar2, 0) != 0) continue;
                        volatile uint16_t* vbe = (volatile uint16_t*)(0x3E000000u + 0x500);
                        if (vbe[0] == 0xB0C5) {
                            uint16_t x = vbe[1], y = vbe[2];
                            if (x >= 640 && y >= 480 && x < 4096 && y < 4096) { dx = x; dy = y; }
                        }
                    }
                    if (dx >= 640 && dy >= 480) break;
                }
            }
        }
        if (dx >= 640 && dy >= 480) {
            if ((uint32_t)dx > fb_w) fb_w = dx;
            if ((uint32_t)dy > fb_h) fb_h = dy;
            fb_bytes = fb_pitch * fb_h;
            console_puts("[GFX] VBE real resolution ");
            console_put_dec(fb_w);
            console_puts("x");
            console_put_dec(fb_h);
            console_puts("\n");
        }
    }

    // 高度协商裕量：真实屏可能高于 tag height（768→800 等），
    // 映射与清屏多盖 GFX_CLEAR_EXTRA_ROWS 行；BAR 空间不足则自动收缩
    uint32_t extra = GFX_CLEAR_EXTRA_ROWS;
    if (fb_pitch * (fb_h + extra * 16) > GFX_MAX_FB_BYTES) {
        uint32_t avail = (GFX_MAX_FB_BYTES - fb_bytes) / fb_pitch;
        extra = avail / 16;
    }
    clear_rows = fb_h + extra * 16;
    uint32_t map_bytes = fb_pitch * clear_rows;

    // 逐页映射到虚拟窗口（动态页表；新 PDE 建立时已重载 CR3）
    for (uint32_t off = 0; off < map_bytes; off += PAGE_SIZE) {
        if (vmm_map_page(GFX_VFB_VIRT + off, (uint32_t)(phys + off), 0) != 0) {
            console_puts("[GFX] map failed, serial-only mode.\n");
            return -1;
        }
    }
    console_puts("[GFX] framebuffer mapped at 0xC0000000, clearing screen...\n");

    fb = (uint8_t*)GFX_VFB_VIRT;
    cols = fb_w / 8;
    rows = fb_h / 16;
    cx = 0; cy = 0;
    fg_p = fg_pixel(); // 布局确定后预计算像素
    bg_p = bg_pixel();
    active = 1;
    gfx_clear();
    return 0;
}

int gfx_init(uint32_t mbi_addr) {
    active = 0;

    // 路径 1：bootloader 交接（Multiboot2 framebuffer tag）。
    // mbi_addr=0 表示无 multiboot 信息（fallback/PVH/MB1 路径），
    // 跳过 tag 扫描直接走路径 2 DISPI 直设（v0.6.10 N5 修复）
    uint8_t* mbi = (uint8_t*)mbi_addr;
    struct multiboot_tag_framebuffer* tfb = 0;
    if (mbi_addr) {
    struct multiboot_tag* tag = (struct multiboot_tag*)(mbi + 8);
    while (tag->type != MULTIBOOT_TAG_TYPE_END) {
        if (tag->type == MULTIBOOT_TAG_TYPE_FRAMEBUFFER) {
            tfb = (struct multiboot_tag_framebuffer*)tag;
            break;
        }
        tag = (struct multiboot_tag*)((uint8_t*)tag + ((tag->size + 7) & ~7)); // 按 size 跳（8 对齐）
    }
    } // if (mbi_addr)

    if (tfb && tfb->framebuffer_addr) {
        console_puts("[GFX] bootloader fb tag: addr=");
        console_puthex32((uint32_t)tfb->framebuffer_addr);
        console_puts(" ");
        console_put_dec(tfb->framebuffer_width);
        console_puts("x");
        console_put_dec(tfb->framebuffer_height);
        console_puts("x");
        console_put_dec(tfb->framebuffer_bpp);
        console_puts(" pitch=");
        console_put_dec(tfb->framebuffer_pitch);
        console_puts("\n");
        if (gfx_activate(tfb->framebuffer_addr, tfb->framebuffer_width,
                         tfb->framebuffer_height, tfb->framebuffer_pitch,
                         tfb->framebuffer_bpp, tfb->framebuffer_type,
                         tfb->color_info) == 0) return 0;
    } else {
        console_puts("[GFX] no usable framebuffer tag from bootloader.\n");
    }

    // 路径 2：内核直设 Bochs DISPI（不依赖 BIOS/GRUB 的模式设置能力；
    // 仅存在于 Bochs/QEMU 虚拟显卡，真机显卡无此接口，真机走路径 1）
    console_puts("[GFX] trying direct Bochs DISPI setup...\n");
    uint32_t bfb = 0, bpitch = 0;
    if (bochs_dispi_setup(&bfb, &bpitch) == 0) {
        console_puts("[GFX] DISPI ok, LFB=0x");
        console_puthex32(bfb);
        console_puts("\n");
        // qemu std VGA DISPI 像素布局 = 标准 BGRA（B 在低位字节）
        uint8_t ci[6] = { 16, 8, 8, 8, 0, 8 }; // R@16 G@8 B@0
        if (gfx_activate(bfb, 1024, 768, bpitch, 32, 1, ci) == 0) return 0;
    } else {
        console_puts("[GFX] no Bochs DISPI interface, serial-only mode.\n");
    }
    return -1;
}


// ============ v0.6.26 图形桌面绘图原语（gui.c 用） ============

static inline void gfx_pixel(uint32_t x, uint32_t y, uint32_t rgb) {
    if (!active || x >= fb_w || y >= fb_h) return;
    uint32_t* line = (uint32_t*)(fb + y * fb_pitch);
    line[x] = pixel_from_rgb(rgb);
}

// 填充矩形（扁平设计的基础）
void gfx_fill_rect(uint32_t x, uint32_t y, uint32_t w, uint32_t h, uint32_t rgb) {
    if (!active) return;
    uint32_t px = pixel_from_rgb(rgb);
    for (uint32_t yy = 0; yy < h; yy++) {
        if (y + yy >= fb_h) break;
        uint32_t* line = (uint32_t*)(fb + (y + yy) * fb_pitch);
        for (uint32_t xx = 0; xx < w; xx++) {
            if (x + xx >= fb_w) break;
            line[x + xx] = px;
        }
    }
}

// 圆角矩形（扁平卡片；r=圆角半径，逐行收缩）
void gfx_fill_round(uint32_t x, uint32_t y, uint32_t w, uint32_t h,
                    uint32_t rgb, uint32_t r) {
    if (!active) return;
    if (r * 2 > w) r = w / 2;
    if (r * 2 > h) r = h / 2;
    for (uint32_t yy = 0; yy < h; yy++) {
        uint32_t inset = 0;
        if (yy < r) {
            // 圆角四分之一：内缩 = r - sqrt(r^2 - (r-y)^2)
            uint32_t dy = r - yy;
            uint32_t dx = r;
            // 整数近似：从 dy*r 估算（足够扁平观感）
            while (dx > 0 && (uint64_t)dx * dx + (uint64_t)dy * dy > (uint64_t)r * r) dx--;
            inset = r - dx;
        } else if (yy >= h - r) {
            uint32_t dy = yy - (h - r - 1);
            uint32_t dx = r;
            while (dx > 0 && (uint64_t)dx * dx + (uint64_t)dy * dy > (uint64_t)r * r) dx--;
            inset = r - dx;
        }
        uint32_t* line = (uint32_t*)(fb + (y + yy) * fb_pitch);
        for (uint32_t xx = inset; xx + inset < w; xx++) {
            if (x + xx >= fb_w) break;
            line[x + xx] = pixel_from_rgb(rgb);
        }
    }
}

// 像素定位文字（GUI 用；ch 为 8x16 网格但可从任意像素 x/y 起）
void gfx_text_at(uint32_t x, uint32_t y, const char* s, uint32_t fg, uint32_t bg) {
    if (!active) return;
    uint32_t save_fg = fg_p, save_bg = bg_p;
    (void)save_fg; (void)save_bg;
    uint32_t nfg = pixel_from_rgb(fg), nbg = pixel_from_rgb(bg);
    uint32_t px = x;
    while (*s) {
        char ch = *s++;
        if (ch == '\n') { px = x; y += 16; continue; }
        if (ch < ' ' || ch > '~') ch = '.';
        const unsigned char* g = font8x16[((unsigned char)ch < FONT8X16_FIRST + FONT8X16_COUNT)
            ? (unsigned char)ch - FONT8X16_FIRST : 0];
        for (uint32_t yy = 0; yy < 16; yy++) {
            if (y + yy >= fb_h) break;
            uint32_t* line = (uint32_t*)(fb + (y + yy) * fb_pitch);
            unsigned char bits = g[yy];
            for (uint32_t xx = 0; xx < 8; xx++) {
                if (px + xx >= fb_w) break;
                line[px + xx] = (bits & (0x80u >> xx)) ? nfg : nbg;
            }
        }
        px += 8;
    }
}

// 无背景版（透明文字：只画前景像素，用于彩色卡片上）
void gfx_text_trans(uint32_t x, uint32_t y, const char* s, uint32_t fg) {
    if (!active) return;
    uint32_t nfg = pixel_from_rgb(fg);
    uint32_t px = x;
    while (*s) {
        char ch = *s++;
        if (ch == '\n') { px = x; y += 16; continue; }
        if (ch < ' ' || ch > '~') ch = '.';
        const unsigned char* g = font8x16[((unsigned char)ch < FONT8X16_FIRST + FONT8X16_COUNT)
            ? (unsigned char)ch - FONT8X16_FIRST : 0];
        for (uint32_t yy = 0; yy < 16; yy++) {
            if (y + yy >= fb_h) break;
            uint32_t* line = (uint32_t*)(fb + (y + yy) * fb_pitch);
            unsigned char bits = g[yy];
            for (uint32_t xx = 0; xx < 8; xx++) {
                if (px + xx >= fb_w) break;
                if (bits & (0x80u >> xx)) line[px + xx] = nfg;
            }
        }
        px += 8;
    }
}


// v0.6.33 鼠标光标用：矩形像素反色（XOR 0xFFFFFF）——擦除/重画同一区域两次即恢复
void gfx_invert_rect(uint32_t x, uint32_t y, uint32_t w, uint32_t h) {
    if (!active) return;
    for (uint32_t yy = 0; yy < h; yy++) {
        if (y + yy >= fb_h) break;
        uint32_t* line = (uint32_t*)(fb + (y + yy) * fb_pitch);
        for (uint32_t xx = 0; xx < w; xx++) {
            if (x + xx >= fb_w) break;
            line[x + xx] ^= 0x00FFFFFFu;
        }
    }
}
