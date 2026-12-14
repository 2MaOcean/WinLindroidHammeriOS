#include "net.h"
#include "pci.h"
#include "console.h"
#include "types.h"

// v0.6.21 真机支持：e1000 驱动 + 最小网络栈（单文件，轮询收发）。
//
// e1000 MMIO（legacy 描述符环，轮询模式——单任务内核最稳，PIT tick poll）：
//   CTRL 0x0000, RCTL 0x0100, TCTL 0x0400, RDBAL 0x2800/RDBAH 0x2804,
//   RDLEN 0x2808/RDH 0x2810/RDT 0x2818, TDBAL 0x3800/TDLEN 0x3808/
//   TDH 0x3810/TDT 0x3818, RAL 0x5400/RAH 0x5404, ICR 0x00C0
// RX legacy 描述符 16B: [0-7] addr, [8-9] length, [10] status(DD=bit0)
// TX legacy 描述符 16B: [0-7] addr, [8-9] length, [14] cso, [15] cmd(EOP|IFCS)
//
// 网络栈：以太网 + ARP(缓存) + IPv4 + ICMP echo + UDP + DHCP 客户端。
// QEMU user 网络(SLIRP)对 DHCP/ICMP echo 均有响应，真机家用路由同协议。

// ---------------- MMIO 基元 ----------------
static volatile uint8_t* g_mmio = 0;
// v0.6.25 N2-b 防护：MMIO 偏移界限（BAR0 128KB 窗口内），
// 野偏移返回 0/忽略，避免越入未映射页（用户实测 CR2=0x3F002810 触发 PF）
#define E1000_MMIO_SIZE 0x20000u
static inline uint32_t rd(uint32_t off) {
    if (off >= E1000_MMIO_SIZE) return 0;
    return *(volatile uint32_t*)(g_mmio + off);
}
static inline void wr(uint32_t off, uint32_t v) {
    if (off >= E1000_MMIO_SIZE) return;
    *(volatile uint32_t*)(g_mmio + off) = v;
}

#define RX_RING 8
#define TX_RING 8
static uint8_t  g_rxbuf[RX_RING][2048];
static uint8_t  g_txbuf[TX_RING][2048];
static uint8_t  g_rx_desc[RX_RING][16];
static uint8_t  g_tx_desc[TX_RING][16];
static volatile int g_rx_tail = 0;

static uint8_t  g_mac[6];
static uint32_t g_ip = 0, g_gw = 0, g_mask = 0;
static int g_ready = 0;
static int g_dhcp_ok = 0;
static volatile int g_ping_seq_seen = -1; // net_rx_frame 收到 echo reply 时置序号

// ---------------- 工具 ----------------
static uint32_t mk_ip(int a, int b, int c, int d) {
    return ((uint32_t)a) | ((uint32_t)b << 8) | ((uint32_t)c << 16) | ((uint32_t)d << 24);
}
static uint16_t cksum(const uint8_t* p, uint32_t len) {
    uint32_t s = 0;
    for (uint32_t i = 0; i + 1 < len; i += 2) s += (uint32_t)p[i] | ((uint32_t)p[i+1] << 8);
    if (len & 1) s += p[len-1];
    while (s >> 16) s = (s & 0xFFFF) + (s >> 16);
    return (uint16_t)(~s & 0xFFFF);
}
static uint16_t swap16(uint16_t v) { return (uint16_t)((v << 8) | (v >> 8)); }
static uint32_t swap32(uint32_t v) {
    return ((v & 0xFF) << 24) | ((v & 0xFF00) << 8) | ((v >> 8) & 0xFF00) | (v >> 24);
}
static void k_copy(void* d, const void* s, uint32_t n) {
    uint8_t* dd = d; const uint8_t* ss = s;
    while (n--) *dd++ = *ss++;
}
static int k_zero_mac(const uint8_t* m) {
    for (int i = 0; i < 6; i++) if (m[i]) return 0;
    return 1;
}

// ---------------- ARP 缓存 ----------------
#define ARP_CACHE 8
static uint32_t g_arp_ip[ARP_CACHE];
static uint8_t  g_arp_mac[ARP_CACHE][6];
static int      g_arp_n = 0;

