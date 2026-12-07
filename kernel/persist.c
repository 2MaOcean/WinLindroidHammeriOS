#include "persist.h"
#include "ata.h"
#include "vfs.h"
#include "console.h"
#include "permission.h"
#include "pmm.h"
#include "heap.h"
#include "types.h"

// RAMFS 持久化（P3）：树序列化到 ATA 磁盘 LBA 2000 起的固定区。
// 布局：
//   LBA2000      [magic "WLHP"][ver u32][nfiles u32][payload_lba u32]
//   LBA2001+     逐文件 [路径 32B][大小 u32][数据（扇区对齐填充）]
// 目录不单独存——load 时按文件路径逐级 vfs_create 建目录。
// 全部走 ATA PIO 单扇区读写（ata_write_lba/ata_read_lba），无 DMA。

#define PERSIST_BASE_LBA 2000u
#define PERSIST_MAX_SECTORS 500u          // 预算 256KB
#define PERSIST_MAGIC 0x50484C57u         // "WLHP" 小端
#define PERSIST_VER 1u
#define PNAME_MAX 32u

static uint32_t g_nfiles = 0;             // 最近一次 save 的文件数
static int g_last_op = 0;                 // 1=save -1=load 0=无

// ---------- 内部：遍历 RAMFS 收集文件并逐个写盘 ----------
static int persist_save_inner(void);
static int persist_load_inner(void);

typedef struct {
    uint32_t lba;        // 当前写游标（下一个空闲扇区）
    uint32_t count;      // 已写文件数
    int err;             // 非 0 = 中止
} save_ctx_t;

static void save_walk(fs_node_t* dir, const char* prefix, save_ctx_t* cx);

static void save_one_file(fs_node_t* f, const char* path, save_ctx_t* cx) {
    uint32_t size = f->size;
    uint32_t sectors = (size + 511u) / 512u;
    // 头：[路径 32B][大小 4B] = 1 扇区；数据跟后
    uint8_t hdr[512];
    for (uint32_t i = 0; i < 512; i++) hdr[i] = 0;
    for (uint32_t i = 0; i < PNAME_MAX - 1 && path[i]; i++) hdr[i] = path[i];
    hdr[32] = (uint8_t)(size & 0xFF);
    hdr[33] = (uint8_t)((size >> 8) & 0xFF);
    hdr[34] = (uint8_t)((size >> 16) & 0xFF);
    hdr[35] = (uint8_t)((size >> 24) & 0xFF);
    if (ata_write_lba(cx->lba, (const uint16_t*)hdr) != 0) { cx->err = 1; return; }
    cx->lba++;
    // 数据：vfs_read_raw_at 逐扇区读 → 逐扇区写
    uint8_t blk[512];
    for (uint32_t done = 0; done < size && !cx->err; done += 512) {
        uint32_t can = size - done; if (can > 512) can = 512;
        for (uint32_t i = 0; i < 512; i++) blk[i] = 0;
        vfs_read_raw_at(f, done, (char*)blk, can);
        if (ata_write_lba(cx->lba, (const uint16_t*)blk) != 0) { cx->err = 2; return; }
        cx->lba++;
    }
    cx->count++;
}

static void save_walk(fs_node_t* dir, const char* prefix, save_ctx_t* cx) {
    if (cx->err) return;
    for (fs_node_t* ch = dir->first_child; ch && !cx->err; ch = ch->next_sibling) {
        // 拼全路径
        char path[80]; uint32_t pi = 0;
        const char* pre = prefix; while (*pre && pi < 78) path[pi++] = *pre++;
        const char* nm = ch->name; while (*nm && pi < 78) path[pi++] = *nm++;
        path[pi] = '\0';
        if (ch->flags == VFS_DIR) {
            // 子目录：拼斜杠继续走
            char sub[80];
            uint32_t si = 0; const char* pp = path;
            while (*pp && si < 78) sub[si++] = *pp++;
            sub[si++] = '/'; sub[si] = '\0';
            save_walk(ch, sub, cx);
        } else {
            if (ch->size == 0) continue; // 空文件跳过（load 时 touch 不了也无害）
            if (cx->lba >= PERSIST_BASE_LBA + PERSIST_MAX_SECTORS) { cx->err = 3; return; }
            save_one_file(ch, path, cx);
        }
    }
}

