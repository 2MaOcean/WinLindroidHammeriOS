// v0.6.22 P3 多架构：aarch64 精简 shell。
// RAMFS 全套文件命令 + 权限演示；与 i386 shell.c 共享 vfs.c/permission.c
// 语义（行缓冲/命令分发同款）。arm64 无抢占/ELF/网络——诚实精简。
#include "console.h"
#include "vfs.h"
#include "heap.h"
#include "pmm.h"
#include "permission.h"
#include "input.h"
#include "types.h"
#include "version.h"

#define LINE_MAX 256

static int klen(const char* s) { int n = 0; while (s[n]) n++; return n; }
static int streq(const char* a, const char* b) {
    while (*a && *b) { if (*a != *b) return 0; a++; b++; }
    return *a == *b;
}
static char* trim(char* s) {
    while (*s == ' ') s++;
    char* e = s + klen(s);
    while (e > s && (e[-1] == ' ' || e[-1] == '\n' || e[-1] == '\r')) e--;
    *e = '\0';
    return s;
}
static void split_cmd(char* line, char** cmd, char** args) {
    *cmd = line;
    while (*line && *line != ' ') line++;
    if (*line) { *line = '\0'; line++; while (*line == ' ') line++; }
    *args = line;
}

static void fs_error(const char* op, int rc, const char* path) {
    console_puts(op); console_puts(": ");
    if (rc == VFS_ENOCAP) console_puts("permission denied (no fs capability)");
    else if (rc == VFS_EOWNER) console_puts("permission denied (level below owner)");
    else if (rc == VFS_EEXIST) console_puts("already exists");
    else if (rc == VFS_ENOMEM) console_puts("out of memory");
    else console_puts("bad path or wrong type");
    console_puts(": "); console_puts(path); console_puts("\n");
}

