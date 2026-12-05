#include "ata.h"
#include "console.h"

// ATA/ATAPI PIO 设备识别。
// 通道基址：primary 0x1F0，secondary 0x170；驱动器 0=master 1=slave。
// 流程：选盘 → 400ns 等待 → IDENTIFY DEVICE(0xEC)；
//       若 ERR 则可能是 ATAPI 包设备 → IDENTIFY PACKET(0xA1)。
// 本版本只识别（型号/容量/类型），读写留待持久 FS 版本。

#define ATA_PRIMARY   0x1F0
#define ATA_SECONDARY 0x170
#define ATA_CTRL_PRIMARY   0x3F6
#define ATA_CTRL_SECONDARY 0x376

static inline void outb_p(uint16_t port, uint8_t v) { __asm__ volatile("outb %0, %1"::"a"(v),"Nd"(port)); }
static inline uint8_t inb_p(uint16_t port) { uint8_t r; __asm__ volatile("inb %1, %0":"=a"(r):"Nd"(port)); return r; }
static inline uint16_t inw_p(uint16_t port) { uint16_t r; __asm__ volatile("inw %1, %0":"=a"(r):"Nd"(port)); return r; }

// 400ns 等待（读状态寄存器 4 次）
static void ata_400ns(uint16_t ctrl) {
    for (int i = 0; i < 4; i++) inb_p(ctrl);
}

// 等待 BSY 清零；返回 0 成功，-1 超时，-2 ERR
static int ata_wait_ready(uint16_t io) {
    for (int i = 0; i < 1000000; i++) {
        uint8_t s = inb_p(io + 7);
        if (!(s & 0x80)) { // BSY 清零
            if (s & 0x01) return -2; // ERR
            return 0;
        }
    }
    return -1;
}

static void ata_print_model(const uint16_t* id) {
    char model[41];
    for (int i = 0; i < 20; i++) {
        model[i * 2] = (char)(id[27 + i] >> 8);     // ATA 字序：高字节在前
        model[i * 2 + 1] = (char)(id[27 + i] & 0xFF);
    }
    model[40] = '\0';
    int end = 40;
    while (end > 0 && model[end - 1] == ' ') model[--end] = '\0'; // 去尾空格
    console_puts(model);
}

// 读 256 个 16 位字（数据寄存器）
static void ata_read_words(uint16_t io, uint16_t* id) {
    for (int i = 0; i < 256; i++) id[i] = inw_p(io);
}

// 识别单个驱动器；返回 0=ATA 盘 1=ATAPI 2=无设备 -1=错误
static int ata_identify(uint16_t io, uint16_t ctrl, int drive, uint16_t* id) {
    outb_p(io + 6, (uint8_t)(0xA0 | (drive << 4))); // 选盘（LBA 位）
    ata_400ns(ctrl);
    outb_p(io + 7, 0xEC); // IDENTIFY DEVICE
    uint8_t st = inb_p(io + 7);
    if (st == 0) return 2; // 无设备
    int r = ata_wait_ready(io);
    if (r == -2) {
        // ATA 命令报 ERR：多半是 ATAPI 包设备
        outb_p(io + 7, 0xA1); // IDENTIFY PACKET DEVICE
        r = ata_wait_ready(io);
        if (r != 0) return -1;
        ata_read_words(io, id);
        return 1;
    }
    if (r != 0) return -1;
    ata_read_words(io, id);
    return 0;
}

void ata_scan(void) {
    static const char* chan_name[2] = { "primary  ", "secondary" };
    uint16_t chans[2] = { ATA_PRIMARY, ATA_SECONDARY };
    uint16_t ctrls[2] = { ATA_CTRL_PRIMARY, ATA_CTRL_SECONDARY };
    uint16_t id[256];

    for (int c = 0; c < 2; c++) {
        for (int d = 0; d < 2; d++) {
            console_puts("[ATA] ");
            console_puts(chan_name[c]);
            console_puts(d == 0 ? " master: " : " slave : ");
            int t = ata_identify(chans[c], ctrls[c], d, id);
            if (t == 2) { console_puts("no device\n"); continue; }
            if (t < 0) { console_puts("identify error\n"); continue; }
            if (t == 1) {
                console_puts("ATAPI \"");
                ata_print_model(id);
                console_puts("\"\n");
                continue;
            }
            // ATA 盘：LBA 扇区数（word 60/61，512B/扇区）→ MB
            uint32_t sectors = ((uint32_t)id[61] << 16) | id[60];
            console_puts("ATA   \"");
            ata_print_model(id);
            console_puts("\" ");
            console_put_dec(sectors / 2048);
            console_puts(" MB\n");
        }
    }
}
