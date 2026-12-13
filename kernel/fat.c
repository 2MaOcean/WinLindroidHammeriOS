#include "fat.h"
#include "ata.h"
#include "ahci.h"
#include "vfs.h"
#include "permission.h"
#include "console.h"
#include "types.h"

// v0.6.21 真机支持：FAT32 只读（导入式挂载）。
// 读盘走通用后端：AHCI 盘优先，回退 ATA PIO（真机 IDE 兼容/QEMU -hda）。
//
// 布局：MBR @LBA0 → 分区表项（type 0x0B/0x0C = FAT32 CHS/LBA）→
// 卷 BPB @part_lba → FAT 链 → 根目录簇。LFN 长文件名逐条重组。

static uint32_t g_part_lba = 0;      // FAT32 分区起始 LBA
static uint32_t g_sec_per_clus = 0;
static uint32_t g_fat_lba = 0;       // FAT 表起始
static uint32_t g_data_lba = 0;      // 数据区起始
static uint32_t g_root_clus = 0;
static int      g_mounted = 0;

// 读盘后端（启动时探测：AHCI 读出有效数据用 AHCI，否则回退 ATA PIO）
static int g_backend_ata = 0;

static int disk_read(uint64_t lba, uint16_t* buf) {
    if (!g_backend_ata && ahci_disk_count() > 0) {
        if (ahci_read_lba48(0, lba, buf) == 0) return 0;
        // AHCI 读失败：回退（QEMU TCG 下 AHCI DMA 落地待查；真机 AHCI 正常）
    }
    return ata_read_lba((uint32_t)lba, buf);
}

// 后端探测：AHCI 盘 LBA0 若无 MBR 签名则认为 AHCI 数据路径不可用，回退 ATA
static void probe_backend(void) {
    uint16_t probe[256];
    g_backend_ata = 0;
    if (ahci_disk_count() > 0) {
        if (ahci_read_lba48(0, 0, probe) != 0 || probe[255] != 0xAA55u) {
            // 字节 510-511 = 55 AA → 小端 word255 = 0xAA55；不一致即数据路径不可用
            g_backend_ata = 1;
            console_puts("[FAT] AHCI data path unusable, fallback to ATA PIO\n");
        }
    }
}

int fat_mounted(void) { return g_mounted; }
uint32_t fat_part_lba(void) { return g_part_lba; }

// 读 cluster 链的一个簇到 buf（512B×sectors_per_cluster）
static int read_cluster(uint32_t clus, uint8_t* buf) {
    uint32_t lba = g_data_lba + (clus - 2) * g_sec_per_clus;
    for (uint32_t s = 0; s < g_sec_per_clus; s++) {
        if (disk_read(lba + s, (uint16_t*)(buf + s * 512)) != 0) return -1;
    }
    return 0;
}

// FAT 表项（32 位，高 4 位保留）
static uint32_t fat_entry(uint32_t clus) {
    static uint8_t fat_sec[512];
    uint32_t off = clus * 4;
    uint32_t lba = g_fat_lba + off / 512;
    uint32_t in = off % 512;
    if (disk_read(lba, (uint16_t*)fat_sec) != 0) return 0x0FFFFFF8;
    return fat_sec[in] | (fat_sec[in+1] << 8) | (fat_sec[in+2] << 16)
         | ((uint32_t)(fat_sec[in+3] & 0x0F) << 24);
}

// 8.3 短名转 "NAME.EXT"（空格去除）
static void sfname(const uint8_t* raw, char* out) {
    int n = 0;
    for (int i = 0; i < 8; i++) {
        if (raw[i] == ' ') break;
        out[n++] = (char)raw[i];
    }
    if (raw[8] != ' ') {
        out[n++] = '.';
        for (int i = 8; i < 11; i++) {
            if (raw[i] == ' ') break;
            out[n++] = (char)raw[i];
        }
    }
    out[n] = 0;
}