void shell_mini_run(void) {
    char buf[LINE_MAX];
    uint32_t len = 0;

    console_puts("WLHIOS aarch64 shell ready. Type 'help'.\n");
    while (1) {
        console_puts("wlh64:");
        char pbuf[128];
        vfs_get_cwd_path(pbuf, sizeof(pbuf));
        console_puts(pbuf);
        console_puts("> ");

        len = 0;
        while (1) {
            char c = input_getchar();
            if (c == 0) { __asm__ volatile("wfe"); continue; }
            if (c == '\n' || c == '\r') { console_putc('\n'); buf[len] = '\0'; break; }
            else if (c == '\b' || c == 0x7F) {
                if (len > 0) { len--; console_puts("\b \b"); }
            } else if (c >= ' ' && c <= '~') {
                if (len < (int)sizeof(buf) - 1) { buf[len++] = c; console_putc(c); }
                else console_putc('\a');
            }
        }

        char* line = trim(buf);
        if (!*line) continue;
        char* cmd; char* args;
        split_cmd(line, &cmd, &args);

        if (streq(cmd, "help")) {
            console_puts("Commands (aarch64 native):\n");
            console_puts("  help | ver | meminfo | clear\n");
            console_puts("  echo <text> [> file | >> file] | cat <file> | rm <path>\n");
            console_puts("  ls [path] | cd <path> | pwd | mkdir <path> | touch <path>\n");
            console_puts("  perm <restricted|user|admin|root> | whoami\n");
        }
        else if (streq(cmd, "ver")) {
            console_puts("WinLindroidHammeriOS " WLH_VERSION " [aarch64 native]\n");
        }
        else if (streq(cmd, "whoami")) {
            console_puts("Current level: ");
            console_puts(perm_level_name(perm_get_level()));
            console_puts("\n");
        }
        else if (streq(cmd, "meminfo")) {
            uint32_t fb, lg, used;
            heap_stats(&fb, &lg, &used);
            console_puts("heap: used=");
            console_put_dec(used); console_puts(" free_blocks=");
            console_put_dec(fb); console_puts(" largest=");
            console_put_dec(lg); console_puts("\n");
            console_puts("pmm: free=");
            console_put_dec(pmm_get_free_memory());
            console_puts(" KB / total=");
            console_put_dec(pmm_get_total_memory());
            console_puts(" KB\n");
        }
        else if (streq(cmd, "clear")) {
            console_puts("\033[2J\033[3J\033[H");
        }
        else if (streq(cmd, "pwd")) {
            char pbuf[128];
            vfs_get_cwd_path(pbuf, sizeof(pbuf));
            console_puts(pbuf); console_puts("\n");
        }
        else if (streq(cmd, "ls")) {
            vfs_list(args);
        }
        else if (streq(cmd, "cd")) {
            int rc = vfs_set_cwd(args);
            if (rc != VFS_OK) fs_error("cd", rc, args);
        }
        else if (streq(cmd, "mkdir")) {
            int rc = vfs_create(args, VFS_DIR, 0);
            if (rc != VFS_OK) fs_error("mkdir", rc, args);
        }
        else if (streq(cmd, "touch")) {
            int rc = vfs_create(args, VFS_FILE, 0);
            if (rc != VFS_OK) fs_error("touch", rc, args);
        }
        else if (streq(cmd, "rm")) {
            int rc = vfs_delete(args);
            if (rc != VFS_OK) fs_error("rm", rc, args);
            else { console_puts("Removed "); console_puts(args); console_puts("\n"); }
        }
        else if (streq(cmd, "cat")) {
            if (!*args) { console_puts("usage: cat <file>\n"); continue; }
            fs_node_t* f = vfs_resolve(args);
            if (!f || (f->flags != VFS_FILE && f->flags != VFS_DEV))
                { console_puts("cat: file not found\n"); continue; }
            if (f->size == 0) { console_puts("(empty file)\n"); continue; }
            char chunk[129];
            uint32_t off = 0;
            while (1) {
                int got = vfs_read_at(f, off, chunk, sizeof(chunk));
                if (got <= 0) break;
                chunk[got] = '\0';
                console_puts(chunk);
                off += (uint32_t)got;
            }
            console_putc('\n');
        }
        else if (streq(cmd, "echo")) {
            char* text = args; char* fptr = 0; int append = 0;
            // 解析 > / >> 重定向
            for (char* p = args; *p; p++) {
                if (p[0] == '>' && p[1] == '>') { *p = '\0'; append = 1; fptr = p + 2; break; }
                if (p[0] == '>') { *p = '\0'; fptr = p + 1; break; }
            }
            if (fptr) {
                while (*fptr == ' ') fptr++;
                char* t = text; char* e = fptr - 1;
                while (e > t && *e == ' ') e--; e[1] = '\0';
                if (!*text) { console_puts("echo: empty text\n"); continue; }
                fs_node_t* f = vfs_resolve(fptr);
                int rc;
                if (f && f->flags == VFS_FILE) {
                    if (append) rc = vfs_append(f, text, (uint32_t)klen(text));
                    else rc = vfs_write(f, text, (uint32_t)klen(text));
                } else if (!f) {
                    rc = vfs_create(fptr, VFS_FILE, &f);
                    if (rc == VFS_OK && f) rc = vfs_write(f, text, (uint32_t)klen(text));
                } else { console_puts("echo: bad path or wrong type\n"); continue; }
                if (rc == VFS_OK) {
                    console_puts("Wrote "); console_put_dec((uint32_t)klen(text));
                    console_puts(" bytes -> "); console_puts(fptr); console_puts("\n");
                } else fs_error("echo", rc, fptr);
            } else {
                console_puts(text); console_putc('\n');
            }
        }
        else if (streq(cmd, "perm")) {
            if (streq(args, "restricted")) perm_set_level(PERM_RESTRICTED);
            else if (streq(args, "user")) perm_set_level(PERM_USER);
            else if (streq(args, "admin")) perm_set_level(PERM_ADMIN);
            else if (streq(args, "root")) perm_set_level(PERM_ROOT);
            else { console_puts("usage: perm <restricted|user|admin|root>\n"); continue; }
            console_puts("Level set to ");
            console_puts(perm_level_name(perm_get_level()));
            console_puts("\n");
        }
        else {
            console_puts("Unknown command. Type 'help'.\n");
        }
    }
}
