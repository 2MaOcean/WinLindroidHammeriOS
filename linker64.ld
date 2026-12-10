/* v0.6.22 aarch64 链接脚本：QEMU -machine virt -kernel 加载基址。
 * RAM 从 0x40000000 起；ELF 由 QEMU 按段加载，入口 _start。 */
ENTRY(_start)

SECTIONS
{
    . = 0x40080000;

    .text : {
        KEEP(*(.text.boot))
        *(.text*)
    }

    .rodata : { *(.rodata*) }

    .data : { *(.data*) }

    . = ALIGN(16);
    __bss_start = .;
    .bss : { *(.bss*) *(COMMON) }
    . = ALIGN(16);
    __bss_end = .;

    /* 内核栈 64KB + RAMFS/堆池 12MB */
    . = ALIGN(16);
    __stack_top = . + 0x10000;
    __pool_start = . + 0x10000;
    __pool_end = __pool_start + 0xC00000;

    /DISCARD/ : { *(.comment) *(.eh_frame) }
}
