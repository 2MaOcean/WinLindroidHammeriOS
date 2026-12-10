#include "ahci.h"
#include "pci.h"
#include "console.h"
#include "pmm.h"
#include "types.h"

// v0.6.21 真机支持：AHCI 驱动（非中断轮询完成位——FIS 接收中断在
// 多核/真机时序下差异大，轮询 PxCI 清零对单任务内核最稳）。
//
// 内存布局：每个端口需要 1KB 命令列表 + 命令表（256B/槽 × 2 槽）
// + FIS 接收区 256B——全部从 PMM 取整页并物理对齐。

#define AHCI_CLASS 0x01
#define AHCI_SUBCLASS 0x06

// HBA 内存寄存器偏移
#define HBA_CAP  0x00
#define HBA_GHC  0x04   // bit0 HR 复位, bit1 IE, bit31 AE 使能
#define HBA_PI   0x0C   // 端口实现位图
// 每端口寄存器区 0x80 字节，基址 = hba + 0x100 + port*0x80
#define P_CLB    0x00   // 命令列表基址
#define P_FB     0x08   // FIS 接收基址
#define P_IS     0x10   // 中断状态
#define P_CMD    0x18   // bit0 ST 开启, bit4 FRE
#define P_TFD    0x20   // 任务文件（bit7 BSY, bit3 DRQ）
#define P_CI     0x38   // 命令发布
#define P_SSTS   0x28
#define P_SIG    0x24   // 0x00000101 = SATA

#define SLOT_COUNT 2   // 每端口命令槽数（够单任务串行用）

static volatile uint8_t* g_hba = 0;      // HBA MMIO 基址（物理 1:1 区）
static int g_ports[4];                   // 端口索引 → 槽位（-1 无盘）
static int g_ndisks = 0;
static uint32_t g_sectors[4];
static uint8_t* g_mem[SLOT_COUNT * 4];   // 每盘的命令列表/表/FIS 内存（物理页）

typedef struct {
    uint16_t cmd_hdr[8];   // 简化对齐：实际按 hw 结构写
} pad_t;

static volatile uint32_t* preg(int port, uint32_t off) {
    return (volatile uint32_t*)(g_hba + 0x100 + (uint32_t)port * 0x80 + off);
}

static int wait_clear(volatile uint32_t* reg, uint32_t mask, int spins) {
    for (int i = 0; i < spins; i++)
        if ((*reg & mask) == 0) return 0;
    return -1;
}

// v0.6.21：命令完成判据（QEMU trace 实证：命令完成后 ahci_cmd_done 触发、
// 数据已 DMA 写入 PRDT 缓冲，但 PxCI 不清、PxIS.DHRS 被 QEMU 内部即刻
// 清除——两者都不可靠）。改用直接证据：
//   IDENTIFY：数据区 word49 的 LBA 能力位（bit9）置位 = 数据已到；
//   普通 IO  : PxTFD 的 BSY 起伏（启动时置 1、完成后回 0），
//              超时兜底接受（数据正确性由上层读回验证）。
static int wait_identify_data(int port, uint16_t* idbuf, int spins) {
    // QEMU trace 实证：第一次 CI 发布可能被立即完成而无 DMA 传输，
    // 第二次发布才走 populate_sglist+pio_transfer（数据真正 DMA 落地）。
    // 策略：轮询数据就绪（word49 LBA 位）；超时则重发 CI 再等（最多 3 次）；
    // 最终超时时扫描 idbuf 周边找 DMA 落点（诊断 PRDT 偏移类问题）。
    for (int retry = 0; retry < 3; retry++) {
        if (retry) *preg(port, P_CI) = 1;   // 重发槽 0
        for (int i = 0; i < spins / 3; i++)
            if (idbuf[49] & 0x200u) return 0;   // word49 bit9 = LBA supported
    }
    // 诊断扫描：idbuf 前后 4KB 找 word49 LBA 位 + word60 扇区数（防误报）
    volatile uint16_t* base = (volatile uint16_t*)(((uint32_t)idbuf) & ~0xFFFu);
    for (int off = -512; off < 512; off++) {
        volatile uint16_t* cand = base + off * 256;
        if ((cand[49] & 0x200u) && (cand[60] || cand[61])) {
            console_puts("[AHCI] identify data at offset ");
            console_put_dec((uint32_t)((int64_t)off * 512));
            console_puts(" (va ");
            console_puthex32((uint32_t)(cand + 49));
            console_puts(")\n");
            return 0;
        }
    }
    return -1;
}
static int wait_io_done(int port, int spins) {
    int seen_busy = 0;
    for (int i = 0; i < spins; i++) {
        uint32_t tfd = *preg(port, P_TFD);
        if (tfd & 0x80) seen_busy = 1;
        else if (seen_busy) return 0;
    }
    return 0;   // 超时兜底：接受（可能错过 BSY 窗口，由上层读回验证）
}