int persist_save(void) {
    uint32_t saved_level = perm_get_level();
    perm_set_level(PERM_SUPERROOT);
    int r = persist_save_inner();
    perm_set_level(saved_level);
    return r;
}

static int persist_save_inner(void) {
    fs_node_t* root = vfs_get_root();
    if (!root) return -1;
    save_ctx_t cx; cx.lba = PERSIST_BASE_LBA + 1; cx.count = 0; cx.err = 0;
    save_walk(root, "/", &cx);
    if (cx.err) { console_puts("[PERSIST] save failed code="); console_put_dec(cx.err); console_puts("\n"); return -cx.err; }
    // 写头
    uint8_t hdr[512];
    for (uint32_t i = 0; i < 512; i++) hdr[i] = 0;
    hdr[0] = (uint8_t)(PERSIST_MAGIC & 0xFF);
    hdr[1] = (uint8_t)((PERSIST_MAGIC >> 8) & 0xFF);
    hdr[2] = (uint8_t)((PERSIST_MAGIC >> 16) & 0xFF);
    hdr[3] = (uint8_t)((PERSIST_MAGIC >> 24) & 0xFF);
    hdr[4] = (uint8_t)(PERSIST_VER & 0xFF);
    hdr[8] = (uint8_t)(cx.count & 0xFF);
    hdr[9] = (uint8_t)((cx.count >> 8) & 0xFF);
    if (ata_write_lba(PERSIST_BASE_LBA, (const uint16_t*)hdr) != 0) {
        console_puts("[PERSIST] header write failed\n"); return -1;
    }
    g_nfiles = cx.count; g_last_op = 1;
    console_puts("[PERSIST] saved "); console_put_dec(cx.count);
    console_puts(" files, "); console_put_dec(cx.lba - PERSIST_BASE_LBA - 1);
    console_puts(" sectors\n");
    return (int)cx.count;
}

// ---------- 恢复 ----------
static int load_mkdirs(const char* path) {
    // 逐级 create 目录（已存在忽略）；最后一段前的所有段
    char cur[80]; uint32_t ci = 0;
    const char* p = path;
    if (*p == '/') cur[ci++] = *p++;   // 保留前导斜杠（绝对路径语义）
    while (1) {
        while (*p && *p != '/') cur[ci++] = *p++;
        cur[ci] = '\0';
        if (!*p) break;
        // cur 是一级目录（不含尾斜杠）
        fs_node_t* ex = vfs_resolve(cur);
        if (!ex) { fs_node_t* nf = 0; if (vfs_create(cur, 1, &nf) != 0) return -1; }
        ci = 0; p++; // 跳过 '/'
    }
    return 0;
}

int persist_load(void) {
    // 系统级恢复：临时提升到最高权限（/bin 预置文件 owner=Root，
    // User 上下文的 vfs_delete/create/append 会被属主检查拒绝）
    uint32_t saved_level = perm_get_level();
    perm_set_level(PERM_SUPERROOT);
    int r = persist_load_inner();
    perm_set_level(saved_level);
    return r;
}