static void arp_learn(uint32_t ip, const uint8_t* mac) {
    for (int i = 0; i < g_arp_n; i++)
        if (g_arp_ip[i] == ip) { k_copy(g_arp_mac[i], mac, 6); return; }
    if (g_arp_n < ARP_CACHE) {
        g_arp_ip[g_arp_n] = ip;
        k_copy(g_arp_mac[g_arp_n], mac, 6);
        g_arp_n++;
    }
}
// 查 ARP；无缓存时发请求并返回 0（调用方稍后重试）
static const uint8_t* arp_resolve(uint32_t ip_be) {
    for (int i = 0; i < g_arp_n; i++)
        if (g_arp_ip[i] == ip_be) return g_arp_mac[i];
    return 0;
}

// ---------------- e1000 收发 ----------------
static void e1000_rx_init(void) {
    for (int i = 0; i < RX_RING; i++) {
        k_copy(g_rx_desc[i], &(uint32_t){(uint32_t)g_rxbuf[i]}, 4);
        g_rx_desc[i][8] = 0; g_rx_desc[i][9] = 0; // length
        g_rx_desc[i][10] = 0;                      // status
    }
    wr(0x2800, (uint32_t)g_rx_desc);
    wr(0x2804, 0);
    wr(0x2808, RX_RING * 16);
    wr(0x2810, 0);
    wr(0x2818, RX_RING - 1);
    // RCTL：EN|SBP|UPE|MPE|BAM|BSIZE 2048|SECRC
    wr(0x0100, 0x0100801Eu);
}
static void e1000_tx_init(void) {
    for (int i = 0; i < TX_RING; i++) {
        for (int z = 0; z < 16; z++) g_tx_desc[i][z] = 0;
        k_copy(g_tx_desc[i], &(uint32_t){(uint32_t)g_txbuf[i]}, 4);
    }
    wr(0x3800, (uint32_t)g_tx_desc);
    wr(0x3804, 0);
    wr(0x3808, TX_RING * 16);
    wr(0x3810, 0);
    wr(0x3818, 0);
    wr(0x0400, 0x010400FAu); // EN|PSP|CT 0x0F|COLD full-duplex
}

static int e1000_send(const void* frame, uint32_t len) {
    if (!g_ready) return -1;
    uint32_t tdt = rd(0x3818) % TX_RING;
    uint32_t tdh = rd(0x3810) % TX_RING;
    if ((tdt + 1) % TX_RING == tdh) return -1; // 环满（丢一帧，可接受）
    k_copy(g_txbuf[tdt], frame, len);
    // legacy TX 描述符：addr(8B) + len(2B@8) + cso(1B@10) + cmd(1B@11)
    // cmd：EOP=0x01（包结束）| IFCS=0x02（硬件补 CRC）
    uint8_t* d = g_tx_desc[tdt];
    d[8]  = (uint8_t)len; d[9] = (uint8_t)(len >> 8);
    d[10] = 0;            // cso
    d[11] = 0x03;         // EOP | IFCS
    d[12] = 0; d[13] = 0; // status/errors
    wr(0x3818, (tdt + 1) % 65536);
    // 轮询完成（TDD）
    for (int i = 0; i < 3000000; i++) {
        if (((rd(0x3810) % TX_RING) != tdt) || (d[12] & 0x01)) break;
        __asm__ volatile("nop");
    }
    return 0;
}

// 轮询收包：返回帧长（0=无）
static int e1000_recv(void* out, uint32_t outlen) {
    if (!g_ready) return 0;
    uint32_t rdh = rd(0x2810) % RX_RING;
    if (rdh == (uint32_t)(g_rx_tail % RX_RING)) return 0;
    // legacy RX 描述符 16B：addr(8B) + length(2B@8) + csum(2B@10) +
    // status(1B@12, DD=bit0) + errors(1B@13)
    uint8_t* d = g_rx_desc[g_rx_tail % RX_RING];
    if (!(d[12] & 0x01)) { // DD 未置位
        wr(0x2818, (uint32_t)(g_rx_tail % RX_RING));
        g_rx_tail++;
        return 0;
    }
    uint32_t len = (uint32_t)d[8] | ((uint32_t)d[9] << 8);
    uint32_t n = len; if (n > outlen) n = outlen;
    k_copy(out, g_rxbuf[g_rx_tail % RX_RING], n);
    d[12] = 0;
    wr(0x2818, (uint32_t)(g_rx_tail % RX_RING));
    g_rx_tail++;
    return (int)n;
}

