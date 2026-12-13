#include "ata.h"
#include "console.h"
#include "vfs.h"
#include "heap.h"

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

// 屏蔽从片 IRQ14/15(ATA 主/从完成中断):PIO 驱动轮询工作,
// 不需要中断;而内核尚未注册 IDT[46]/[47]——未屏蔽时 IDE 的
// IRQ14 会中断到空门触发 GPF(err=0x172,实测 v0.6.8)。
static void ata_mask_irq14_15(void) {
    outb_p(0xA1, inb_p(0xA1) | 0xC0);
}
static inline void outw_p(uint16_t port, uint16_t v) { __asm__ volatile("outw %0, %1"::"a"(v),"Nd"(port)); }

// 400ns 等待（读状态寄存器 4 次）
static void ata_400ns(uint16_t ctrl) {
    for (int i = 0; i < 4; i++) inb_p(ctrl);
}

// 等待 BSY 清零；返回 0 成功，-1 超时，-2 ERR
// v0.6.15：写路径失败诊断写 RAMFS（串口输出会丢字节，不可靠）
static void ata_diag(const char* tag, int r, uint32_t st) {
    fs_node_t* f = vfs_resolve("/tmp/ata_diag.txt");
    if (!f) { if (vfs_create("/tmp/ata_diag.txt", 0, &f) != 0) return; }
    char b[96]; int n = 0;
    const char* s = tag; while (*s && n < 60) b[n++] = *s++;
    b[n++] = ' ';
    // 数字转十进制
    uint32_t v = (uint32_t)r; char d[12]; int di = 0;
    if (v == 0) d[di++] = '0';
    while (v) { d[di++] = '0' + (v % 10); v /= 10; }
    while (di) b[n++] = d[--di];
    b[n++] = ' '; b[n++] = 's'; b[n++] = 't'; b[n++] = '=';
    const char* hx = "0123456789ABCDEF";
    for (int i = 7; i >= 0; i--) b[n++] = hx[(st >> (i * 4)) & 0xF];
    b[n++] = '\n';
    vfs_write(f, b, n);
}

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
    // 无设备时总线浮空：状态口读出 0xFF,直接跳过不发命令
    //（实测发 IDENTIFY 到空通道会 GPF）
    if (inb_p(io + 7) == 0xFF) return 2;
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

// v0.6.17：多盘登记表——扫描到的 ATA 盘按序记录（sda=0, sdb=1, ...）。
// io<0 表示该槽位无盘。
typedef struct { int io; int drive; uint32_t sectors; } ata_disk_t;
static ata_disk_t g_disks[ATA_MAX_DISKS];
static int g_ndisks = 0;

// 兼容旧接口：persist 等使用第 0 块盘
static int g_disk_io = -1;
static int g_disk_drive = 0;

int ata_disk_count(void) { return g_ndisks; }
uint32_t ata_disk_sectors(int d) {
    if (d < 0 || d >= ATA_MAX_DISKS || g_disks[d].io < 0) return 0;
    return g_disks[d].sectors;
}

void ata_scan(void) {
    ata_mask_irq14_15();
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
            if (g_ndisks < ATA_MAX_DISKS) {
                g_disks[g_ndisks].io = chans[c];
                g_disks[g_ndisks].drive = d;
                g_disks[g_ndisks].sectors = sectors;
                g_ndisks++;
            }
        }
    }
    // 第 0 块盘（sda）供旧接口使用
    if (g_ndisks > 0) { g_disk_io = g_disks[0].io; g_disk_drive = g_disks[0].drive; }
}

// LBA28 PIO 读一个扇区（指定盘；仅 ATA 盘）
static int ata_read_lba_once(int io, int drive, uint32_t lba, uint16_t* buf);

int ata_read_lba(uint32_t lba, uint16_t* buf) {
    return ata_read_lba_d(0, lba, buf);
}

int ata_read_lba_d(int d, uint32_t lba, uint16_t* buf) {
    if (d < 0 || d >= ATA_MAX_DISKS || g_disks[d].io < 0)
        { ata_diag("rd-nodisk", d, 0); return -2; }
    int io = g_disks[d].io, drive = g_disks[d].drive;
    // v0.6.16：设备偶发 busy（QEMU 时序），经典驱动应重试整条命令
    for (int retry = 0; retry < 3; retry++) {
        int r = ata_read_lba_once(io, drive, lba, buf);
        if (r == 0) return 0;
        if (retry < 2) ata_diag("rd-retry", r, inb_p(io + 7));
    }
    return -1;
}

