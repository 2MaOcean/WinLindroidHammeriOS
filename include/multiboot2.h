#ifndef WLHIOS_MULTIBOOT2_H
#define WLHIOS_MULTIBOOT2_H
#include "types.h"

#define MULTIBOOT2_BOOTLOADER_MAGIC 0x36d76289
#define MULTIBOOT_TAG_TYPE_END        0
#define MULTIBOOT_TAG_TYPE_MMAP       6
#define MULTIBOOT_TAG_TYPE_FRAMEBUFFER 8

// framebuffer tag（type=8）：bootloader 预设的图形模式信息
struct multiboot_tag_framebuffer {
    uint32_t type;
    uint32_t size;
    uint64_t framebuffer_addr;   // 线性 framebuffer 物理地址
    uint32_t framebuffer_pitch;  // 每行字节数
    uint32_t framebuffer_width;
    uint32_t framebuffer_height;
    uint8_t  framebuffer_bpp;
    uint8_t  framebuffer_type;   // 1 = direct RGB
    uint8_t  color_info[6];      // RGB 位偏移/掩码（type=1 时前 3 对有效）
};

struct multiboot_tag {
    uint32_t type;
    uint32_t size;
};

struct multiboot_mmap_entry {
    uint64_t addr;
    uint64_t len;
    uint32_t type;
    uint32_t zero;
} __attribute__((packed));
#define MULTIBOOT_MEMORY_AVAILABLE 1

struct multiboot_tag_mmap {
    uint32_t type;
    uint32_t size;
    uint32_t entry_size;
    uint32_t entry_version;
    struct multiboot_mmap_entry entries[0];
};

#endif
