#include "shell.h"
#include "input.h"
#include "console.h"
#include "permission.h"
#include "vfs.h"
#include "heap.h"
#include "pmm.h"
#include "idt.h"
#include "syscall.h"
#include "types.h"

// 交互式 Shell（串口）。所有权限判断走内核全局权限状态与 VFS 属主模型。

#define LINE_MAX 128
#define ARG_MAX 96

static int streq(const char* a, const char* b) { while (*a && *b) { if (*a != *b) return 0; a++; b++; } return *a == *b; }
static int klen(const char* s) { int n = 0; while (s[n]) n++; return n; }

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

static void cmd_echo(char* args) {
    // 语法: echo <text>            打印
    //       echo <text> > file     写入(覆盖)
    //       echo <text> >> file    追加
    int redirect = 0; // 0 无 1 覆盖 2 追加
    char* fptr = 0;
    for (char* p = args; *p; p++) {
        if (*p == '>') {
            if (*(p+1) == '>') { redirect = 2; *p = '\0'; fptr = p + 2; }
            else { redirect = 1; *p = '\0'; fptr = p + 1; }
            break;
        }
    }
    char* text = trim(args);

    if (!redirect) {
        console_puts(text);
        console_puts("\n");
        return;
    }
    fptr = trim(fptr);
    if (!*fptr) { console_puts("echo: missing target file\n"); return; }
    if (perm_get_level() < PERM_USER) { console_puts("echo: Permission denied\n"); return; }

    fs_node_t* f = vfs_resolve(fptr);
    if (!f) {
        f = vfs_create(fptr, VFS_FILE);
        if (!f) { console_puts("echo: cannot create file (permission or bad path)\n"); return; }
    }
    int r = (redirect == 2) ? vfs_append(f, text, klen(text))
                            : vfs_write(f, text, klen(text));
    if (r != 0) { console_puts("echo: Permission denied\n"); return; }
    console_puts(redirect == 2 ? "Appended " : "Wrote ");
    console_put_dec((redirect == 2) ? (uint32_t)klen(text) : f->size);
    console_puts(" bytes -> ");
    console_puts(fptr);
    console_puts("\n");
}

void shell_run(void) {
    char buf[LINE_MAX];
    uint32_t len = 0;

    console_puts("WLHIOS shell ready. Type 'help'.\n");

    while (1) {
        console_puts("wlhios:");
        char pbuf[128];
        vfs_get_cwd_path(pbuf, sizeof(pbuf));
        console_puts(pbuf);
        console_puts("> ");

        len = 0;
        while (1) {
            console_poll_input();       // 串口输入轮询 -> 输入环形缓冲
            char c = input_getchar();
            if (c == 0) { __asm__ volatile("hlt"); continue; }

            if (c == '\n' || c == '\r') {
                console_putc('\n');
                buf[len] = '\0';
                break;
            } else if (c == '\b' || c == 0x7F) {
                if (len > 0) { len--; console_puts("\b \b"); }
            } else if (c >= ' ' && c <= '~') {
                if (len < sizeof(buf) - 1) { buf[len++] = c; console_putc(c); }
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
            console_puts("  ls [path] | cd <path> | pwd | mkdir <path> | touch <path>\n");
            console_puts("  echo <text> [> file | >> file] | cat <file> | rm <path>\n");
            console_puts("  perm <restricted|user|admin|root>   # demo level switch\n");
            console_puts("  input <serial|keyboard|both>        # input source\n");
            console_puts("  (hidden commands exist)\n");
        }
        else if (streq(cmd, "ver")) {
            console_puts("WinLindroidHammeriOS v0.3.1-beta (P2) built " __DATE__ " " __TIME__ "\n");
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
            console_puts("Heap pages: "); console_put_dec(heap_pages_used()); console_puts("\n");
        }
        else if (streq(cmd, "audit")) {
            console_puts("Permission audit log (newest last):\n");
            perm_audit_dump();
        }

        // ---------- 文件系统 ----------
        else if (streq(cmd, "ls")) vfs_list(args);
        else if (streq(cmd, "cd")) {
            if (!*args) { console_puts("usage: cd <path>\n"); }
            else if (vfs_set_cwd(args) != 0) console_puts("cd: path not found or not a directory\n");
        }
        else if (streq(cmd, "mkdir")) {
            if (!*args) console_puts("usage: mkdir <path>\n");
            else if (vfs_create(args, VFS_DIR)) console_puts("Directory created.\n");
            else console_puts("mkdir: failed (exists, bad path or permission denied)\n");
        }
        else if (streq(cmd, "touch")) {
            if (!*args) console_puts("usage: touch <path>\n");
            else if (vfs_create(args, VFS_FILE)) console_puts("File created.\n");
            else console_puts("touch: failed (exists, bad path or permission denied)\n");
        }
        else if (streq(cmd, "cat")) {
            if (!*args) { console_puts("usage: cat <file>\n"); continue; }
            fs_node_t* f = vfs_resolve(args);
            if (!f || f->flags != VFS_FILE) { console_puts("cat: file not found\n"); continue; }
            if (f->size == 0) { console_puts("(empty file)\n"); continue; }
            // 分块循环读取，支持大文件（受堆容量限制）
            char chunk[129];
            uint32_t off = 0;
            while (1) {
                int got = vfs_read_at(f, off, chunk, sizeof(chunk));
                if (got < 0) { console_puts("cat: read error\n"); break; }
                if (got == 0) break;
                console_puts(chunk);
                off += (uint32_t)got;
                if ((uint32_t)got < sizeof(chunk) - 1) break;
            }
            console_puts("\n");
        }
        else if (streq(cmd, "rm")) {
            if (!*args) console_puts("usage: rm <path>\n");
            else if (vfs_delete(args) == 0) console_puts("Removed.\n");
            else console_puts("rm: failed (not found, permission denied or non-empty dir)\n");
        }
        else if (streq(cmd, "echo")) cmd_echo(args);

        // ---------- 权限演示 ----------
        else if (streq(cmd, "input")) {
            // 语法: input <serial|keyboard|both>  切换输入源，避免双份字符
            if (streq(args, "serial")) { input_set_source(INPUT_SRC_SERIAL); console_puts("Input source: serial only.\n"); }
            else if (streq(args, "keyboard")) { input_set_source(INPUT_SRC_KEYBOARD); console_puts("Input source: PS/2 keyboard only.\n"); }
            else if (streq(args, "both")) { input_set_source(INPUT_SRC_BOTH); console_puts("Input source: serial + keyboard.\n"); }
            else console_puts("usage: input <serial|keyboard|both>\n");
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
            if (perm_command_allowed(perm_get_level(), cmd)) {
                perm_set_level(PERM_RESTRICTED);
                console_puts("Now in Restricted sandbox mode (capabilities: none).\n");
            } else console_puts("[ERROR] Permission denied.\n");
        }

        else console_puts("Unknown command. Type 'help'.\n");
    }
}
