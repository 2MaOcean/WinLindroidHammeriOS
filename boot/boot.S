.section .multiboot
.align 8
multiboot_header_start:
    .long 0xE85250D6
    .long 0
    .long multiboot_header_end - multiboot_header_start
    .long -(0xE85250D6 + 0 + (multiboot_header_end - multiboot_header_start))
    .align 8
    .short 0
    .short 0
    .long 8
    /* framebuffer tag：请求 1024x768x32 图形模式（GRUB 在 BIOS 上走 VBE） */
    .align 8
    .short 5        /* type = MULTIBOOT_TAG_TYPE_FRAMEBUFFER */
    .short 0        /* flags = 0（不需要调色板） */
    .long 12        /* tag size */
    .long 1024      /* width */
    .long 768       /* height */
    .long 32        /* bpp */
multiboot_header_end:
.section .bss
.align 16
stack_bottom:
    .skip 16384
stack_top:
.section .text
.global _start
.extern kernel_main
_start:
    cli
    mov $stack_top, %esp
    push %ebx
    push %eax
    call kernel_main
1:
    hlt
    jmp 1b
.section .note.GNU-stack,"",@progbits
