#include "pkgs.h"
#include "vfs.h"
#include "console.h"
#include "types.h"
#include "permission.h"

// v0.6.24 Linux 软件安装路线1（结果.txt 推荐）：ISO /pkgs 目录 +
// GRUB module 启动装载。
//
// 打包方（作者/CI）：把若干 .elf 放进一个目录后
//   tar cf pkgs.tar -C <dir> .
// grub.cfg 的 menuentry 里追加：
//   module /pkgs/pkgs.tar
// GRUB（multiboot2）把整个 tar 作为 boot module 加载进内存，
// boot info 的 module tag（type 3）给出（地址, 长度）。
//
// 内核启动时 pkgs_install_from_mbi()：
//   1. 遍历 boot info 找 module tag
//   2. 每个 module 按 ustar 解析（100B 名 + 12B 八进制大小 + 512B 对齐数据）
//   3. 以内核身份写入 RAMFS /bin/<name>（安装语义；新文件 owner=
//      启动期等级，属主管理交给既有的等级检查）
//
// 写入方式：新文件（size=0）+ vfs_append 逐段追加——O(1) 块链，
// 不受 vfs_write 覆盖语义与堆单块上限影响（支持大 ELF）。

// ---- ustar 解析 ----
static uint32_t octal12(const volatile char* p) {
    uint32_t v = 0;
    for (int i = 0; i < 12; i++) {
        char c = p[i];
        if (c < '0' || c > '7') break;
        v = v * 8u + (uint32_t)(c - '0');
    }
    return v;
}

// 把一个 ustar 流导入 /bin；返回导入文件数（负=错误）
static int install_ustar(uint32_t addr, uint32_t size) {
    int count = 0;
    uint32_t off = 0;
    if (size < 512) return -1;
    const volatile char* magic = (const volatile char*)(unsigned long)(addr + 257);
    if (magic[0] != 'u' || magic[1] != 's' || magic[2] != 't' ||
        magic[3] != 'a' || magic[4] != 'r') {
        console_puts("[PKGS] not a ustar archive\n");
        return -1;
    }
    while (off + 512 <= size) {
        const volatile char* h = (const volatile char*)(unsigned long)(addr + off);
        if (h[0] == 0) break;                       // 结束块
        char name[101];
        uint32_t n = 0;
        for (; n < 100 && h[n]; n++) name[n] = h[n];
        name[n] = 0;
        const char* nm = name;
        if (nm[0] == '.' && nm[1] == '/') nm += 2;  // tar -C dir . 的前缀
        uint32_t nlen = 0; while (nm[nlen]) nlen++;
        uint32_t fsz = octal12(h + 124);
        uint32_t typeflag = (uint8_t)h[156];
        off += 512;

        if (typeflag == '5' || (nlen && nm[nlen - 1] == '/')) {
            // 目录：数据区按 512 对齐跳过
            off = (off + fsz + 511u) & ~511u;
            continue;
        }
        if (!nlen) { off = (off + fsz + 511u) & ~511u; continue; }
        if (fsz > 8u * 1024u * 1024u) {             // 8MB 上限（RAMFS 预算）
            console_puts("[PKGS] skip large "); console_puts(nm); console_puts("\n");
            off = (off + fsz + 511u) & ~511u;
            continue;
        }

        // 安装：/bin/<name>（重装覆盖）
        char path[112];
        int p = 0;
        const char* pre = "/bin/";
        while (*pre) path[p++] = *pre++;
        for (uint32_t k = 0; nm[k] && p < 110; k++) path[p++] = nm[k];
        path[p] = 0;

        // 安装是系统操作：/bin 属主 Root，启动期 perm=User——
        // SuperRoot 提权包裹（同 persist/devfs 模式）
        uint32_t saved_level = perm_get_level();
        perm_set_level(PERM_SUPERROOT);
        fs_node_t* f = 0;
        if (vfs_resolve_link(path)) vfs_delete(path);
        if (vfs_create(path, VFS_FILE, &f) == VFS_OK && f) {
            uint32_t done = 0;
            while (done < fsz) {                     // 逐 4KB 段追加
                uint32_t can = fsz - done;
                if (can > 4096) can = 4096;
                vfs_append(f, (const char*)(unsigned long)(addr + off + done), can);
                done += can;
            }
            perm_set_level(saved_level);
            count++;
            console_puts("[PKGS] installed "); console_puts(nm);
            console_puts(" ("); console_put_dec(fsz); console_puts(" bytes)\n");
        } else {
            perm_set_level(saved_level);
            console_puts("[PKGS] install failed "); console_puts(nm); console_puts("\n");
        }
        off = (off + fsz + 511u) & ~511u;
    }
    return count;
}

// 主入口：读内嵌 pkgs.tar（链接脚本 __pkgs_start/__pkgs_end，
// 内容由 objcopy 二进制段从 build/pkgs.tar 嵌入）。
// GRUB 2.12 的 multiboot2 不支持 module 命令（实测报
// "you need to load the kernel first"），故不走 boot module。
int pkgs_install_from_mbi(uint32_t mbi) {
    (void)mbi;
    // objcopy -I binary 生成的符号（build/pkgs.tar 嵌入）
    extern const char _binary_build_pkgs_tar_start[];
    extern const char _binary_build_pkgs_tar_end[];
    uint32_t start = (uint32_t)(unsigned long)_binary_build_pkgs_tar_start;
    uint32_t size = (uint32_t)((unsigned long)_binary_build_pkgs_tar_end
                             - (unsigned long)_binary_build_pkgs_tar_start);
    if (size < 512) {
        console_puts("[PKGS] no packages embedded\n");
        return 0;
    }
    console_puts("[PKGS] embedded archive ");
    console_put_dec(size);
    console_puts(" bytes\n");
    int n = install_ustar(start, size);
    if (n > 0) {
        console_puts("[PKGS] installed ");
        console_put_dec((uint32_t)n);
        console_puts(" package(s) into /bin\n");
    }
    return n;
}