// ---------------- DHCP（BOOTP over UDP 68->67 广播） ----------------
#define DHCP_MAGIC 0x63825363u
static int dhcp_xchg(uint8_t msg_type) {
    // 构造 BOOTP/DHCP 包：以太广播 + IP/UDP + BOOTP
    static uint8_t fr[512];
    for (int i = 0; i < 512; i++) fr[i] = 0;
    const uint8_t bcast[6] = {0xFF,0xFF,0xFF,0xFF,0xFF,0xFF};
    const uint8_t zmac[6] = {0};
    k_copy(fr, bcast, 6);          // 以太目的
    k_copy(fr + 6, g_mac, 6);      // 源
    fr[12] = 0x08; fr[13] = 0x00;  // IPv4
    // IP 头 20B @14
    fr[14] = 0x45; fr[15] = 0;
    fr[16] = 0; fr[17] = (uint8_t)(20 + 8 + 240); // 总长 268（BOOTP 240B）
    fr[18] = 0; fr[19] = 0;                        // id
    fr[20] = 0; fr[21] = 0;                        // flags/frag
    fr[22] = 64; fr[23] = 17;                      // TTL/UDP
    fr[24] = 0; fr[25] = 0;                        // 校验和后算
    k_copy(fr + 26, &zmac, 0);                     // (占位)
    uint32_t sip = 0, dip = 0xFFFFFFFFu;           // 0.0.0.0 -> 255.255.255.255
    k_copy(fr + 26, &sip, 4); k_copy(fr + 30, &dip, 4);
    fr[20+0] = 0; // 清 frag
    uint16_t ipc = cksum(fr + 14, 20);
    fr[24] = (uint8_t)ipc; fr[25] = (uint8_t)(ipc >> 8);
    // UDP 头 8B @34：sport 68, dport 67
    fr[34] = 0; fr[35] = 68; fr[36] = 0; fr[37] = 67;
    fr[38] = 0; fr[39] = (uint8_t)(8 + 240);       // UDP len
    fr[40] = 0; fr[41] = 0;                        // UDP csum=0（IPv4 允许）
    // BOOTP @42：op=1(REQUEST) htype=1 hlen=6 hops=0 xid flags
    uint8_t* b = fr + 42;
    b[0] = 1; b[1] = 1; b[2] = 6; b[3] = 0;
    b[4] = 0x12; b[5] = 0x34; b[6] = 0; b[7] = (uint8_t)msg_type; // xid（用类型区分）
    // ciaddr/yiaddr/siaddr/giaddr = 0
    k_copy(b + 28, g_mac, 6);        // chaddr
    // magic cookie @236
    b[236] = 0x63; b[237] = 0x82; b[238] = 0x53; b[239] = 0x63;
    // option 53 = msg_type；option 255 end
    b[240] = 53; b[241] = 1; b[242] = msg_type;
    b[243] = 255;
    return e1000_send(fr, 14 + 20 + 8 + 244);
}

// ---------------- RX 分发 ----------------
static void rx_icmp_echo_req(const uint8_t* fr, uint32_t len) {
    // IP 头@14，ICMP@34；回 echo reply（type 0）
    if (len < 14 + 20 + 8) return;
    uint32_t dst_ip;
    k_copy(&dst_ip, fr + 26, 4);      // 发送方 IP（IP 头 src）
    static uint8_t r[2048];
    k_copy(r, fr, len);               // 原样回（swap type/重新校验和）
    r[34] = 0;                        // type 0 = reply
    r[24] = 0; r[25] = 0;             // 重算 IP 校验和
    k_copy(r + 26, &g_ip, 4);         // src=我
    uint16_t c = cksum(r + 14, 20);
    r[24] = (uint8_t)c; r[25] = (uint8_t)(c >> 8);
    const uint8_t* dm = arp_resolve(dst_ip);
    if (!dm) return;
    k_copy(r, dm, 6);
    k_copy(r + 6, g_mac, 6);
    e1000_send(r, len);
}

