#include "shell.h"
#include "version.h"
#include "input.h"
#include "console.h"
#include "permission.h"
#include "vfs.h"
#include "heap.h"
#include "pmm.h"
#include "idt.h"
#include "syscall.h"
#include "user.h"
#include "proc.h"
#include "persist.h"
#include "ata.h"
#include "devfs.h"   // v0.6.17：srn 导航目录命令
#include "install.h" // v0.6.25：多通道安装
#include "gui.h"     // v0.6.26：图形桌面
#include "pci.h"     // v0.6.21：lspci
#include "types.h"

// 交互式 Shell（串口）。所有权限判断走内核全局权限状态与 VFS 属主模型。

#define LINE_MAX 256   // 行缓冲（v0.5.1 曾为 128：127 字符处静默截断，实测回归）
#define ARG_MAX 96

static int streq_i(const char* a, const char* b) {
    while (*a && *b) {
        char ca = *a, cb = *b;
        if (ca >= 'A' && ca <= 'Z') ca += 32;
        if (cb >= 'A' && cb <= 'Z') cb += 32;
        if (ca != cb) return 0;
        a++; b++;
    }
    return *a == *b;
}

static int streq(const char* a, const char* b) { while (*a && *b) { if (*a != *b) return 0; a++; b++; } return *a == *b; }
static int klen(const char* s) { int n = 0; while (s[n]) n++; return n; }
static int k_memcmp(const char* a, const char* b, uint32_t n) {
    for (uint32_t i = 0; i < n; i++) if (a[i] != b[i]) return (uint8_t)a[i] - (uint8_t)b[i];
    return 0;
}

// 去掉首尾空格，返回新起点（原串被右侧截断）
static char* trim(char* s) {
    while (*s == ' ') s++;
    int n = klen(s);
    while (n > 0 && (s[n-1] == ' ' || s[n-1] == '\t')) s[--n] = '\0';
    return s;
}

// 打印当前权限等级的 capability 列表
static void print_capabilities(void) {
    static const struct { uint32_t bit; const char* name; } caps[] = {
        { CAP_CAMERA, "camera" }, { CAP_MIC, "mic" }, { CAP_LOCATION, "location" },
        { CAP_FILESYSTEM, "fs" }, { CAP_NETWORK, "net" }, { CAP_USB, "usb" },
        { CAP_KERNEL_HOTSWAP, "hotswap" },
    };
    console_puts("Capabilities: ");
    int printed = 0;
    for (int i = 0; i < (int)(sizeof(caps)/sizeof(caps[0])); i++) {
        if (perm_has_cap(caps[i].bit)) {
            if (printed++) console_puts(", ");
            console_puts(caps[i].name);
        }
    }
    if (!printed) console_puts("(none)");
    console_puts("\n");
}

// 把字符串切分成命令与参数（就地修改）
static void split_cmd(char* line, char** cmd, char** args) {
    *cmd = line;
    char* p = line;
    while (*p && *p != ' ') p++;
    if (*p) { *p = '\0'; p++; while (*p == ' ') p++; }
    *args = p;
}

// 把权限类拒绝写入审计日志
static void audit_denied(const char* op, const char* path) {
    char rec[96];
    int p = 0;
    const char* pre = "[AUDIT] DENIED ";
    const char* s = pre;
    while (*s && p < 90) rec[p++] = *s++;
    s = op;
    while (*s && p < 90) rec[p++] = *s++;
    if (p < 90) rec[p++] = ' ';
    s = path;
    while (*s && p < 90) rec[p++] = *s++;
    s = " by ";
    while (*s && p < 90) rec[p++] = *s++;
    s = perm_level_name(perm_get_level());
    while (*s && p < 90) rec[p++] = *s++;
    rec[p] = '\0';
    perm_audit_log(rec);
}

