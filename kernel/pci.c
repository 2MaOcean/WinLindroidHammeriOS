#include "pci.h"
#include "console.h"
#include "vmm.h"

// v0.6.21 真机支持：PCI 配置空间枚举。
// 访问机制：CF8 端口写地址（bus<<16 | dev<<11 | fn<<8 | off&0xFC | 0x80000000），
// CF8+4（0xCFC）读写数据——x86 平台真机与 QEMU 一致。

static pci_dev_t g_devs[PCI_MAX_DEVICES];
static int g_ndevs = 0;

static inline void outl(uint16_t port, uint32_t val) {
    __asm__ volatile("outl %0, %1" : : "a"(val), "Nd"(port));
}
static inline uint32_t inl(uint16_t port) {
    uint32_t r; __asm__ volatile("inl %1, %0" : "=a"(r) : "Nd"(port)); return r;
}

#define PCI_ADDR_PORT 0xCF8
#define PCI_DATA_PORT 0xCFC

static uint32_t pci_cfg_read(uint8_t bus, uint8_t dev, uint8_t fn, uint8_t off) {
    uint32_t addr = 0x80000000u
        | ((uint32_t)bus << 16) | ((uint32_t)dev << 11)
        | ((uint32_t)fn << 8) | (off & 0xFC);
    outl(PCI_ADDR_PORT, addr);
    return inl(PCI_DATA_PORT);
}

static void pci_cfg_write(uint8_t bus, uint8_t dev, uint8_t fn, uint8_t off, uint32_t val) {
    uint32_t addr = 0x80000000u
        | ((uint32_t)bus << 16) | ((uint32_t)dev << 11)
        | ((uint32_t)fn << 8) | (off & 0xFC);
    outl(PCI_ADDR_PORT, addr);
    outl(PCI_DATA_PORT, val);
}

static void pci_probe(uint8_t bus, uint8_t dev, uint8_t fn) {
    if (g_ndevs >= PCI_MAX_DEVICES) return;
    uint32_t id = pci_cfg_read(bus, dev, fn, 0x00);
    uint16_t vendor = (uint16_t)(id & 0xFFFF);
    if (vendor == 0xFFFF || vendor == 0) return; // 空槽位

    pci_dev_t* d = &g_devs[g_ndevs];
    d->bus = bus; d->dev = dev; d->fn = fn;
    d->vendor_id = vendor;
    d->device_id = (uint16_t)(id >> 16);

    uint32_t cc = pci_cfg_read(bus, dev, fn, 0x08);
    d->class_code = (uint8_t)(cc >> 24);
    d->subclass   = (uint8_t)(cc >> 16);
    d->prog_if    = (uint8_t)(cc >> 8);

    // BAR0-5 与中断线
    for (int i = 0; i < 6; i++)
        d->bar[i] = pci_cfg_read(bus, dev, fn, (uint8_t)(0x10 + i * 4));
    uint32_t il = pci_cfg_read(bus, dev, fn, 0x3C);
    d->irq_line = (uint8_t)(il & 0xFF);

    // v0.6.21 关键：使能 command 寄存器（MEM space + Bus Master）。
    // 真机由 BIOS 固件完成；QEMU 直启无固件——不使能则设备 DMA 被
    // 拒绝：AHCI 命令永远不执行（tfd 停留空闲）、e1000 收发全盲。
    // 桥类设备（0x0600/0x0601）跳过。
    if (d->class_code != 0x06) {
        uint32_t cmd = pci_cfg_read(bus, dev, fn, 0x04);
        if ((cmd & 0x07) != 0x07)
            pci_cfg_write(bus, dev, fn, 0x04, (cmd & ~0xFFFFu) | 0x07u);
    }

    g_ndevs++;
}

int pci_scan(void) {
    g_ndevs = 0;
    // 保守扫描 bus 0-2（真机多层总线树留给 P4——主流单桥拓扑够用）
    for (int bus = 0; bus <= 2; bus++) {
        for (int dev = 0; dev < 32; dev++) {
            // 功能 0 的 vendor==FFFF 表示整个槽位空（多功能位不展开）
            uint32_t id = pci_cfg_read((uint8_t)bus, (uint8_t)dev, 0, 0x00);
            if ((id & 0xFFFF) == 0xFFFF) continue;
            pci_probe((uint8_t)bus, (uint8_t)dev, 0);
            // 多功能设备：头类型 bit7（简化：尝试 fn 1-3，空槽自动跳过）
            uint32_t ht = pci_cfg_read((uint8_t)bus, (uint8_t)dev, 0, 0x0C);
            if (ht & 0x00800000u) {
                for (int fn = 1; fn < 4; fn++) pci_probe((uint8_t)bus, (uint8_t)dev, (uint8_t)fn);
            }
        }
    }
    return g_ndevs;
}

const pci_dev_t* pci_get(int i) {
    if (i < 0 || i >= g_ndevs) return 0;
    return &g_devs[i];
}

int pci_find_class(uint8_t class_code, uint8_t subclass, pci_dev_t* out) {
    for (int i = 0; i < g_ndevs; i++) {
        if (g_devs[i].class_code == class_code && g_devs[i].subclass == subclass) {
            if (out) *out = g_devs[i];
            return 1;
        }
    }
    return 0;
}

int pci_find_device(uint16_t vendor_id, uint16_t device_id, pci_dev_t* out) {
    for (int i = 0; i < g_ndevs; i++) {
        if (g_devs[i].vendor_id == vendor_id && g_devs[i].device_id == device_id) {
            if (out) *out = g_devs[i];
            return 1;
        }
    }
    return 0;
}

uint32_t pci_bar_addr(const pci_dev_t* d, int bar_index, int* is_io) {
    if (!d || bar_index < 0 || bar_index > 5) return 0;
    uint32_t raw = d->bar[bar_index];
    if (is_io) *is_io = (int)(raw & 1);
    if (raw & 1) return raw & 0xFFFFFFFCu;      // IO 端口基址
    return raw & 0xFFFFFFF0u;                    // MMIO 物理基址
}

// 设备 MMIO 窗口：静态 1:1 区（<128MB RAM）之外、VMM 1GB 线性内。
#define DEV_MMIO_BASE 0x3F000000u
static uint32_t g_dev_mmio_next = DEV_MMIO_BASE;

void* pci_map_mmio(uint32_t phys, uint32_t size) {
    if (!phys) return 0;
    uint32_t pages = (size + 4095u) / 4096u;
    uint32_t virt = g_dev_mmio_next;
    for (uint32_t i = 0; i < pages; i++) {
        if (vmm_map_page(virt + i * 4096u, phys + i * 4096u, 0) != 0) return 0;
    }
    g_dev_mmio_next += pages * 4096u;
    return (void*)virt;
}
