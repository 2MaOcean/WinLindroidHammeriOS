#include "install.h"
#include "fat.h"
#include "vfs.h"
#include "input.h"
#include "permission.h"
#include "console.h"
#include "types.h"

// v0.6.25 Linux 软件安装：多通道。
//   1) ISO 内嵌 pkgs.tar（启动装载，见 kernel/pkgs.c）——分发通道
//   2) installmnt：FAT32 外部存储（U 盘/移动硬盘挂 /mnt）→ /bin——实机外部存储通道
//   3) installb：串口 base64 传输（二进制安全 + ACK 流控）——远程/无介质通道
//
// 权限：安装系统软件 = 管理操作，Admin 及以上（level >= PERM_ADMIN）。
// 安装以 SuperRoot 提权写 /bin（属主 Root），完成后 owner=SuperRoot——
// 高等级对低等级资源本就有完全控制（level>=owner 检查），符合模型。

static int klen_i(const char* s) { int n = 0; while (s[n]) n++; return n; }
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
static char lc(char c) { return (c >= 'A' && c <= 'Z') ? (char)(c + 32) : c; }
static int ends_with_elf(const char* s, int n) {
    // v0.6.25 N2-a：FAT 8.3 名全大写（HELLO.ELF）——大小写不敏感匹配
    return n > 4 && lc(s[n-4]) == '.' && lc(s[n-3]) == 'e' && lc(s[n-2]) == 'l' && lc(s[n-1]) == 'f';
}

// 把 src 节点的内容按 4KB 段拷到 dst 节点（覆盖 dst）
static int copy_node(fs_node_t* dst, fs_node_t* src) {
    static char cpbuf[4096];
    uint32_t off = 0;
    while (off < src->size) {
        // v0.6.28：+1 补偿 vfs_read_at 的文本语义（少读 1B 补 '\0'），
        // 否则最后一个字节丢失（8700→8699 的根因）
        uint32_t can = src->size - off;
        if (can > sizeof(cpbuf) - 1) can = sizeof(cpbuf) - 1;
        int got = vfs_read_at(src, off, cpbuf, can + 1);
        if (got <= 0) {
            // 二进制语义：size 处返回 0 是正常 EOF，不是失败
            break;
        }
        if (vfs_append(dst, cpbuf, (uint32_t)got) != VFS_OK) {
            console_puts("[INSTALL] append failed at "); console_put_dec(off); console_puts("\n");
            return -1;
        }
        off += (uint32_t)got;
    }
    return 0;
}

// installmnt [name]：挂 FAT32 → 把 /mnt/<name|.elf 全部> 安装到 /bin
// 返回安装数（负=错误）
int install_from_mnt(const char* only_name) {
    // 1) 挂载（复用 fat_mount：内部含后端探测与 /mnt 导入）
    if (fat_mount() < 0) return -1;
    // 2) 遍历 /mnt 找 .elf（或指定名）
    fs_node_t* mnt = vfs_resolve_link("/mnt");
    if (!mnt || mnt->flags != VFS_DIR) { console_puts("installmnt: /mnt unavailable\n"); return -1; }
    int installed = 0, tried = 0;
    for (fs_node_t* ch = mnt->first_child; ch; ch = ch->next_sibling) {
        if (ch->flags != VFS_FILE) continue;
        if (only_name && *only_name) {
            // 指定名：精确匹配
            if (!streq_i(ch->name, only_name)) continue;
        } else if (!ends_with_elf(ch->name, klen_i(ch->name))) {
            continue;   // 无指定名时只装 .elf
        }
        tried++;
        // 安装到 /bin/<name>——文件名转小写（FAT 8.3 名全大写，
        // 规范化后 user 命令的 .elf 后缀补全和大小写查找自然命中）
        char path[112];
        int p = 0;
        const char* pre = "/bin/";
        while (*pre) path[p++] = *pre++;
        for (int k = 0; ch->name[k] && p < 110; k++) {
            char c = ch->name[k];
            path[p++] = (c >= 'A' && c <= 'Z') ? (char)(c + 32) : c;
        }
        path[p] = 0;
        uint32_t saved = perm_get_level();
        perm_set_level(PERM_SUPERROOT);
        fs_node_t* dst = 0;
        if (vfs_resolve_link(path)) vfs_delete(path);
        int rc = vfs_create(path, VFS_FILE, &dst);
        if (rc == VFS_OK && dst) {
            dst->owner = saved;   // v0.6.25 N1：安装文件属主 = 请求者
            if (copy_node(dst, ch) == 0) {
                installed++;
                console_puts("[INSTALL] /mnt/"); console_puts(ch->name);
                console_puts(" -> "); console_puts(path);
                console_puts(" ("); console_put_dec(ch->size); console_puts(" bytes)\n");
            } else {
                console_puts("[INSTALL] copy failed: "); console_puts(ch->name); console_puts("\n");
            }
        } else {
            console_puts("[INSTALL] create failed: "); console_puts(path); console_puts("\n");
        }
        perm_set_level(saved);
    }
    console_puts("[INSTALL] "); console_put_dec((uint32_t)installed);
    console_puts(" installed from /mnt ("); console_put_dec((uint32_t)tried);
    console_puts(" candidate(s))\n");
    return installed;
}

