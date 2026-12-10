/* v0.6.22 P3 多架构：aarch64 原生内核入口（QEMU -machine virt -kernel 直启）。
 * QEMU 跳入 _start 时：当前异常等级 EL1（virt 机默认）、MMU/缓存关闭、
 * x0 = 板级参数指针（可忽略）。这里：关中断、设栈、清 BSS、跳 C。 */
.section .text.boot
.global _start
_start:
    /* 中断屏蔽（DAIF 全置位） */
    msr     daifset, #0xF

    /* 读当前异常等级（写入 w0 仅调试用，不分支：virt 机 -kernel 恒 EL1） */
    mrs     x0, CurrentEL

    /* 设置栈（链接脚本提供 __stack_top） */
    ldr     x1, =__stack_top
    mov     sp, x1

    /* 清 BSS（__bss_start .. __bss_end，8 字节对齐步进） */
    ldr     x2, =__bss_start
    ldr     x3, =__bss_end
1:  cmp     x2, x3
    b.hs    2f
    stp     xzr, xzr, [x2], #16
    b       1b
2:
    /* 跳 C 入口（x0 传 CurrentEL 值供打印） */
    bl      kernel_main64
loop:
    wfe
    b       loop
