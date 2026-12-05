.section .multiboot
.align 8
multiboot_header_start:
    .long 0xE85250D6
    .long 0
    .long multiboot_header_end - multiboot_header_start
    .long -(0xE85250D6 + 0 + (multiboot_header_end - multiboot_header_start))
    /* framebuffer tag：请求 1024x768x32（GRUB 在 BIOS 上走 VBE）。
       注意：tag 结构 = u16 type + u16 flags + u32 size + 3xu32，
       size 必须含 8 字节 tag 头（=20），且 end tag 必须在最后 */
    .align 8
    .short 5        /* type = MULTIBOOT_HEADER_TAG_FRAMEBUFFER */
    .short 0        /* flags = optional（GRUB 不理解时安全跳过） */
    .long 20        /* size = header(8) + width/height/depth(12) */
    .long 1024      /* width */
    .long 768       /* height */
    .long 32        /* bpp */
    /* end tag：必须是 header 的最后一个 tag */
    .align 8
    .short 0
    .short 0
    .long 8
multiboot_header_end:
.section .bss.bootstack,"aw",@nobits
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
    /* 入口存活诊断：直接写 COM1（UART 已被 GRUB serial 初始化为 115200）。
       若串口只有 '1' 没有后续 banner，说明死在栈设置/调用之前 */
    mov $0x3F8, %dx
    mov $'1', %al
    out %al, %dx
    push %ebx
    push %eax
    call kernel_main
1:
    hlt
    jmp 1b
.section .note.GNU-stack,"",@progbits
