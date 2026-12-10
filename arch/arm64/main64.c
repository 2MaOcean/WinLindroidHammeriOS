// v0.6.22 P3 多架构：aarch64 内核主入口。
// 复用 i386 内核的 vfs.c/input.c/permission.c（纯软件层，零架构依赖），
// 架构层（console/pmm/heap）由 arch/arm64/ 提供。精简 shell（shell_mini）
// 覆盖 RAMFS 全套文件命令。
#include "console.h"
#include "heap.h"
#include "vfs.h"
#include "permission.h"
#include "version.h"

void shell_mini_run(void);

void kernel_main64(unsigned long current_el) {
    console_init();
    console_puts("\nWinLindroidHammeriOS ");
    console_puts(WLH_VERSION);
    console_puts(" [aarch64]\n");
    console_puts("================================================\n");
    console_puts("[BOOT] aarch64 native, CurrentEL=");
    console_put_dec((uint32_t)(current_el >> 2));
    console_puts("\n");

    heap_init();
    console_puts("[HEAP] kernel heap initialized (static pool)\n");

    vfs_init();
    console_puts("[VFS] RAMFS ready\n");

    console_puts("[SYS] kernel init complete. Type 'help'.\n");
    shell_mini_run();
}
