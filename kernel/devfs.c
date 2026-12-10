#include "devfs.h"
#include "vfs.h"
#include "ata.h"
#include "permission.h"
#include "console.h"
#include "heap.h"
#include "types.h"

// v0.6.17：/dev 设备目录与 srn 导航目录（Linux 同步）。
//
// 设备来源：
//   ATA 扫描登记盘 → /dev/sda、/dev/sdb、...（真实设备节点，
//   cat/echo > 经 VFS 路由到 ata_read_lba_d/ata_write_lba_d）
//   lp0            → 虚拟打印机（写入 = 打印到控制台/串口）
//
// srn 导航目录：/root/srn 与 /home/user/srn 下实时放置
//   sda -> /dev/sda、sdb -> /dev/sdb、lp0 -> /dev/lp0
// 用户在此放入的文件是普通 RAMFS 文件，真实落在该目录下，
// 并随 persist save 正常持久化（链接与设备节点由本文件运行时重建）。

// srn 导航目录位置（与 vfs_init 预置的树一致）
static const char* SRN_DIRS[] = { "/root/srn", "/home/user/srn" };
#define SRN_DIR_COUNT (sizeof(SRN_DIRS) / sizeof(SRN_DIRS[0]))

// 设备节点名（ATA 盘按登记顺序 sda..sdd；lp0 固定）
static void disk_name(int d, char* buf, int buflen) {
    // "sd" + 'a' + 序号；buf 由调用方保证 >= 5 字节
    (void)buflen;
    buf[0] = 's'; buf[1] = 'd'; buf[2] = (char)('a' + d); buf[3] = '\0';
}

void devfs_populate(void) {
    // v0.6.21：盘源优先 AHCI（真机 SATA），无 AHCI 时回退 ATA PIO
    //（dev_id 约定：0-1 = ATA 盘，16+d = AHCI 盘——vfs.c dev_read 路由区分）
    extern int ahci_disk_count(void);
    extern uint32_t ahci_disk_sectors(int);
    int n = ahci_disk_count() > 0 ? ahci_disk_count() : ata_disk_count();
    int use_ahci = ahci_disk_count() > 0;
    for (int d = 0; d < n && d < ATA_MAX_DISKS; d++) {
        char nm[8];
        disk_name(d, nm, sizeof(nm));
        char path[16];
        int p = 0;
        const char* pre = "/dev/";
        while (*pre) path[p++] = *pre++;
        for (int i = 0; nm[i]; i++) path[p++] = nm[i];
        path[p] = '\0';
        // 幂等：已存在则跳过（重复 populate 不重复挂节点）
        if (vfs_resolve_link(path)) continue;
        uint32_t dev_id = use_ahci ? (16u + (uint32_t)d) : (uint32_t)d;
        uint32_t cap = (use_ahci ? ahci_disk_sectors(d) : ata_disk_sectors(d)) * 512u;
        int rc = vfs_mknod_dev(path, dev_id, cap, PERM_ROOT);
        if (rc == VFS_OK) {
            console_puts("[DEV] /dev/");
            console_puts(nm);
            console_puts(use_ahci ? " (AHCI/SATA disk)\n" : " (ATA disk)\n");
        }
    }
    // lp0 虚拟打印机：属主 User——普通用户也能演示打印
    if (!vfs_resolve_link("/dev/lp0")) {
        if (vfs_mknod_dev("/dev/lp0", WLH_DEV_LP0, 0, PERM_USER) == VFS_OK)
            console_puts("[DEV] /dev/lp0 (virtual printer)\n");
    }
    devfs_refresh_srn();
}

void devfs_refresh_srn(void) {
    // 系统操作：/root/srn 属 Root，普通用户触发刷新时需要临时提权
    //（同 persist 模式）；链接属主仍设为所在目录的属主，
    // 用户可以 rm 自己 srn 里的链接。
    uint32_t saved = perm_get_level();
    perm_set_level(PERM_SUPERROOT);

    for (uint32_t di = 0; di < SRN_DIR_COUNT; di++) {
        fs_node_t* dir = vfs_resolve_link(SRN_DIRS[di]);
        if (!dir || dir->flags != VFS_DIR) continue; // 树未预置（不应发生）

        // 1) 清掉旧的设备链接（只删本组件创建的 LINK 节点，不碰用户文件）
        for (int d = 0; d < ATA_MAX_DISKS; d++) {
            char nm[8];
            disk_name(d, nm, sizeof(nm));
            fs_node_t* old = vfs_find_in_dir(dir, nm);
            if (old && old->flags == VFS_SYMLINK) {
                // 直接摘链释放（内核系统操作，不走权限）
                fs_node_t* par = old->parent;
                if (par->first_child == old) par->first_child = old->next_sibling;
                else {
                    fs_node_t* prev = par->first_child;
                    while (prev && prev->next_sibling != old) prev = prev->next_sibling;
                    if (prev) prev->next_sibling = old->next_sibling;
                }
                // 目标路径块链
                fs_block_t* b = old->data;
                while (b) { fs_block_t* nx = b->next; kfree(b); b = nx; }
                kfree(old);
            }
        }
        fs_node_t* oldlp = vfs_find_in_dir(dir, "lp0");
        if (oldlp && oldlp->flags == VFS_SYMLINK) {
            fs_node_t* par = oldlp->parent;
            if (par->first_child == oldlp) par->first_child = oldlp->next_sibling;
            else {
                fs_node_t* prev = par->first_child;
                while (prev && prev->next_sibling != oldlp) prev = prev->next_sibling;
                if (prev) prev->next_sibling = oldlp->next_sibling;
            }
            fs_block_t* b = oldlp->data;
            while (b) { fs_block_t* nx = b->next; kfree(b); b = nx; }
            kfree(oldlp);
        }

        // 2) 重建链接：sdX -> /dev/sdX（按当前扫描结果）、lp0 -> /dev/lp0
        int n = ata_disk_count();
        for (int d = 0; d < n && d < ATA_MAX_DISKS; d++) {
            char nm[8];
            disk_name(d, nm, sizeof(nm));
            char tgt[16];
            int t = 0;
            const char* pre = "/dev/";
            while (*pre) tgt[t++] = *pre++;
            for (int i = 0; nm[i]; i++) tgt[t++] = nm[i];
            tgt[t] = '\0';
            vfs_symlink_at(SRN_DIRS[di], nm, tgt, dir->owner);
        }
        vfs_symlink_at(SRN_DIRS[di], "lp0", "/dev/lp0", dir->owner);
    }

    perm_set_level(saved);
}

void devfs_srn_cmd(void) {
    devfs_refresh_srn();
    console_puts("[SRN] navigator refreshed (links follow /dev devices)\n");
    for (uint32_t di = 0; di < SRN_DIR_COUNT; di++) {
        console_puts("--- ");
        console_puts(SRN_DIRS[di]);
        console_puts(" ---\n");
        vfs_list(SRN_DIRS[di]);
    }
}