// base64 解码表
static int b64val(char c) {
    if (c >= 'A' && c <= 'Z') return c - 'A';
    if (c >= 'a' && c <= 'z') return c - 'a' + 26;
    if (c >= '0' && c <= '9') return c - '0' + 52;
    if (c == '+') return 62;
    if (c == '/') return 63;
    return -1;
}

// 解码一行 base64（可为空）到 out，返回解码字节数
static int b64_decode_line(const char* in, int inlen, unsigned char* out) {
    int o = 0;
    int quad[4], qi = 0;
    for (int i = 0; i < inlen; i++) {
        if (in[i] == '=') break;          // v0.6.32：填充符 = 流结束
        int v = b64val(in[i]);
        if (v < 0) continue;              // 跳过换行/空白
        quad[qi++] = v;
        if (qi == 4) {
            out[o++] = (unsigned char)((quad[0] << 2) | (quad[1] >> 4));
            out[o++] = (unsigned char)((quad[1] << 4) | (quad[2] >> 2));
            out[o++] = (unsigned char)((quad[2] << 6) | quad[3]);
            qi = 0;
        }
    }
    if (qi == 2) { out[o++] = (unsigned char)(quad[0] << 2 | quad[1] >> 4); }
    else if (qi == 3) {
        out[o++] = (unsigned char)(quad[0] << 2 | quad[1] >> 4);
        out[o++] = (unsigned char)(quad[1] << 4 | quad[2] >> 2);
    }
    return o;
}

// installb 的接收循环（shell 已创建 /bin/<name> 节点并置 superroot 提权）
// total 字节，base64 行流；每 3KB 数据发一行 ACK 给发送方做流控。
int installb_receive(void* dstv, uint32_t total, char linebuf[], int linecap) {
    fs_node_t* dst = (fs_node_t*)dstv;
    uint32_t got = 0;
    while (got < total) {
        // 从控制台读一行 base64（shell 的行缓冲已按行切好，这里逐字节）
        int n = 0;
        char c;
        while (n < linecap - 1) {
            while ((c = input_getchar()) == 0) __asm__ volatile("sti; hlt");
            if (c == '\n' || c == '\r') break;
            linebuf[n++] = c;
        }
        linebuf[n] = 0;
        if (n == 0) continue;
        // v0.6.32 加固：拒绝含非 base64 字符的行——若发送方声明的 total
        // 大于实际负载，旧实现会把后续 shell 命令首字符当 base64 吞掉
        // 凑够字节数（实测 "cat ..." 的 'c' 被解码成 'q' 追加到文件尾）。
        {
            int bad = 0;
            for (int i = 0; i < n; i++) {
                char ch = linebuf[i];
                if (ch == ' ' || ch == '\t' || ch == '=' || ch == '\r') continue;
                if (b64val(ch) < 0) { bad = 1; break; }
            }
            if (bad) { console_puts("INSTALLED-ERROR bad base64 line\n"); return -1; }
        }
        unsigned char dec[3072];
        int padded = 0;
        for (int i = 0; i < n; i++) if (linebuf[i] == '=') { padded = 1; break; }
        int dn = b64_decode_line(linebuf, n, dec);
        if (dn <= 0) continue;
        uint32_t can = (uint32_t)dn;
        if (got + can > total) can = total - got;
        if (vfs_append(dst, (const char*)dec, can) != VFS_OK) {
            console_puts("INSTALLED-ERROR write\n");
            return -1;
        }
        got += can;
        // v0.6.32：带 '=' 填充的行就是 base64 流的结尾。若此时还没凑够
        // 声明的 total，说明发送方把字节数写大了——立刻报错返回，绝不能
        // 继续读下一行（旧实现会把后续 shell 命令的字符当 base64 吃掉）。
        if (padded && got < total) {
            console_puts("INSTALLED-ERROR incomplete ");
            console_put_dec(got);
            console_puts("/");
            console_put_dec(total);
            console_puts("\n");
            return -1;
        }
        // ACK 流控：每 3KB 或收满时回报进度
        if (got % 3072u < (uint32_t)dn || got >= total) {
            console_puts("ACK ");
            console_put_dec(got);
            console_puts("/");
            console_put_dec(total);
            console_puts("\n");
        }
    }
    return (got == total) ? 0 : -1;
}