void net_rx_frame(const uint8_t* fr, uint32_t len) {
    if (len < 14) return;
    uint16_t et = (uint16_t)((fr[12] << 8) | fr[13]);
    if (et == 0x0806 && len >= 42) {
        // ARP：学习发送方；若问我 IP 则回 ARP 应答
        uint32_t sip_be; k_copy(&sip_be, fr + 28, 4);
        uint32_t tip_be; k_copy(&tip_be, fr + 38, 4);
        arp_learn(sip_be, fr + 22);
        if (tip_be == g_ip && fr[21] == 1) { // op=1 请求
            static uint8_t r[42];
            for (int i = 0; i < 42; i++) r[i] = fr[i];
            r[21] = 2;                        // reply
            k_copy(r + 32, g_mac, 6);         // sender MAC=我
            k_copy(r + 22, fr + 6, 6);        // 发给请求者
            k_copy(r + 28, &tip_be, 4);       // sender IP=问的 IP
            k_copy(r + 38, &sip_be, 4);       // target = 请求者
            k_copy(r, fr + 6, 6);             // 以太目的=请求者 MAC
            e1000_send(r, 42);
        }
    } else if (et == 0x0800 && len >= 34) {
        if (fr[23] == 1) {                    // ICMP
            if (fr[34] == 8) rx_icmp_echo_req(fr, len);
            else if (fr[34] == 0) {
                // echo reply：登记序号（icmp_ping_once 的 net_poll 循环检查）
                g_ping_seq_seen = (int)((uint32_t)fr[41] | ((uint32_t)fr[40] << 8));
            }
        } else if (fr[23] == 17) {
            // UDP：只处理 DHCP（源 67）
            uint16_t sport = (uint16_t)((fr[34] << 8) | fr[35]);
            if (sport == 67) {
                uint8_t* b = (uint8_t*)(fr + 42);
                if (b[0] == 2 && b[236] == 0x63 && b[237] == 0x82) {
                    uint32_t ip = 0, gw = 0, mask = 0;
                    k_copy(&ip, b + 16, 4);
                    int i = 240;
                    while (i < 300 && b[i] != 255) {
                        if (b[i] == 3) k_copy(&gw, b + i + 2, 4);
                        if (b[i] == 1) k_copy(&mask, b + i + 2, 4);
                        if (b[i+1] == 0) break;
                        i += 2 + b[i+1];
                    }
                    g_ip = ip; g_gw = gw; g_mask = mask;
                    g_dhcp_ok = 1;
                    if (gw) arp_learn(gw, fr + 6);
                }
            }
        }
    }
}

// ---------------- 对外接口 ----------------
void net_poll(void) {
    if (!g_ready) return;
    static uint8_t fr[2048];
    for (int i = 0; i < 8; i++) {
        int len = e1000_recv(fr, sizeof(fr));
        if (len <= 0) break;
        net_rx_frame(fr, (uint32_t)len);
    }
}

int net_ready(void) { return g_ready && g_ip != 0; }
void net_get_mac(uint8_t mac[6]) { k_copy(mac, g_mac, 6); }
uint32_t net_get_ip(void) { return g_ip; }
uint32_t net_get_gateway(void) { return g_gw; }

void net_ip_str(uint32_t ip_be, char* buf, int buflen) {
    int n = 0;
    for (int i = 0; i < 4; i++) {
        uint32_t v = (ip_be >> (i * 8)) & 0xFF;
        char t[4]; int m = 0;
        if (!v) t[m++] = '0';
        while (v) { t[m++] = (char)('0' + v % 10); v /= 10; }
        while (m && n < buflen - 1) buf[n++] = t[--m];
        if (i < 3 && n < buflen - 1) buf[n++] = '.';
    }
    buf[n] = 0;
}

