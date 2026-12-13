/* v0.6.23 Linux 应用兼容验证程序（真实 Linux i386 ELF）。
 * 编译：gcc -m32 -static -nostdlib -fno-stack-protector -o lnx.elf lnxapp.c
 * 标准 Linux ABI：int 0x80 系统调用（exit=1/read=3/write=4/uname=122）。
 * 无 libc——直接走 Linux 系统调用接口，是"真实 Linux 应用"的最小证明：
 * 内核若兼容，此 ELF 无需任何修改即可运行。 */
typedef unsigned int u32;
typedef int i32;

static i32 sys3(u32 n, u32 a, u32 b, u32 c) {
    i32 r;
    __asm__ volatile("int $0x80"
                     : "=a"(r)
                     : "a"(n), "b"(a), "c"(b), "d"(c)
                     : "memory");
    return r;
}

static u32 slen(const char* s) { u32 n = 0; while (s[n]) n++; return n; }

static void wr(const char* s) { sys3(4, 1, (u32)s, slen(s)); }   /* write(1,...) */
static void wr_hex(u32 v) {
    static const char* H = "0123456789ABCDEF";
    char b[12]; int i = 0;
    b[i++] = '0'; b[i++] = 'x';
    for (int k = 7; k >= 0; k--) b[i++] = H[(v >> (k * 4)) & 0xF];
    b[i] = 0;
    wr(b);
}

void _start(void) {
    /* 1) uname 确认内核（可选失败不阻塞） */
    char uts[390];
    for (u32 i = 0; i < sizeof(uts); i++) uts[i] = 0;
    sys3(122, (u32)uts, 0, 0);
    wr("[LNX] uname: ");
    wr(uts);            /* sysname */
    wr(" / ");
    wr(uts + 65);       /* nodename */
    wr("\n");

    /* 2) echo 循环：读一行（read(0,...) 阻塞），回写 stdout；
     *    空行（直接回车）退出——标准 Linux 程序交互形态 */
    wr("[LNX] type a line (empty line exits):\n");
    char buf[128];
    for (;;) {
        u32 n = sys3(3, 0, (u32)buf, sizeof(buf) - 1);   /* read(0,...) */
        if (n == 0 || n > (u32)-1000) break;             /* EOF/错误 */
        if (n && buf[n - 1] == '\n') n--;
        if (n == 0) break;                               /* 空行退出 */
        buf[n] = 0;
        wr("echo: ");
        wr(buf);
        wr("\n");
    }

    /* 3) 文件 ABI：open(O_RDWR|O_CREAT|O_TRUNC) → write → lseek → read → close。
     * 文件落在真实 RAMFS /home/user 下，退出后可用宿主 cat 验证。 */
    static const char path[] = "/home/user/lnx-file.txt";
    static const char payload[] = "linux-file-ok";
    i32 fd = sys3(5, (u32)path, 0x242, 0644);
    if (fd >= 3) {
        wr("[LNX] open/write/read/close:\n");
        sys3(4, (u32)fd, (u32)payload, sizeof(payload) - 1);
        sys3(19, (u32)fd, 0, 0);             /* lseek(fd, 0, SEEK_SET) */
        char rb[64];
        i32 got = sys3(3, (u32)fd, (u32)rb, sizeof(rb) - 1);
        if (got > 0) {
            rb[got] = 0;
            wr("[LNX] file: ");
            wr(rb);
            wr("\n");
        }
        sys3(6, (u32)fd, 0, 0);
    } else {
        wr("[LNX] open failed\n");
    }

    /* 4) 堆 ABI：brk(0) 查询 → brk(old+4096) 扩展 → 写新页并读回。 */
    char* heap = (char*)sys3(45, 0, 0, 0);
    u32 grown = (u32)sys3(45, (u32)heap + 4096, 0, 0);
    if (grown == (u32)heap + 4096) {
        heap[0] = 'B'; heap[1] = 'R'; heap[2] = 'K';
        heap[3] = '-'; heap[4] = 'O'; heap[5] = 'K'; heap[6] = 0;
        wr("[LNX] brk: ");
        wr(heap);
        wr("\n");
    } else {
        wr("[LNX] brk failed\n");
    }

    /* 5) mmap2(NULL,4096,PROT_READ|PROT_WRITE,MAP_PRIVATE|MAP_ANONYMOUS,-1,0)
     * 六参数 Linux ABI（ebp=pgoffset），返回页写入后读回。 */
    u32 mm;
    __asm__ volatile(
        "push %%ebp\n\t"
        "xor %%ebp, %%ebp\n\t"
        "int $0x80\n\t"
        "pop %%ebp"
        : "=a"(mm)
        : "a"(192), "b"(0), "c"(4096), "d"(3), "S"(0x22), "D"((u32)-1)
        : "memory");
    if (mm && mm < 0xF0000000u) {
        char* mp = (char*)mm;
        mp[0] = 'M'; mp[1] = 'M'; mp[2] = 'A'; mp[3] = 'P';
        mp[4] = '-'; mp[5] = 'O'; mp[6] = 'K'; mp[7] = 0;
        wr("[LNX] mmap2: ");
        wr(mp);
        wr("\n");
    } else {
        wr("[LNX] mmap2 failed\n");
    }

    /* 6) 未实现的系统调用应返回 -ENOSYS(-38)，而非停机。 */
    i32 nosys = sys3(393, 0, 0, 0);   /* 393 = getrandom（未实现） */
    if (nosys == -38) {
        wr("[LNX] nosys -> -ENOSYS ok\n");
    } else {
        wr("[LNX] nosys unexpected: ");
        wr_hex((u32)nosys);
        wr("\n");
    }

    wr("[LNX] bye\n");
    sys3(1, 0, 0, 0);   /* exit(0) */
    __builtin_unreachable();
}
