#ifndef WLHIOS_PKGS_H
#define WLHIOS_PKGS_H
#include "types.h"

// v0.6.24 Linux 软件安装路线1：ISO /pkgs + GRUB module 启动装载。
// mbi = multiboot2 boot info 地址（kernel_main 收到的那个）；
// 扫描 module tag（type 3），把 ustar 格式的 pkgs.tar 导入 RAMFS /bin。
int pkgs_install_from_mbi(uint32_t mbi);

#endif