// 按 VFS 返回码输出精确错误；权限类拒绝同时写审计
static void fs_error(const char* cmd, int rc, const char* path) {
    switch (rc) {
    case VFS_EEXIST:
        console_puts(cmd); console_puts(": already exists\n"); break;
    case VFS_ENOCAP:
        console_puts(cmd); console_puts(": permission denied (no filesystem capability)\n");
        audit_denied(cmd, path); break;
    case VFS_EOWNER:
        console_puts(cmd); console_puts(": permission denied (level below owner)\n");
        audit_denied(cmd, path); break;
    case VFS_ENOMEM:
        console_puts(cmd); console_puts(": out of kernel memory\n"); break;
    default:
        console_puts(cmd); console_puts(": bad path or wrong type\n"); break;
    }
}

static void cmd_echo(char* args) {
    // POSIX echo 语义（bash 同款）：'>' 位置无关的 token，
    //   echo hello > f world  →  f = "hello world"
    //   echo > f text         →  f = "text"（边缘语法同样正确）
    // 覆盖(>)与追加(>>)时文本尾自动补 '\n'。
    // v0.6.3:text 上限 112→252(v0.6.2 的 111 截断无提示,实测回归);
    // 收集时超限置 truncated 标志,统一响铃+提示(旧提示位置在收集前,永不触发)。
    char text[252];
    int truncated = 0;
    int tl = 0;
    int redirect = 0; // 0 无 1 覆盖 2 追加
    char* fptr = 0;

    char* p = args;
    while (*p) {
        while (*p == ' ') p++;
        if (!*p) break;
        if (*p == '>') {
            if (*(p + 1) == '>') { redirect = 2; p += 2; }
            else { redirect = 1; p += 1; }
            while (*p == ' ') p++;
            fptr = p;                       // 文件名 = '>' 后的一个 token
            while (*p && *p != ' ') p++;
            if (*p) { *p = '\0'; p++; }     // 截断文件名，继续收集后续文本 token
        } else {
            char* tok = p;
            // '>' 是分隔符：紧贴形式 echo a>b 也能正确切开（bash 同款）。
            // token 长度用指针差计算——停在 '>' 上时**不写字节**，
            //（v0.6.1 在此把 '>' 写成 '\0' 吞掉，导致 text 混入 ">b"）
            while (*p && *p != ' ' && *p != '>') p++;
            int len = (int)(p - tok);
            if (*p == ' ') { *p = '\0'; p++; }
            if (len && tl < (int)sizeof(text) - 1) {
                if (tl) text[tl++] = ' ';
                int copied = 0;
                for (; copied < len && tl < (int)sizeof(text) - 1; copied++) text[tl++] = tok[copied];
                if (copied < len) truncated = 1; // token 未装完
            } else if (len) {
                truncated = 1; // 整个 token 都放不下了
            }
        }
    }
    text[tl] = '\0';

    if (truncated) {
        console_putc('\a');
        console_puts("[echo: text truncated at 251 chars]\n");
    }

    if (!redirect) {
        console_puts(text);
        console_puts("\n");
        return;
    }
    if (!fptr || !*fptr) { console_puts("echo: missing target file\n"); return; }
    if (klen(fptr) >= VFS_MAX_NAME) { console_puts("echo: filename too long (max 31)\n"); return; }
    if (perm_get_level() < PERM_USER) {
        console_puts("echo: permission denied (Restricted has no fs capability)\n");
        audit_denied("echo", fptr);
        return;
    }

    // POSIX echo 语义：输出自带换行，写文件时文本尾自动补 '\n'
    char line[256]; // text[252] + '\n' + 余量
    int wl = tl;
    if (wl > (int)sizeof(line) - 2) wl = (int)sizeof(line) - 2;
    for (int i = 0; i < wl; i++) line[i] = text[i];
    line[wl++] = '\n';

    fs_node_t* f = vfs_resolve(fptr);
    if (!f) {
        int rc = vfs_create(fptr, VFS_FILE, &f);
        if (rc != VFS_OK) { fs_error("echo", rc, fptr); return; }
    }
    int r = (redirect == 2) ? vfs_append(f, line, (uint32_t)wl)
                            : vfs_write(f, line, (uint32_t)wl);
    if (r != VFS_OK) { fs_error("echo", r, fptr); return; }
    console_puts(redirect == 2 ? "Appended " : "Wrote ");
    console_put_dec((uint32_t)wl);
    console_puts(" bytes -> ");
    console_puts(fptr);
    console_puts("\n");
}