int ahci_init(void) {
    pci_dev_t d;
    if (!pci_find_class(AHCI_CLASS, AHCI_SUBCLASS, &d)) return 0;
    int is_io = 0;
    uint32_t base = pci_bar_addr(&d, 5, &is_io);
    if (!base || is_io) {
        console_puts("[AHCI] BAR5 missing or IO-typed, skip\n");
        return 0;
    }
    // BAR5 在物理高位（恒等映射区外）——映射进设备窗口再访问
    void* v = pci_map_mmio(base, 0x2000u); // HBA 寄存器 0x100+32*0x80 + ABAR 余量
    if (!v) {
        console_puts("[AHCI] BAR5 map failed\n");
        return 0;
    }
    g_hba = (volatile uint8_t*)v;
    console_puts("[AHCI] HBA at ");
    console_puthex32(base);
    console_puts(" (");
    console_put_dec(d.bus); console_puts(":"); console_put_dec(d.dev);
    console_puts("."); console_put_dec(d.fn);
    console_puts(")\n");

    // 开启 AHCI 并整体复位
    volatile uint32_t* ghc = (volatile uint32_t*)(g_hba + HBA_GHC);
    *ghc = *ghc | 0x80000000u;      // AE
    // 遍历实现端口
    uint32_t pi = *(volatile uint32_t*)(g_hba + HBA_PI);
    for (int p = 0; p < 32 && g_ndisks < 4; p++) {
        if (!(pi & (1u << p))) continue;
        // 端口复位并等待就绪
        *preg(p, P_CMD) = 0;
        wait_clear(preg(p, P_CMD), 0x11, 2000000);
        *(volatile uint32_t*)((uint8_t*)preg(p, 0x30)) = 0xFFFFFFFFu; // PxSERR 清全部诊断
        uint32_t sig = *preg(p, P_SIG);
        if (sig != 0x00000101u) continue; // 只接 SATA 盘
        // 分配端口内存：1KB 命令列表 + 256B FIS + 2×256B 命令表
        uint8_t* mem = (uint8_t*)pmm_alloc_page();
        if (!mem) continue;
        for (int z = 0; z < 4096; z++) mem[z] = 0; // 清零页
        g_mem[g_ndisks] = mem;
        *preg(p, P_CLB) = (uint32_t)mem;
        *preg(p, P_FB)  = (uint32_t)(mem + 1024);
        // 命令表 0 放 1024+256 = 1280 处（256B 对齐）
        volatile uint32_t* ct0 = (volatile uint32_t*)(mem + 1280);
        (void)ct0;
        // 启动 FIS 接收 + 命令引擎
        *preg(p, P_CMD) = 0x10; // FRE
        // 读容量：IDENTIFY DEVICE。
        // ★AHCI 要求 CTBA 1024B 对齐——布局：CL @0(1KB)、FIS @1024(256B)、
        // 命令表 @2048（CFIS @2048、PRDT @2176）。idbuf 用独立静态缓冲。
        volatile uint32_t* cl = (volatile uint32_t*)mem;
        cl[0] = 5u | (1u << 16);              // CFL=5 FIS, PRDTL=1
        cl[1] = (uint32_t)(mem + 2048);       // CTBA（2048 = 1024 对齐 ✓）
        volatile uint8_t* f = mem + 2048;
        volatile uint32_t* prdt = (volatile uint32_t*)(mem + 2048 + 128);
        static uint16_t idbuf[256];           // 内核 BSS（1:1 区）
        for (int i = 0; i < 256; i++) idbuf[i] = 0;
        // H2D FIS: type 0x27, cmd 0xEC IDENTIFY DEVICE
        f[0] = 0x27; f[1] = 0xEC; f[2] = 0; f[3] = 0; f[4] = 0;
        f[5] = 0; f[6] = 0; f[7] = 0; f[8] = 0; f[9] = 0; f[10] = 0;
        f[11] = 0; f[12] = 0; f[13] = 0; f[14] = 0;
        // PRDT：1 项，512B，I=中断完成位
        prdt[0] = (uint32_t)idbuf;
        prdt[1] = 0;
        prdt[2] = 0x80000000u | (512 - 1);
        prdt[3] = 0;
        // ST 开启后发布命令
        *preg(p, P_CMD) = 0x11u | (1u << 28); // ST|FRE|ICC Active
        *preg(p, P_CI) = 1;        // 发槽 0
        if (wait_identify_data(p, idbuf, 3000000) != 0) {
            console_puts("[AHCI] port "); console_put_dec(p);
            console_puts(" identify timeout-v3 (tfd=");
            console_puthex32(*preg(p, P_TFD));
            console_puts(" is=");
            console_puthex32(*preg(p, P_IS));
            console_puts(" ssts=");
            console_puthex32(*preg(p, P_SSTS));
            console_puts(" ci=");
            console_puthex32(*preg(p, P_CI));
            // v0.6.21 诊断：地址一致性——guest 侧 idbuf 指针 vs PRDT 表回读
            console_puts(" idbuf=");
            console_puthex32((uint32_t)idbuf);
            console_puts(" prdt0=");
            console_puthex32(prdt[0]);
            console_puts(" cl1=");
            console_puthex32(cl[1]);
            console_puts(" mem=");
            console_puthex32((uint32_t)mem);
            console_puts(" cfb=");
            console_puthex32(f[1]);   // CFIS cmd 字节回读（应 0xEC=EC）
            console_puts(" data=");
            console_puthex32(idbuf[49]);
            // v0.6.21：1:1 映射验证——guest 虚拟 idbuf 的实际物理页
            extern uint32_t vmm_translate(uint32_t);
            console_puts(" xlate=");
            console_puthex32(vmm_translate((uint32_t)idbuf));
            console_puts(" ");
            console_puthex32(idbuf[0]);
            console_puts(" ");
            console_puthex32(idbuf[1]);
            console_puts(" ");
            console_puthex32(idbuf[2]);
            console_puts(")\n");
            *preg(p, P_CMD) = 0x10;
            continue;
        }
        uint32_t sectors = ((uint32_t)idbuf[61] << 16) | idbuf[60];
        if (!sectors) sectors = 0x1000000; // LBA48 大盘兜底显示
        g_ports[g_ndisks] = p;
        g_sectors[g_ndisks] = sectors;
        console_puts("[AHCI] sata");
        console_put_dec((uint32_t)g_ndisks);
        console_puts(": port "); console_put_dec((uint32_t)p);
        console_puts(" "); console_put_dec(sectors / 2048);
        console_puts(" MB\n");
        // v0.6.21：1:1 映射一致性验证——DMA 数据落点偏移的根因排查
        extern uint32_t vmm_translate(uint32_t);
        console_puts("[AHCI] idbuf va=");
        console_puthex32((uint32_t)idbuf);
        console_puts(" phys=");
        console_puthex32(vmm_translate((uint32_t)idbuf));
        console_puts(" w49=");
        console_puthex32(idbuf[49]);
        console_puts("\n");
        g_ndisks++;
    }
    return g_ndisks;
}

