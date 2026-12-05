ENTRY(_start)
SECTIONS
{
    . = 1M;

    /* 内核映像起点（PMM 保留 [kernel_start, kernel_end)） */
    PROVIDE(kernel_start = .);

    .text : ALIGN(4K) { *(.multiboot) *(.text*) }
    .rodata : ALIGN(4K) { *(.rodata*) }
    .data : ALIGN(4K) { *(.data*) }
    .bss : ALIGN(4K) { *(COMMON) *(.bss*) }

    /* 内核映像终点：页表/位图等 .bss 静态大数组都包含在内 */
    PROVIDE(kernel_end = .);
}
