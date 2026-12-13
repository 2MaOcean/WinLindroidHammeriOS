#include "persist.h"
#include "ata.h"
#include "vfs.h"
#include "console.h"
#include "permission.h"
#include "pmm.h"
#include "heap.h"
#include "types.h"
#include "devfs.h"   // v0.6.17：load 后刷新 srn 导航目录的设备链接

// RAMFS 持久化（P3）：树序列化到 ATA 磁盘 LBA 2000 起的固定区。
// 布局：
//   LBA2000      [magic "WLHP"][ver u32][nfiles u32][payload_lba u32]
//   LBA2001+     逐文件 [路径 32B][大小 u32][数据（扇区对齐填充）]
// 目录不单独存——load 时按文件路径逐级 vfs_create 建目录。
// 全部走 ATA PIO 单扇区读写（ata_write_lba/ata_read_lba），无 DMA。

// v0.6.23 N1'' 修复：基址按盘容量动态选择——
//   盘 ≥ 32MB（65536 扇区）→ LBA61000（FAT 分区外的尾部布局，v0.6.21）；
//   盘 < 32MB → LBA2000（v0.6.16 传统布局）。
// 旧版固定 61000 使 8MB 盘（16384 扇区）根本装不下：
// save 写超范围假成功（"saved N files" 照打）、load 读超范围 code=11。
// 另：save 前检查 base+预算 ≤ 盘容量，杜绝静默越界。
#define PERSIST_BASE_LARGE 61000u
#define PERSIST_BASE_SMALL 2000u
#define PERSIST_LARGE_DISK_SECTORS 65536u  // 32MB
static uint32_t g_persist_base = PERSIST_BASE_SMALL;
static uint32_t g_persist_capacity_ok = 0;
#define PERSIST_BASE_LBA g_persist_base
#define PERSIST_MAX_SECTORS 500u          // 预算 256KB

static void persist_pick_base(void) {
    uint32_t sectors = ata_disk_sectors(0);
    if (sectors == 0) { g_persist_capacity_ok = 0; return; }
    if (sectors >= PERSIST_LARGE_DISK_SECTORS) {
        g_persist_base = PERSIST_BASE_LARGE;
    } else {
        g_persist_base = PERSIST_BASE_SMALL;
    }
    g_persist_capacity_ok = (g_persist_base + PERSIST_MAX_SECTORS + 8u <= sectors);
    console_puts("[PERSIST] base LBA "); console_put_dec(g_persist_base);
    console_puts(" (disk "); console_put_dec(sectors);
    console_puts(" sectors)\n");
}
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
        } else if (ch->flags == VFS_SYMLINK || ch->flags == VFS_DEV) {
            // v0.6.17：符号链接与设备节点不持久化——
            // 两者都是运行时由 devfs（devfs_populate/devfs_refresh_srn）
            // 按真实硬件枚举重建的；用户放进 srn 的普通文件照常保存。
            continue;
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
    persist_pick_base();
    if (!g_persist_capacity_ok) {
        console_puts("[PERSIST] save refused: base+budget exceeds disk size\n");
        return -20;
    }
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
// v0.6.17 重写（修 v0.6.16 P1 遗留）：逐级建目录必须用**完整绝对前缀**。
// 旧实现只有第一段带前导斜杠，后续段 cur="user"/"srn" 是相对路径——
// cwd 非 / 时（如 /home/user/srn）目录被错位建到 cwd 下（实测复现：
// /home/user/srn 下长出 user/、srn/ 目录）。
static int load_mkdirs(const char* path) {
    char cur[80];
    uint32_t ci = 0;
    const char* p = path;
    while (*p) {
        while (*p == '/') p++;              // 跳过斜杠
        if (!*p) break;
        char seg[VFS_MAX_NAME];
        uint32_t si = 0;
        while (*p && *p != '/' && si < VFS_MAX_NAME - 1) seg[si++] = *p++;
        seg[si] = '\0';
        if (!seg[0]) continue;
        // cur 累积完整绝对前缀：始终以 '/' 开头
        if (ci == 0) cur[ci++] = '/';
        else cur[ci++] = '/';
        for (uint32_t i = 0; seg[i] && ci < sizeof(cur) - 1; i++) cur[ci++] = seg[i];
        cur[ci] = '\0';
        if (!*p) break;                     // 最后一段是文件名本身，不建目录
        fs_node_t* ex = vfs_resolve_link(cur);
        if (!ex) { fs_node_t* nf = 0; if (vfs_create(cur, 1, &nf) != 0) return -1; }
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
    persist_pick_base();
    if (!g_persist_capacity_ok) {
        console_puts("[PERSIST] load refused: base+budget exceeds disk size\n");
        return -20;
    }
    if (ata_read_lba(PERSIST_BASE_LBA, (uint16_t*)hdr) != 0) {
        console_puts("[PERSIST] header read failed at LBA "); console_put_dec(PERSIST_BASE_LBA);
        console_puts("\n");
        return -11; // 头扇区读失败
    }
    uint32_t magic = hdr[0] | (hdr[1] << 8) | (hdr[2] << 16) | ((uint32_t)hdr[3] << 24);
    if (magic != PERSIST_MAGIC) return -2; // 无签名
    uint32_t nfiles = hdr[8] | (hdr[9] << 8);
    uint32_t lba = PERSIST_BASE_LBA + 1;
    uint32_t ok = 0;
    for (uint32_t i = 0; i < nfiles && i < 256; i++) {
        uint8_t hdrf[512];
        if (ata_read_lba(lba, (uint16_t*)hdrf) != 0) return -12; // 文件头读失败
        lba++;
        char path[80]; uint32_t pi = 0;
        for (; pi < PNAME_MAX - 1 && hdrf[pi]; pi++) path[pi] = hdrf[pi];
        path[pi] = '\0';
        uint32_t size = hdrf[32] | (hdrf[33] << 8) | (hdrf[34] << 16) | ((uint32_t)hdrf[35] << 24);
        if (!path[0] || !size) continue;
        if (load_mkdirs(path) != 0) return -13;   // 建目录失败
        fs_node_t* f = 0;
        if (vfs_resolve(path)) {
            // 已存在：先删再建（恢复为盘上内容）——root 以下权限由内核级执行
            vfs_delete(path);
        }
        if (vfs_create(path, 0, &f) != 0 || !f) return -14; // 建文件失败
        uint8_t blk[512];
        for (uint32_t done = 0; done < size; done += 512) {
            uint32_t can = size - done; if (can > 512) can = 512;
            if (ata_read_lba(lba, (uint16_t*)blk) != 0) return -15; // 数据读失败
            lba++;
            // v0.6.17 修 P0：vfs_append 成功返回 VFS_OK(0) 而非字节数——
            // v0.6.16 误与 can 比较，load 恒在第一块就 abort（CI 假阳性：
            // 文件仍在内存，cat 照样出内容掩盖了失败）
            if (vfs_append(f, (const char*)blk, can) != VFS_OK) return -16; // 写入失败
        }
        ok++;
    }
    g_nfiles = ok; g_last_op = -1;
    console_puts("[PERSIST] restored "); console_put_dec(ok); console_puts(" files\n");
    // v0.6.17：链接与设备节点不在盘上——恢复后重建 srn 导航目录的设备链接
    devfs_refresh_srn();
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