static int ata_read_lba_once(int io, int drive, uint32_t lba, uint16_t* buf) {
    if (lba >= 0x10000000u) return -1;                  // 超 28 位范围
    outb_p(io + 6, (uint8_t)(0xE0 | (drive << 4) | ((lba >> 24) & 0x0F)));
    outb_p(io + 2, 1);                                  // 读 1 扇区
    outb_p(io + 3, (uint8_t)(lba & 0xFF));
    outb_p(io + 4, (uint8_t)((lba >> 8) & 0xFF));
    outb_p(io + 5, (uint8_t)((lba >> 16) & 0xFF));
    outb_p(io + 7, 0x20);                               // READ SECTORS
    int r = ata_wait_ready(io);
    if (r != 0) return -1;
    // v0.6.16：等 DRQ（数据就绪）——缺此等待时偶发读到空 FIFO（rd-retry 实锤）
    for (int i = 0; i < 1000000; i++) {
        uint8_t s = inb_p(io + 7);
        if (s & 0x01) return -2;
        if (s & 0x08) { r = 0; break; }
        if (!(s & 0x80) && i > 500000) return -1;
    }
    ata_read_words(io, buf);
    return 0;
}

// LBA28 PIO 写一个扇区（仅 ATA 盘；调用方保证 lba 合法、buf 256 字）
static int ata_write_lba_once(int io, int drive, uint32_t lba, const uint16_t* buf);

int ata_write_lba(uint32_t lba, const uint16_t* buf) {
    return ata_write_lba_d(0, lba, buf);
}

int ata_write_lba_d(int d, uint32_t lba, const uint16_t* buf) {
    if (d < 0 || d >= ATA_MAX_DISKS || g_disks[d].io < 0)
        { ata_diag("wr-nodisk", d, 0); return -2; }
    int io = g_disks[d].io, drive = g_disks[d].drive;
    for (int retry = 0; retry < 3; retry++) {
        int r = ata_write_lba_once(io, drive, lba, buf);
        if (r == 0) return 0;
        if (retry < 2) ata_diag("wr-retry", r, inb_p(io + 7));
    }
    return -1;
}

static int ata_write_lba_once(int io, int drive, uint32_t lba, const uint16_t* buf) {
    if (lba >= 0x10000000u) return -1;
    outb_p(io + 6, (uint8_t)(0xE0 | (drive << 4) | ((lba >> 24) & 0x0F)));
    outb_p(io + 2, 1);
    outb_p(io + 3, (uint8_t)(lba & 0xFF));
    outb_p(io + 4, (uint8_t)((lba >> 8) & 0xFF));
    outb_p(io + 5, (uint8_t)((lba >> 16) & 0xFF));
    outb_p(io + 7, 0x30);                               // WRITE SECTORS
    int r = ata_wait_ready(io);
    if (r != 0) {
        ata_diag("wr-ready", r, inb_p(io + 7));
        return -1;
    }
    // v0.6.16：等 DRQ（设备要求数据）
    for (int i = 0; i < 1000000; i++) {
        uint8_t s = inb_p(io + 7);
        if (s & 0x01) return -2;
        if (s & 0x08) break;
        if (!(s & 0x80) && i > 500000) return -1;
    }
    for (int i = 0; i < 256; i++) outw_p(io, buf[i]);
    // 等待写盘完成（BSY 清零）
    for (int i = 0; i < 1000000; i++)
        if (!(inb_p(io + 7) & 0x80)) return 0;
    // v0.6.15 诊断：写后 BSY 等待超时
    ata_diag("wr-bsy", -1, inb_p(io + 7));
    return -1;
}

void ata_dump_lba(uint32_t lba) {
    // v0.6.23 N2'' 修复：旧 kmalloc(512) 时循环读 buf[i+1]（i 到 255）会
    // 越界 2 字节——堆块恰好落在页尾时读到未映射页 → Page Fault
    //（ataread 2000 实测崩溃，0/1000 因堆布局不同而幸存）。
    // 多分配 2 字节余量 + 循环内边界保护，双保险。
    uint16_t* buf = (uint16_t*)kmalloc(512 + 2);
    if (!buf) { console_puts("ataread: out of memory\n"); return; }
    int r = ata_read_lba(lba, buf);
    if (r == -2) { console_puts("ataread: no ATA disk (try qemu -drive file=disk.img,format=raw,if=ide)\n"); kfree(buf); return; }
    if (r != 0) { console_puts("ataread: read error\n"); kfree(buf); return; }
    for (uint32_t i = 0; i < 256; i++) {
        if (i % 8 == 0) {
            console_puthex32(lba * 512 + i * 2);
            console_puts(": ");
        }
        // i+1 越界保护（v0.6.23 N2''）
        uint32_t hi = (i + 1 < 256) ? buf[i + 1] : 0;
        console_puthex32(((uint32_t)hi << 16) | buf[i]); // 大端展示两个字节
        i++; // 每行 4 个双字 = 16 字节
        console_puts(" ");
        // v0.6.11 N2' 修复:原条件 i%8==0 判在本轮 i++ 之后(i 序列恒奇数),
        // 换行从未输出——32 行全连排(用户抓包实证)。行尾 = 处理完 word7/15/...
        if (i % 8 == 7) console_puts("\n");
    }
    kfree(buf);
}
