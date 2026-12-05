ENTRY(_start)
SECTIONS
{
    . = 1M;

    /* 内核映像起点（PMM 保留 [kernel_start, kernel_end)） */
    PROVIDE(kernel_start = .);

    .text : ALIGN(4K) { *(.multiboot) *(.text*) }
    .rodata : ALIGN(4K) { *(.rodata*) }
    .data : ALIGN(4K) { *(.data*) }
    .bss : ALIGN(4K) {
        /* 内核启动栈必须位于 .bss 最前：任何后续 .bss 对象
           (静态缓冲等)地址都会高于 stack_top,绝不与栈重叠
           (v0.6.1 实测 buf.0 与 stack_top 同址导致栈被砸) */
        *(.bss.bootstack)
        *(COMMON)
        *(.bss*)
    }

    /* 内核映像终点：页表/位图等 .bss 静态大数组都包含在内 */
    PROVIDE(kernel_end = .);
}