static int persist_load_inner(void) {
    uint8_t hdr[512];
    if (ata_read_lba(PERSIST_BASE_LBA, (uint16_t*)hdr) != 0) return -1;
    uint32_t magic = hdr[0] | (hdr[1] << 8) | (hdr[2] << 16) | ((uint32_t)hdr[3] << 24);
    if (magic != PERSIST_MAGIC) return -2; // 无签名
    uint32_t nfiles = hdr[8] | (hdr[9] << 8);
    uint32_t lba = PERSIST_BASE_LBA + 1;
    uint32_t ok = 0;
    for (uint32_t i = 0; i < nfiles && i < 256; i++) {
        uint8_t hdrf[512];
        if (ata_read_lba(lba, (uint16_t*)hdrf) != 0) return -1;
        lba++;
        char path[80]; uint32_t pi = 0;
        for (; pi < PNAME_MAX - 1 && hdrf[pi]; pi++) path[pi] = hdrf[pi];
        path[pi] = '\0';
        uint32_t size = hdrf[32] | (hdrf[33] << 8) | (hdrf[34] << 16) | ((uint32_t)hdrf[35] << 24);
        if (!path[0] || !size) continue;
        load_mkdirs(path);
        fs_node_t* f = 0;
        if (vfs_resolve(path)) {
            // 已存在：先删再建（恢复为盘上内容）——root 以下权限由内核级执行
            vfs_delete(path);
        }
        if (vfs_create(path, 0, &f) != 0 || !f) return -1;
        uint8_t blk[512];
        for (uint32_t done = 0; done < size; done += 512) {
            uint32_t can = size - done; if (can > 512) can = 512;
            if (ata_read_lba(lba, (uint16_t*)blk) != 0) return -1;
            lba++;
            if (vfs_append(f, (const char*)blk, can) != (int)can) return -1;
        }
        ok++;
    }
    g_nfiles = ok; g_last_op = -1;
    console_puts("[PERSIST] restored "); console_put_dec(ok); console_puts(" files\n");
    return (int)ok;
}

void persist_status(void) {
    console_puts("[PERSIST] last_op=");
    if (g_last_op == 1) console_puts("save");
    else if (g_last_op == -1) console_puts("load");
    else console_puts("none");
    console_puts(" files="); console_put_dec(g_nfiles);
    // 签名探测
    uint8_t hdr[512];
    if (ata_read_lba(PERSIST_BASE_LBA, (uint16_t*)hdr) == 0) {
        uint32_t magic = hdr[0] | (hdr[1] << 8) | (hdr[2] << 16) | ((uint32_t)hdr[3] << 24);
        console_puts(" disk=");
        if (magic == PERSIST_MAGIC) { console_puts("valid nfiles="); console_put_dec(hdr[8] | (hdr[9] << 8)); }
        else console_puts("empty");
    } else console_puts(" disk=none");
    console_puts("\n");
}

void persist_wipe(void) {
    uint8_t z[512];
    for (uint32_t i = 0; i < 512; i++) z[i] = 0;
    if (ata_write_lba(PERSIST_BASE_LBA, (const uint16_t*)z) == 0) {
        console_puts("[PERSIST] wiped\n"); g_nfiles = 0; g_last_op = 0;
    } else console_puts("[PERSIST] wipe failed\n");
}

void persist_init(void) {
    // 启动自动恢复。g_disk_io 由 ata_scan 设置——persist 必须先扫 ATA，
    // 否则所有读写都因 g_disk_io=-1 失败（v0.6.16 首测实锤）
    ata_scan();
    // 无盘/无签名静默跳过
    uint8_t hdr[512];
    if (ata_read_lba(PERSIST_BASE_LBA, (uint16_t*)hdr) != 0) return;
    uint32_t magic = hdr[0] | (hdr[1] << 8) | (hdr[2] << 16) | ((uint32_t)hdr[3] << 24);
    if (magic != PERSIST_MAGIC) return;
    uint32_t n = hdr[8] | (hdr[9] << 8);
    if (!n) return;
    // v0.6.16：boot 时 ATA 读不稳定（设备未完全就绪，9 次重试仍失败——实测），
    // 运行时读稳定（persist load 验证通过）。autoload 降级为"检测+提示"，
    // 恢复由运行时 persist load 完成。
    console_puts("[PERSIST] disk has saved data; run 'persist load' to restore\n");
}