static int icmp_ping_once(uint32_t dst_ip) {
    // ARP
    const uint8_t* dm = arp_resolve(dst_ip);
    if (!dm) {
        // 发 ARP 请求
        static uint8_t ar[42];
        const uint8_t bcast[6] = {0xFF,0xFF,0xFF,0xFF,0xFF,0xFF};
        k_copy(ar, bcast, 6); k_copy(ar + 6, g_mac, 6);
        ar[12] = 0x08; ar[13] = 0x06;
        ar[14] = 0; ar[15] = 1; ar[16] = 0x08; ar[17] = 0;
        ar[18] = 6; ar[19] = 4; ar[20] = 0; ar[21] = 1;
        k_copy(ar + 22, g_mac, 6);
        k_copy(ar + 28, &g_ip, 4);
        k_copy(ar + 38, &dst_ip, 4);
        e1000_send(ar, 42);
        // 轮询等应答
        for (int t = 0; t < 400000; t++) {
            net_poll();
            dm = arp_resolve(dst_ip);
            if (dm) break;
            for (volatile int z = 0; z < 1000; z++) __asm__ volatile("nop");
        }
        if (!dm) return -1;
    }
    // ICMP echo
    static uint8_t fr[98];
    const uint8_t bcast[6] = {0};
    k_copy(fr, dm, 6); k_copy(fr + 6, g_mac, 6);
    fr[12] = 0x08; fr[13] = 0x00;
    fr[14] = 0x45; fr[15] = 0;
    fr[16] = 0; fr[17] = 84;           // 20+64
    fr[18] = 0; fr[19] = 0; fr[20] = 0; fr[21] = 0;
    fr[22] = 64; fr[23] = 1;           // ICMP
    fr[24] = 0; fr[25] = 0;
    k_copy(fr + 26, &g_ip, 4);
    k_copy(fr + 30, &dst_ip, 4);
    uint16_t c = cksum(fr + 14, 20);
    fr[24] = (uint8_t)c; fr[25] = (uint8_t)(c >> 8);
    fr[34] = 8; fr[35] = 0;            // echo request
    fr[36] = 0; fr[37] = 0;
    fr[38] = 0; fr[39] = 1;            // id
    fr[40] = 0; fr[41] = 1;            // seq
    for (int i = 42; i < 98; i++) fr[i] = (uint8_t)('A' + i - 42);
    c = cksum(fr + 34, 64);
    fr[36] = (uint8_t)c; fr[37] = (uint8_t)(c >> 8);
    if (e1000_send(fr, 98) != 0) return -1;
    // 等应答：PIT 的 net_poll 会收帧并置 g_ping_seq_seen——这里轮询标志
    //（避免与 net_poll 双消费）。短自旋 + nop，超时返回 -1。
    g_ping_seq_seen = -1;
    for (int t = 0; t < 300000; t++) {
        if (g_ping_seq_seen == 1) return 0; // seq=1
        for (volatile int z = 0; z < 1000; z++) __asm__ volatile("nop");
    }
    return -1;
}

int net_ping(uint32_t dst_ip_be) { return icmp_ping_once(dst_ip_be); }

void net_ping_cmd(const char* arg) {
    if (!g_ready) { console_puts("ping: no NIC\n"); return; }
    // 解析 a.b.c.d
    int v[4] = {0,0,0,0}, part = 0, any = 0;
    const char* p = arg;
    while (*p) {
        if (*p >= '0' && *p <= '9') { v[part] = v[part]*10 + (*p - '0'); any = 1; }
        else if (*p == '.') { if (++part > 3) break; }
        else break;
        p++;
    }
    if (!any || part != 3 || v[0] > 255 || v[1] > 255 || v[2] > 255 || v[3] > 255) {
        console_puts("usage: ping <a.b.c.d>\n"); return;
    }
    uint32_t dst = mk_ip(v[0], v[1], v[2], v[3]);
    for (int i = 0; i < 3; i++) {
        console_puts("ping seq="); console_put_dec((uint32_t)i); console_puts(" ... ");
        console_flush();
        if (icmp_ping_once(dst) == 0) console_puts("reply OK\n");
        else console_puts("timeout\n");
    }
}

