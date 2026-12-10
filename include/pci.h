#ifndef WLHIOS_PCI_H
#define WLHIOS_PCI_H
#include "types.h"

// v0.6.21 真机支持：PCI 配置空间枚举（CF8/CFC 机制，真机与 QEMU 通用）。
// 真机的 AHCI/SATA 控制器、e1000 网卡、virtio 设备都挂在 PCI 上。

#define PCI_MAX_DEVICES 16

typedef struct {
    uint8_t  bus, dev, fn;
    uint16_t vendor_id, device_id;
    uint8_t  class_code, subclass, prog_if;
    uint32_t bar[6];        // BAR0-5 原始值（bit0=1 为 IO 端口，0 为 MMIO）
    uint8_t  irq_line;      // 中断引脚路由到的 IRQ（0xFF = 无）
} pci_dev_t;

// 全量扫描（kernel_main 调用一次），返回找到的设备数
int pci_scan(void);
// 第 i 个设备（越界返回 0）
const pci_dev_t* pci_get(int i);
// 按类/子类查找第一个设备（0x0106=AHCI），找到返回 1
int pci_find_class(uint8_t class_code, uint8_t subclass, pci_dev_t* out);
// 按 vendor/device 查找（e1000 = 0x8086/0x100E），找到返回 1
int pci_find_device(uint16_t vendor_id, uint16_t device_id, pci_dev_t* out);
// 读 BAR0 的物理地址（MMIO BAR；IO BAR 返回端口基址）
uint32_t pci_bar_addr(const pci_dev_t* d, int bar_index, int* is_io);
// v0.6.21：把 PCI 设备 MMIO 区映射进内核虚拟地址空间。
// 1:1 恒等区只覆盖 <128MB 的 RAM；设备 BAR 在物理高位（如 0xFEBB0000），
// 直接访问会 #PF——统一映射到设备窗口 0x3F000000 起（静态 1:1 区外）。
// 成功返回虚拟基址，失败返回 0。
void* pci_map_mmio(uint32_t phys, uint32_t size);

#endif