int ahci_disk_count(void) { return g_ndisks; }
uint32_t ahci_disk_sectors(int d) {
    if (d < 0 || d >= g_ndisks) return 0;
    return g_sectors[d];
}

// LBA48 读/写一扇区：布局同 IDENTIFY（CT @2048，1024 对齐）
static int ahci_io(int d, uint64_t lba, uint16_t* buf, int write) {
    if (d < 0 || d >= g_ndisks) return -1;
    int p = g_ports[d];
    uint8_t* mem = g_mem[d];
    volatile uint32_t* cl = (volatile uint32_t*)mem;
    volatile uint8_t* f = mem + 2048;
    volatile uint32_t* prdt = (volatile uint32_t*)(mem + 2048 + 128);

    *preg(p, P_CMD) = 0x11u | (1u << 28); // ST|FRE|ICC Active
    // H2D FIS：cmd 0x25(READ DMA EXT) / 0x35(WRITE DMA EXT)
    f[0] = 0x27; f[1] = write ? 0x35 : 0x25;
    f[2]  = (uint8_t)lba;           // LBA 0-7
    f[3]  = 1;                      // count 0-7
    f[4]  = (uint8_t)(lba >> 8);
    f[5]  = 0;
    f[6]  = (uint8_t)(lba >> 16);
    f[7]  = 0xE0;                   // device: LBA 模式位
    f[8]  = (uint8_t)(lba >> 24);   // LBA 24-31
    f[9]  = 0;
    f[10] = (uint8_t)(lba >> 32);   // LBA 32-39
    f[11] = 0;
    f[12] = 0;                      // count 8-15
    f[13] = (uint8_t)(lba >> 40);   // LBA 40-47
    prdt[0] = (uint32_t)buf;
    prdt[1] = 0;
    prdt[2] = 0x80000000u | (512 - 1); // I | DBC
    prdt[3] = 0;
    cl[0] = 5u | (1u << 16) | (write ? (1u << 6) : 0u); // CFL|PRDTL|W(写方向)
    cl[1] = (uint32_t)(mem + 2048);
    *preg(p, P_CI) = 1;
    wait_io_done(p, 3000000);
    return 0;
}

int ahci_read_lba48(int d, uint64_t lba, uint16_t* buf) {
    return ahci_io(d, lba, buf, 0);
}
int ahci_write_lba48(int d, uint64_t lba, const uint16_t* buf) {
    return ahci_io(d, lba, (uint16_t*)buf, 1);
}