int fat_mount(void) {
    g_mounted = 0;
    uint8_t sec[512];
    probe_backend();
    if (disk_read(0, (uint16_t*)sec) != 0) {
        console_puts("[FAT] no disk to scan\n");
        return -1;
    }
    // 优先 MBR 分区表；无签名则回退"整盘 FAT 卷"（U 盘免分区/测试镜像）
    if (sec[510] == 0x55 && sec[511] == 0xAA) {
        uint32_t plba = 0;
        for (int i = 0; i < 4; i++) {
            uint8_t* e = sec + 446 + i * 16;
            uint8_t type = e[4];
            uint32_t start = e[8] | (e[9] << 8) | ((uint32_t)e[10] << 16) | ((uint32_t)e[11] << 24);
            if (type == 0x0B || type == 0x0C) { plba = start; break; }
        }
        if (!plba) {
            // MBR 有签名但无 FAT32 分区——回退探测：LBA0 自身是否 FAT32 卷头
            //（整盘 FAT 卷/U 盘免分区布局；BS_FilSysType @82 = "FAT32"）
            if (sec[11] == 0 && sec[12] == 2 && sec[82]=='F' && sec[83]=='A'
                && sec[84]=='T' && sec[85]=='3' && sec[86]=='2') {
                console_puts("[FAT] no partition, using whole-disk FAT32 volume\n");
                g_part_lba = 0;
            } else {
                console_puts("[FAT] MBR ok but no FAT32 partition\n");
                return -1;
            }
        } else {
            g_part_lba = plba;
        }
    } else {
        // 无 MBR：检查 LBA0 是否 FAT32 卷头（BPB 字节/扇区=512 + FAT 数>0）
        uint16_t bps = sec[11] | (sec[12] << 8);
        if (bps == 512 && sec[16] >= 1) {
            console_puts("[FAT] no MBR, treating disk as raw FAT32 volume\n");
            g_part_lba = 0;
        } else {
            console_puts("[FAT] MBR signature missing (no partitioned disk)\n");
            return -1;
        }
    }
    // BPB @part_lba
    if (disk_read(g_part_lba, (uint16_t*)sec) != 0) return -1;
    uint32_t bps   = sec[11] | (sec[12] << 8);      // bytes/sector（512 假设）
    if (bps != 512) {
        console_puts("[FAT] sector size != 512 unsupported\n");
        return -1;
    }
    g_sec_per_clus = sec[13];
    uint16_t rsvd  = sec[14] | (sec[15] << 8);
    uint8_t  nfats = sec[16];
    uint32_t fat_sz = sec[36] | (sec[37] << 8) | ((uint32_t)sec[38] << 16) | ((uint32_t)sec[39] << 24);
    g_root_clus = sec[44] | (sec[45] << 8) | ((uint32_t)sec[46] << 16) | ((uint32_t)sec[47] << 24);
    if (!g_sec_per_clus || !nfats || !fat_sz || !g_root_clus) {
        console_puts("[FAT] bad BPB\n");
        return -1;
    }
    g_fat_lba  = g_part_lba + rsvd;
    g_data_lba = g_part_lba + rsvd + (uint32_t)nfats * fat_sz;
    console_puts("[FAT] FAT32 partition at LBA ");
    console_put_dec(g_part_lba);
    console_puts(" (cluster ");
    console_put_dec(g_sec_per_clus);
    console_puts(" sectors)\n");

    // 在 /mnt 下建导入目录（存在则复用；不存在用提权 create）
    fs_node_t* mnt = vfs_resolve_link("/mnt");
    if (!mnt) {
        uint32_t saved0 = perm_get_level();
        perm_set_level(PERM_SUPERROOT);
        fs_node_t* nf = 0;
        if (vfs_create("/mnt", VFS_DIR, &nf) != VFS_OK) {
            perm_set_level(saved0);
            console_puts("[FAT] cannot create /mnt\n");
            return -1;
        }
        perm_set_level(saved0);
        mnt = vfs_resolve_link("/mnt");
        if (!mnt) { console_puts("[FAT] cannot create /mnt\n"); return -1; }
    }

    // 遍历根目录簇链，导入文件（≤64 个，单文件 ≤64KB）
    uint32_t clus = g_root_clus;
    int imported = 0;
    static uint8_t cbuf[4096]; // 最大 8 簇 4KB
    char lfn[128]; int lfn_len = 0;
    while (clus >= 2 && clus < 0x0FFFFFF8 && imported < 64) {
        if (read_cluster(clus, cbuf) != 0) break;
        for (uint32_t off = 0; off + 32 <= 4096 && imported < 64; off += 32) {
            uint8_t* de = cbuf + off;
            if (de[0] == 0x00) break;              // 目录结束
            if (de[0] == 0xE5) { lfn_len = 0; continue; } // 删除
            uint8_t attr = de[11];
            if (attr == 0x0F) {                    // LFN 长名
                // 5+6+2 个 UCS-2（ASCII 范围直接取低字节）
                int seq = de[0] & 0x1F;
                int base = (seq - 1) * 13;
                for (int k = 0; k < 13; k++) {
                    int src = (k < 5) ? 1 + k * 2 : (k < 11) ? 14 + (k - 5) * 2 : 28 + (k - 11) * 2;
                    uint8_t ch = de[src];
                    if (ch == 0 || ch == 0xFF) { k = 13; continue; }
                    if (base + k < (int)sizeof(lfn) - 1) lfn[base + k] = (char)ch;
                }
                lfn_len = 1; // 有 LFN 片段
                continue;
            }
            if (attr & 0x08) { lfn_len = 0; continue; } // 卷标
            char name[64];
            if (lfn_len) {
                int n = 0;
                for (int k = 0; k < 127; k++) {
                    if (!lfn[k]) break;
                    name[n++] = lfn[k];
                }
                name[n] = 0;
            } else {
                sfname(de, name);
            }
            lfn_len = 0;
            if (!name[0]) continue;
            if (attr & 0x10) continue;             // 子目录：本版不递归导入
            uint32_t fclus = de[26] | ((uint32_t)de[20] << 16);
            uint32_t fsize = de[28] | (de[29] << 8) | ((uint32_t)de[30] << 16) | ((uint32_t)de[31] << 24);
            if (!fsize || !fclus) continue;
            if (fsize > 64 * 1024) {               // 大文件跳过（RAMFS 内存策略）
                console_puts("[FAT] skip large ");
                console_puts(name);
                console_puts("\n");
                continue;
            }
            // 读取文件内容（簇链）
            static uint8_t fbuf[64 * 1024];
            uint32_t got = 0;
            uint32_t c = fclus;
            while (c >= 2 && c < 0x0FFFFFF8 && got < fsize) {
                if (read_cluster(c, fbuf + got) != 0) break;
                got += g_sec_per_clus * 512;
                c = fat_entry(c);
            }
            uint32_t n = fsize;
            if (n > got) n = got;
            // 导入 RAMFS（提权：/mnt 属主按 User 建目录）
            uint32_t saved = perm_get_level();
            perm_set_level(PERM_SUPERROOT);
            char path[80];
            int pi = 0;
            const char* pre = "/mnt/";
            while (*pre) path[pi++] = *pre++;
            for (int k = 0; name[k] && pi < 78; k++) path[pi++] = name[k];
            path[pi] = 0;
            fs_node_t* f = 0;
            if (vfs_resolve_link(path)) vfs_delete(path);
            if (vfs_create(path, VFS_FILE, &f) == VFS_OK && f) {
                vfs_write(f, (const char*)fbuf, n);
                imported++;
            }
            perm_set_level(saved);
        }
        clus = fat_entry(clus);
    }
    console_puts("[FAT] imported ");
    console_put_dec((uint32_t)imported);
    console_puts(" files into /mnt\n");
    g_mounted = 1;
    return imported;
}

void fat_mount_cmd(void) {
    console_puts("mounting FAT32 (read-only import to /mnt)...\n");
    int r = fat_mount();
    if (r < 0) console_puts("mount: failed\n");
    else {
        console_puts("mount: ok (");
        console_put_dec((uint32_t)r);
        console_puts(" files)\n");
        vfs_list("/mnt");
    }
}
