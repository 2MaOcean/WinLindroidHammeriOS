#ifndef WLHIOS_DEVFS_H
#define WLHIOS_DEVFS_H

// v0.6.17：/dev 设备目录与 srn 导航目录。
//
// Linux 同步：/dev 下的设备节点从真实硬件枚举（ATA 扫描结果）；
// srn 导航目录在每个用户家目录下（/root/srn、/home/user/srn），
// 实时放置设备符号链接（sda → /dev/sda、lp0 → /dev/lp0），
// 用户/软件通过 srn/sda 真实访问到 /dev/sda（VFS 路径解析自动展开链接）；
// 用户放入 srn 的文件就是该目录下的普通 RAMFS 文件，
// 实际可在 /home/用户名/srn 下找到。

// 按 ATA 扫描结果填充 /dev（sda/sdb/... + lp0 虚拟打印机）。
// 须在 persist_init（内部 ata_scan）之后调用。
void devfs_populate(void);

// 刷新 srn 导航目录：重建设备符号链接（设备变化/持久化恢复后调用）。
// 已存在的同名链接先删再建（幂等）；链接属主跟随所在目录。
void devfs_refresh_srn(void);

// shell 的 `srn` 命令：刷新导航目录并列出两处 srn 的内容
void devfs_srn_cmd(void);

#endif