void net_ifconfig_cmd(void) {
    if (!g_ready) { console_puts("ifconfig: no NIC\n"); return; }
    console_puts("eth0: e1000\n");
    console_puts("  mac  ");
    for (int i = 0; i < 6; i++) {
        console_put_hex8(g_mac[i]);
        if (i < 5) console_puts(":");
    }
    console_puts("\n");
    char b[16];
    console_puts("  ip   ");
    if (g_ip) { net_ip_str(g_ip, b, sizeof(b)); console_puts(b); }
    else console_puts("unconfigured");
    console_puts("\n  gw   ");
    if (g_gw) { net_ip_str(g_gw, b, sizeof(b)); console_puts(b); }
    else console_puts("-");
    console_puts("\n  mask ");
    if (g_mask) { net_ip_str(g_mask, b, sizeof(b)); console_puts(b); }
    else console_puts("-");
    console_puts("\n  dhcp ");
    console_puts(g_dhcp_ok ? "assigned" : (g_ip ? "fallback" : "no"));
    console_puts("\n");
}

void net_init(void) {
    pci_dev_t d;
    int found = pci_find_device(0x8086, 0x100E, &d)
             || pci_find_device(0x8086, 0x100F, &d)
             || pci_find_device(0x8086, 0x10D3, &d);
    if (!found) { console_puts("[NET] no e1000 NIC found\n"); return; }
    int is_io = 0;
    uint32_t base = pci_bar_addr(&d, 0, &is_io);
    if (!base || is_io) { console_puts("[NET] BAR0 not MMIO\n"); return; }
    g_mmio = (volatile uint8_t*)pci_map_mmio(base, 0x20000u); // e1000 MMIO 128KB
    if (!g_mmio) { console_puts("[NET] BAR0 map failed\n"); return; }
    wr(0x0000, 0x04000000u); // CTRL.RST
    for (volatile int i = 0; i < 2000000; i++) __asm__ volatile("nop");
    // CTRL.SLU（bit6）：软件链路 up——复位后链路 down，SLU 不置位
    // 则包发不出也收不到（82540EM 手册要求；QEMU 同硬件行为）
    wr(0x0000, rd(0x0000) | 0x40u);
    uint32_t ral = rd(0x5400), rah = rd(0x5404);
    g_mac[0] = (uint8_t)ral; g_mac[1] = (uint8_t)(ral >> 8);
    g_mac[2] = (uint8_t)(ral >> 16); g_mac[3] = (uint8_t)(ral >> 24);
    g_mac[4] = (uint8_t)rah; g_mac[5] = (uint8_t)(rah >> 8);
    e1000_rx_init();
    e1000_tx_init();
    g_ready = 1;
    console_puts("[NET] e1000 ready, MAC ");
    for (int i = 0; i < 6; i++) { console_put_hex8(g_mac[i]); if (i < 5) console_puts(":"); }
    console_puts("\n");
    // 链路状态诊断（STATUS bit9 = LINKUP；SLU 置位后应 up）
    console_puts("[NET] link ");
    console_puts((rd(0x0008) & 0x200u) ? "up" : "DOWN");
    console_puts(" (status ");
    console_puthex32(rd(0x0008));
    console_puts(")\n");
    // DHCP（广播 DISCOVER → 等 OFFER/ACK）
    // DHCP：广播 DISCOVER，轮询 net_poll 等 net_rx_frame 收到应答
    //（OFFER/ACK 均设置 g_ip）；再发 REQUEST 确认租约。失败回退
    // QEMU SLIRP 默认网段 10.0.2.15/24。
    dhcp_xchg(1);
    for (int t = 0; t < 400000 && !g_dhcp_ok; t++) {
        net_poll();
        for (volatile int z = 0; z < 200; z++) __asm__ volatile("nop");
    }
    if (g_dhcp_ok) {
        dhcp_xchg(3); // REQUEST 确认（真实路由器需要；SLIRP 宽容）
        char b[16]; net_ip_str(g_ip, b, sizeof(b));
        console_puts("[NET] DHCP assigned ");
        console_puts(b);
        console_puts("\n");
    } else {
        g_ip = mk_ip(10,0,2,15); g_gw = mk_ip(10,0,2,2); g_mask = mk_ip(255,255,255,0);
        console_puts("[NET] DHCP timeout, fallback 10.0.2.15/24\n");
    }
}
