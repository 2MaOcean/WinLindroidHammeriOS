#ifndef WLHIOS_NET_H
#define WLHIOS_NET_H
#include "types.h"

// v0.6.21 真机支持：e1000 网卡驱动 + 最小网络栈。
// e1000（Intel 82540EM/82574L 等）：QEMU -device e1000 与大量真机 Intel
// 有线网卡同型号家族。轮询收发（单任务内核最稳，PIT tick 内 poll）。
// 网络栈：以太网 + ARP + IPv4 + ICMP echo + UDP + DHCP 客户端。

// 初始化网卡与协议栈（无网卡时静默，net_ready()=0）
void net_init(void);
// PIT tick 内调用：轮询 RX 队列（处理 ARP/ICMP/DHCP 应答）
void net_poll(void);
int  net_ready(void);                       // 网卡就绪（可收发）
void net_get_mac(uint8_t mac[6]);           // 本机 MAC
uint32_t net_get_ip(void);                  // 本机 IPv4（网络序，0=未配置）
uint32_t net_get_gateway(void);
// 发送 ICMP echo 请求并等待应答（返回 -1 超时，>=0 往返毫秒数）
int net_ping(uint32_t dst_ip_be);
// ifconfig 命令输出（MAC/IP/网关/DHCP 状态）
void net_ifconfig_cmd(void);
// ping 命令：解析点分十进制 + 三次尝试
void net_ping_cmd(const char* arg);
// 当前 DHCP 分配的 IP 字符串（"10.0.2.15"），未配置显示未配置
void net_ip_str(uint32_t ip_be, char* buf, int buflen);

#endif
