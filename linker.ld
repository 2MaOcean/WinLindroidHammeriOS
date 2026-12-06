ENTRY(_start)
SECTIONS
{
    . = 1M;

    /* 内核映像起点（PMM 保留 [kernel_start, kernel_end)） */
    PROVIDE(kernel_start = .);

    .text : ALIGN(4K) { *(.multiboot) *(.multiboot1) *(.text*) }
    .rodata : ALIGN(4K) { *(.rodata*) }
    .data : ALIGN(4K) { *(.data*) }

    /* 全部 .bss 对象（静态缓冲/位图/页表等）排在栈之前：
       v0.6.1 曾发生 buf.0 与 stack_top 同址、v0.6.2 的
       .bss.bootstack 段未实际占位——对象写入踩坏内核栈。
       现在栈是链接器在 .bss 之后分配的独立 16KB,任何 bss
       对象地址必然 < stack_bottom,与栈物理隔离。 */
    .bss : ALIGN(4K) { *(COMMON) *(.bss*) }

    . = ALIGN(16);
    PROVIDE(stack_bottom = .);
    . += 16384;
    PROVIDE(stack_top = .);

    /* 内核映像终点：包含 .bss 与栈区,PMM 保留全部 */
    PROVIDE(kernel_end = .);
}