void shell_run(void) {
    char buf[LINE_MAX];
    uint32_t len = 0;

    console_puts("WLHIOS shell ready. Type 'help'.\n");

    while (1) {
        console_flush(); // 提示符兜底排空：任何大输出路径的残留在这里强制落地
        console_puts("wlhios:");
        char pbuf[128];
        vfs_get_cwd_path(pbuf, sizeof(pbuf));
        console_puts(pbuf);
        console_puts("> ");

        len = 0;
        while (1) {
            // v0.6.23：仅 Linux 程序阻塞于 read(0) 时输入独占；
            // 计算型/spin 程序仍由 shell 接受命令（抢占+kill 不回归）。
            extern int user_is_lnxabi(void);
            extern int lnxabi_stdin_waiting(void);
            if (proc_user_active() && user_is_lnxabi() && lnxabi_stdin_waiting()) {
                proc_resume_preempted();
                __asm__ volatile("hlt");
                continue;
            }
            // v0.6.20：去掉 console_poll_input——它把 shell 上下文拉到的
            // 字节也 input_push，与 IRQ4 构成双生产者竞态（丢字符/丢行
            // 边界的统一根因）。input_getchar 已含 cli 窗口内直拉 +
            // 紧急恢复，单生产者模型下不再需要 poll。
            char c = input_getchar();
            if (c == 0) {
                // v0.6.19 抢占调度：空闲即让出 CPU 给被抢占的 user 任务
                //（时间片轮转的另一半——任务1 每 100ms 获得 CPU，
                //  shell 每 100ms 获得一次输入检查机会）
                proc_resume_preempted();
                __asm__ volatile("hlt");
                continue;
            }

            if (c == '\n' || c == '\r') {
                console_putc('\n');
                buf[len] = '\0';
                break;
            } else if (c == '\b' || c == 0x7F) {
                if (len > 0) { len--; console_puts("\b \b"); }
            } else if (c == '\t') {
                // Tab 进入行缓冲（RAMFS 保留原字节）；回显交由输出层对齐
                if (len < sizeof(buf) - 1) { buf[len++] = '\t'; console_putc('\t'); }
                else console_putc('\a'); // 满了响铃提示，不再静默丢
            } else if (c >= ' ' && c <= '~') {
                if (len < sizeof(buf) - 1) { buf[len++] = c; console_putc(c); }
                else console_putc('\a'); // v0.5.1 的 127 截断是静默的，加可见提示
            }
        }

        char* line = trim(buf);
        if (!*line) continue;

        char* cmd; char* args;
        split_cmd(line, &cmd, &args);

        // ---------- 基础 ----------
        if (streq(cmd, "help")) {
            console_puts("Commands:\n");
            console_puts("  help | ver | whoami | clear | uptime | meminfo | audit\n");
            console_puts("  serialstat                          # UART output stats\n");
            console_puts("  mouse                               # PS/2 mouse status\n");
            console_puts("  rtc                                 # CMOS RTC clock\n");
            console_puts("  ls [path] | cd <path> | pwd | mkdir <path> | touch <path>\n");
            console_puts("  echo <text> [> file | >> file] | cat <file> | rm <path>\n");
            console_puts("  ln <target> <linkname>              # create symlink (v0.6.17)\n");
            console_puts("  srn                                 # refresh navigator dirs\n");
            console_puts("  perm <restricted|user|admin|root>   # demo level switch\n");
            console_puts("  input <serial|keyboard|both>        # input source\n");
            console_puts("  user [name]                         # Ring3 ELF / Linux app (lnx)\n");
            console_puts("  kill                                # terminate user program\n");
            console_puts("  gui                                 # flat desktop (Enter/Esc)\n");
            console_puts("  installmnt [name]                   # install .elf from FAT32 /mnt (Admin+)\n");
            console_puts("  installb <name> <bytes>             # install via serial base64 (Admin+)\n");
            console_puts("  ps                                  # process table\n");
            console_puts("  ata                                 # ATA/ATAPI devices\n");
            console_puts("  (ata 暂停)\n");
            console_puts("  atawrite <lba> <text>               # write+verify (lba>=1000)\n");
            console_puts("  (hidden commands exist)\n");
        }
        else if (streq(cmd, "ver")) {
            console_puts("WinLindroidHammeriOS " WLH_VERSION " built " __DATE__ " " __TIME__ "\n");
        }
        else if (streq(cmd, "whoami")) {
            console_puts("Current level: ");
            console_puts(perm_level_name(perm_get_level()));
            console_puts("\n");
            print_capabilities();
        }
        else if (streq(cmd, "clear")) console_clear();
        else if (streq(cmd, "pwd")) {
            char pbuf[128];
            vfs_get_cwd_path(pbuf, sizeof(pbuf));
            console_puts(pbuf);
            console_puts("\n");
        }
        else if (streq(cmd, "uptime")) {
            console_put_dec(timer_get_seconds());
            console_puts(" seconds (");
            console_put_dec(timer_get_ticks());
            console_puts(" ticks)\n");
        }
        else if (streq(cmd, "meminfo")) {
            console_puts("PMM total: "); console_put_dec(pmm_get_total_memory() / 1024); console_puts(" MB\n");
            console_puts("PMM free : "); console_put_dec(pmm_get_free_memory() / 1024); console_puts(" MB\n");
            console_puts("PMM used pages: "); console_put_dec(pmm_get_used_pages()); console_puts("\n");
            uint32_t fb, largest, used;
            heap_stats(&fb, &largest, &used);
            console_puts("Heap pages: "); console_put_dec(heap_pages_used()); console_puts("\n");
            console_puts("Heap free blocks: "); console_put_dec(fb);
            console_puts(", largest: "); console_put_dec(largest);
            console_puts(" bytes, allocated: "); console_put_dec(used);
            console_puts(" bytes\n");
        }
        else if (streq(cmd, "audit")) {
            console_puts("Permission audit log (newest last):\n");
            perm_audit_dump();
        }
        else if (streq(cmd, "rtc")) {
            // v0.6.33：CMOS RTC 时钟读取（GUI 顶栏时钟同一数据源）
            extern int rtc_read(uint8_t*, uint8_t*, uint8_t*);
            uint8_t hh = 0, mm = 0, ss = 0;
            if (rtc_read(&hh, &mm, &ss) == 0) {
                console_puts("rtc: ");
                console_put_dec(hh); console_puts(":");
                console_put_dec(mm); console_puts(":");
                console_put_dec(ss); console_puts("\n");
            } else console_puts("rtc: unavailable\n");
        }
        else if (streq(cmd, "mouse")) {
            // v0.6.33：PS/2 鼠标状态诊断
            extern int mouse_ready(void); extern int mouse_x(void); extern int mouse_y(void);
            extern volatile unsigned int mouse_irq_count; extern volatile unsigned int mouse_pkt_count;
            console_puts("mouse ready="); console_put_dec((uint32_t)mouse_ready());
            console_puts(" x="); console_put_dec((uint32_t)mouse_x());
            console_puts(" y="); console_put_dec((uint32_t)mouse_y());
            console_puts(" irq="); console_put_dec(mouse_irq_count);
            console_puts(" pkts="); console_put_dec(mouse_pkt_count);
            console_puts("\n");
        }
        else if (streq(cmd, "serialstat")) {
            // 串口输出诊断：排空状态与 hlt 使用情况（停摆抓现行用）
            uint32_t tx, waits, hlts;
            console_get_stats(&tx, &waits, &hlts);
            console_puts("UART stats: tx=");
            console_put_dec(tx);
            console_puts(" wait_events=");
            console_put_dec(waits);
            console_puts(" hlts=");
            console_put_dec(hlts);
            console_puts(" serial_irq=");
            { extern uint32_t serial_irq_count(void); console_put_dec(serial_irq_count()); }
            console_puts(" rx=");
            { extern uint32_t serial_rx_count(void); console_put_dec(serial_rx_count()); }
            console_puts(" oe=");
            console_put_dec(serial_oe_count());
            console_puts(" input_drops=");
            console_put_dec(input_get_drops());
            // v0.6.30：键盘 0xE0 扩展键诊断计数
            { extern volatile unsigned int kbd_ext_events; extern volatile unsigned int kbd_ext_mapped; extern volatile unsigned int kbd_last_scancode;
              console_puts(" kbd_ext=");
              console_put_dec(kbd_ext_events);
              console_puts(" kbd_map=");
              console_put_dec(kbd_ext_mapped);
              console_puts(" kbd_sc=0x");
              console_puthex32(kbd_last_scancode);
              { extern volatile unsigned int kbd_hist[8]; extern volatile int kbd_hist_pos;
                console_puts(" hist=");
                for (int hi = 0; hi < 8; hi++) {
                  int idx = (kbd_hist_pos + hi) & 7;
                  console_puthex32(kbd_hist[idx]);
                  console_putc(hi == 7 ? '\n' : ' ');
                } } }
            console_puts("\n");
        }

        // ---------- 文件系统 ----------
        else if (streq(cmd, "ls")) vfs_list(args);
        else if (streq(cmd, "cd")) {
            if (!*args) { console_puts("usage: cd <path>\n"); }
            else if (vfs_set_cwd(args) != 0) console_puts("cd: path not found or not a directory\n");
        }
        else if (streq(cmd, "mkdir")) {
            if (!*args) console_puts("usage: mkdir <path>\n");
            else if (klen(args) >= VFS_MAX_NAME * 2) console_puts("mkdir: path too long\n");
            else {
                int rc = vfs_create(args, VFS_DIR, 0);
                if (rc == VFS_OK) console_puts("Directory created.\n");
                else fs_error("mkdir", rc, args);
            }
        }
        else if (streq(cmd, "touch")) {
            if (!*args) console_puts("usage: touch <path>\n");
            else if (klen(args) >= VFS_MAX_NAME * 2) console_puts("touch: path too long\n");
            else {
                int rc = vfs_create(args, VFS_FILE, 0);
                if (rc == VFS_OK) console_puts("File created.\n");
                else fs_error("touch", rc, args);
            }
        }
        else if (streq(cmd, "cat")) {
            if (!*args) { console_puts("usage: cat <file>\n"); continue; }
            fs_node_t* f = vfs_resolve(args);
            // v0.6.17：设备节点（/dev/sdX）也可读——路径中的符号链接
            // 已由 vfs_resolve 自动展开（cat srn/sda = cat /dev/sda）
            if (!f || (f->flags != VFS_FILE && f->flags != VFS_DEV))
                { console_puts("cat: file not found\n"); continue; }
            if (f->size == 0) { console_puts("(empty file)\n"); continue; }
            // 分块循环读取，支持大文件与二进制内容（不受 '\0' 截断）。
            // 每块输出后强制排空 UART：内容立即离开内核，
            // 且 hlt 等待给模拟器前端消费 chardev 的机会。
            char chunk[129];
            uint32_t off = 0;
            while (1) {
                int got = vfs_read_at(f, off, chunk, sizeof(chunk));
                if (got < 0) { console_puts("cat: read error\n"); break; }
                if (got == 0) break;
                for (int i = 0; i < got; i++) console_putc(chunk[i]); // 按长度输出
                console_flush();
                off += (uint32_t)got;
                if ((uint32_t)got < sizeof(chunk) - 1) break;
            }
            console_puts("\n");
        }
        else if (streq(cmd, "rm")) {
            if (!*args) console_puts("usage: rm <path>\n");
            else {
                int rc = vfs_delete(args);
                if (rc == VFS_OK) console_puts("Removed.\n");
                else fs_error("rm", rc, args);
            }
        }
        else if (streq(cmd, "echo")) cmd_echo(args);

        // ---------- 用户态演示 ----------
        else if (streq(cmd, "user")) {
            // user [hello|echo]：登记进程并进入 Ring3（跑完回 shell）
            proc_spawn_user(args);
        }
        else if (streq(cmd, "persist")) {
            // persist save|load|status|wipe：RAMFS 持久化到 ATA 磁盘(P3)
            if (!*args) console_puts("usage: persist save|load|status|wipe\n");
            else if (streq(args, "save")) { int r = persist_save(); if (r >= 0) { /* saved */ } }
            else if (streq(args, "load")) {
                int r = persist_load();
                if (r == -2) console_puts("[PERSIST] no signature on disk\n");
                else if (r < 0) { console_puts("[PERSIST] load failed code="); console_put_dec((uint32_t)(-r)); console_puts("\n"); }
            }
            else if (streq(args, "status")) persist_status();
            else if (streq(args, "wipe")) persist_wipe();
            else console_puts("persist: unknown subcommand\n");
        }
        else if (streq(cmd, "srn")) {
            // v0.6.17：刷新 srn 导航目录（重建设备链接）并列出内容
            devfs_srn_cmd();
        }
        else if (streq(cmd, "lspci")) {
            // v0.6.21：PCI 设备列表（真机/QEMU 通用）
            int n = 0;
            for (int i = 0; i < 16; i++) if (pci_get(i)) n = i + 1;
            console_puts("PCI devices: ");
            console_put_dec((uint32_t)n);
            console_puts("\n");
            for (int i = 0; i < n; i++) {
                const pci_dev_t* d = pci_get(i);
                console_put_dec((uint32_t)d->bus); console_puts(":");
                console_put_hex8(d->dev); console_puts(".");
                console_put_dec((uint32_t)d->fn);
                console_puts("  class ");
                console_put_hex8(d->class_code); console_put_hex8(d->subclass);
                console_puts("  vendor "); console_put_hex8(d->vendor_id >> 8);
                console_put_hex8(d->vendor_id & 0xFF);
                console_puts(" device "); console_put_hex8(d->device_id >> 8);
                console_put_hex8(d->device_id & 0xFF);
                console_puts("\n");
            }
        }
        else if (streq(cmd, "ifconfig")) {
            extern void net_ifconfig_cmd(void);
            net_ifconfig_cmd();
        }
        else if (streq(cmd, "ping")) {
            extern void net_ping_cmd(const char*);
            net_ping_cmd(args);
        }
        else if (streq(cmd, "mount")) {
            extern void fat_mount_cmd(void);
            fat_mount_cmd();
        }
        else if (streq(cmd, "gui")) {
            // v0.6.26 图形桌面（现代扁平化）：Esc 退回字符 shell
            gui_run();
        }
        else if (streq(cmd, "installmnt")) {
            // v0.6.25：从 FAT32 外部存储安装（/mnt → /bin），Admin+
            if (perm_get_level() < PERM_ADMIN) {
                console_puts("installmnt: requires Admin or above\n");
                audit_denied("installmnt", args);
                continue;
            }
            extern int install_from_mnt(const char*);
            int n = install_from_mnt(args);
            if (n < 0) console_puts("installmnt: failed (mount a FAT32 disk first: needs a disk with FAT volume)\n");
        }
        else if (streq(cmd, "installb")) {
            // v0.6.25：串口 base64 安装 installb <name> <total_bytes>
            // 协议：内核回 READY，发送方逐行发 base64（每行<=4000 字符），
            // 内核每 3KB 回 ACK <got>/<total>，收满回 INSTALLED。
            if (perm_get_level() < PERM_ADMIN) {
                console_puts("installb: requires Admin or above\n");
                audit_denied("installb", args);
                continue;
            }
            char* sp = args;
            while (*sp && *sp != ' ') sp++;
            if (!*sp) { console_puts("usage: installb <name> <total_bytes>\n"); continue; }
            *sp = '\0'; sp++;
            while (*sp == ' ') sp++;
            uint32_t total = 0; int ok = *sp != 0;
            while (*sp) { if (*sp < '0' || *sp > '9') { ok = 0; break; } total = total * 10 + (uint32_t)(*sp - '0'); sp++; }
            if (!ok || total == 0 || total > 8u * 1024u * 1024u) {
                console_puts("installb: bad size (1..8388608)\n"); continue;
            }
            if (klen(args) >= VFS_MAX_NAME) { console_puts("installb: name too long\n"); continue; }
            char path[96];
            int p = 0;
            const char* pre = "/bin/";
            while (*pre) path[p++] = *pre++;
            for (int k = 0; args[k] && p < 94; k++) path[p++] = args[k];
            path[p] = 0;
            extern int installb_receive(void*, uint32_t, char[], int);
            uint32_t saved = perm_get_level();
            perm_set_level(PERM_SUPERROOT);
            fs_node_t* dst = 0;
            if (vfs_resolve_link(path)) vfs_delete(path);
            int rc = vfs_create(path, VFS_FILE, &dst);
            if (rc == VFS_OK && dst) dst->owner = saved;   // v0.6.25 N1
            if (rc != VFS_OK || !dst) {
                perm_set_level(saved);
                console_puts("installb: cannot create "); console_puts(path); console_puts("\n");
                continue;
            }
            console_puts("READY "); console_put_dec(total); console_puts("\n");
            char linebuf[4096];
            int rr = installb_receive(dst, total, linebuf, (int)sizeof(linebuf));
            perm_set_level(saved);
            if (rr == 0) { console_puts("INSTALLED "); console_puts(path); console_puts("\n"); }
            else console_puts("INSTALLED-ERROR\n");
        }
        else if (streq(cmd, "kill")) {
            // v0.6.19：终止当前 user 任务（抢占调度配套）
            if (proc_kill_user()) {
                console_puts("[PROC] user program killed\n");
            } else {
                console_puts("kill: no user program running\n");
            }
        }
        else if (streq(cmd, "ln")) {
            // v0.6.17：ln <target> <linkname>——创建符号链接
            //（User+；目标经链接访问时由 VFS 自动展开）
            if (!*args) { console_puts("usage: ln <target> <linkname>\n"); continue; }
            char* sp = args;
            while (*sp && *sp != ' ') sp++;
            if (!*sp) { console_puts("usage: ln <target> <linkname>\n"); continue; }
            *sp = '\0'; sp++;
            while (*sp == ' ') sp++;
            if (!*sp) { console_puts("usage: ln <target> <linkname>\n"); continue; }
            if (perm_get_level() < PERM_USER) {
                console_puts("ln: permission denied (Restricted has no fs capability)\n");
                audit_denied("ln", sp);
                continue;
            }
            if (klen(sp) >= VFS_MAX_NAME) { console_puts("ln: link name too long (max 31)\n"); continue; }
            int rc = vfs_symlink(args, sp);
            if (rc != VFS_OK) { fs_error("ln", rc, sp); continue; }
            console_puts("Created link ");
            console_puts(sp);
            console_puts(" -> ");
            console_puts(args);
            console_puts("\n");
        }
        else if (streq(cmd, "ps")) {
            proc_list();
        }
        else if (streq(cmd, "ata")) {
            ata_scan();
        }
        else if (streq(cmd, "ataread")) {
            // ataread <lba>：hexdump 一个扇区前 16 行
            if (!*args) { console_puts("usage: ataread <lba>\n"); }
            else {
                uint32_t lba = 0; const char* s = args;
                int ok = *s != 0;
                while (*s) { if (*s < '0' || *s > '9') { ok = 0; break; } lba = lba * 10 + (*s - '0'); s++; }
                if (ok) ata_dump_lba(lba);
                else console_puts("ataread: bad lba number\n");
            }
        }
        else if (streq(cmd, "atawrite")) {
            // atawrite <lba> <text>：写扇区 + 读回验证（避开 MBR 建议用 lba>=1000）
            // 解析:args = "<lba> <text>",text 可含空格
            char* sp = args;
            while (*sp && *sp != ' ') sp++;
            if (!*sp) { console_puts("usage: atawrite <lba> <text>\n"); }
            else {
                *sp = '\0';
                char* text = sp + 1;
                uint32_t lba = 0; const char* s = args;
                int ok = *s != 0;
                while (*s) { if (*s < '0' || *s > '9') { ok = 0; break; } lba = lba * 10 + (*s - '0'); s++; }
                if (!ok || lba == 0) { console_puts("atawrite: bad lba (lba 0 is MBR, refused)\n"); }
                else if (lba < 1000) { console_puts("atawrite: use lba >= 1000 (protect partition area)\n"); }
                else if (!*text) { console_puts("atawrite: empty text\n"); }
                else {
                    uint16_t* wbuf = (uint16_t*)kmalloc(512);
                    uint16_t* rbuf = (uint16_t*)kmalloc(512);
                    if (!wbuf || !rbuf) {
                        console_puts("atawrite: out of memory\n");
                        if (wbuf) kfree(wbuf);
                        if (rbuf) kfree(rbuf);
                    } else {
                        char* bytes = (char*)wbuf;
                        int tlen = klen(text);
                        if (tlen > 511) tlen = 511;
                        for (int i = 0; i < 512; i++) bytes[i] = 0;
                        for (int i = 0; i < tlen; i++) bytes[i] = text[i];
                        int wr = ata_write_lba(lba, wbuf);
                        if (wr != 0) { console_puts("atawrite: write error\n"); }
                        else {
                            int rd = ata_read_lba(lba, rbuf);
                            if (rd != 0 || k_memcmp((const char*)rbuf, bytes, tlen) != 0) {
                                console_puts("atawrite: VERIFY MISMATCH\n");
                            } else {
                                console_puts("atawrite: wrote+verified ");
                                console_put_dec((uint32_t)tlen);
                                console_puts(" bytes at LBA ");
                                console_put_dec(lba);
                                console_puts("\n");
                            }
                        }
                        kfree(wbuf);
                        kfree(rbuf);
                    }
                }
            }
        }

        // ---------- 权限演示 ----------
        else if (streq(cmd, "input")) {
            // 语法: input <serial|keyboard|both>  切换输入源，避免双份字符。
            // 注意：keyboard 模式下串口仅保留"按回车恢复"的紧急通道。
            if (streq(args, "serial")) { input_set_source(INPUT_SRC_SERIAL); console_puts("Input source: serial only.\n"); }
            else if (streq(args, "keyboard")) { input_set_source(INPUT_SRC_KEYBOARD); console_puts("Input source: PS/2 keyboard only. (Serial emergency channel active: press Enter on serial to switch back to both)\n"); }
            else if (streq(args, "both")) { input_set_source(INPUT_SRC_BOTH); console_puts("Input source: serial + keyboard.\n"); }
            else console_puts("usage: input <serial|keyboard|both>  (keyboard mode: serial Enter restores both)\n");
        }
        else if (streq(cmd, "perm")) {
            // 语法: perm <restricted|user|admin|root>
            perm_level_t target;
            if (streq(args, "restricted")) target = PERM_RESTRICTED;
            else if (streq(args, "user")) target = PERM_USER;
            else if (streq(args, "admin")) target = PERM_ADMIN;
            else if (streq(args, "root")) target = PERM_ROOT;
            else { console_puts("usage: perm <restricted|user|admin|root>\n"); continue; }
            if (target == PERM_SUPERROOT) { console_puts("perm: SuperRoot only via unlock-superroot.\n"); continue; }
            perm_set_level(target);
            console_puts("Level switched to: ");
            console_puts(perm_level_name(perm_get_level()));
            console_puts("\n");
        }
        else if (streq(cmd, "unlock-superroot")) {
            if (!*args) { console_puts("usage: unlock-superroot <passcode>\n"); continue; }
            if (perm_unlock_superroot(args) == 0) {
                console_puts("[SYSTEM] SuperRoot unlocked (passcode accepted). Hotswap policy:\n");
                console_puts(perm_hotswap_policy_text());
                console_puts("\n");
            } else {
                console_puts("[ERROR] Bad passcode. Attempt recorded in audit log.\n");
            }
        }
        else if (streq(cmd, "enter-restricted")) {
            // 降权无门槛：任何等级都可以进入 Restricted 沙盒
            perm_set_level(PERM_RESTRICTED);
            console_puts("Now in Restricted sandbox mode (capabilities: none, file writes blocked).\n");
        }

        else console_puts("Unknown command. Type 'help'.\n");
    }
}
