#include "rtc.h"
#include "types.h"

// v0.6.33 CMOS RTC 读取（GUI 顶栏时钟）。
static inline void rtc_outb(uint16_t p, uint8_t v) { __asm__ volatile("outb %0, %1" :: "a"(v), "Nd"(p)); }
static inline uint8_t rtc_inb(uint16_t p) { uint8_t r; __asm__ volatile("inb %1, %0" : "=a"(r) : "Nd"(p)); return r; }

static uint8_t cmos_read(uint8_t reg) {
    rtc_outb(0x70, reg);
    return rtc_inb(0x71);
}

// 读 CMOS 时间。返回 0 成功。BCD 转二进制、12h 转 24h。
int rtc_read(uint8_t* hour, uint8_t* minute, uint8_t* second) {
    // 等更新完成（regA bit7 UIP）
    for (int i = 0; i < 100000; i++) {
        if (!(cmos_read(0x0A) & 0x80)) break;
    }
    uint8_t s = cmos_read(0x00);
    uint8_t m = cmos_read(0x02);
    uint8_t h = cmos_read(0x04);
    uint8_t b = cmos_read(0x0B);
    if (!(b & 0x04)) {                       // BCD
        s = (uint8_t)((s >> 4) * 10 + (s & 0x0F));
        m = (uint8_t)((m >> 4) * 10 + (m & 0x0F));
        h = (uint8_t)((h >> 4) * 10 + (h & 0x0F));
    }
    if (!(b & 0x02) && (h & 0x80)) {         // 12h 制 + PM
        h = (uint8_t)(((h & 0x7F) % 12) + 12);
    } else if (!(b & 0x02)) {                // 12h 制 AM
        h = (uint8_t)(h % 12);
    }
    if (hour) *hour = h;
    if (minute) *minute = m;
    if (second) *second = s;
    return 0;
}
