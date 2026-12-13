#ifndef WLHIOS_INSTALL_H
#define WLHIOS_INSTALL_H
#include "types.h"

// v0.6.25 多通道 Linux 软件安装（权限：Admin 及以上，SuperRoot 提权写 /bin）
// 1) ISO 内嵌 pkgs.tar：启动装载（kernel/pkgs.c）
// 2) installmnt [name]：FAT32 外部存储（/mnt）→ /bin
// 3) installb <name> <total>：串口 base64 传输（ACK 流控）

int install_from_mnt(const char* only_name);   // 负=错误；>=0 安装数
// installb 接收循环：dst 为已创建的 /bin/<name> 节点；
// linebuf/linecap 为 shell 提供的行缓冲（含 input_getchar 阻塞读）
int installb_receive(void* dst, uint32_t total, char linebuf[], int linecap);

#endif
