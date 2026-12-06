.section .multiboot1
.align 4
multiboot1_header_start:
    .long 0x1BADB002                 /* Multiboot1 magic（qemu -kernel 用） */
    .long 0x00000003                 /* flags: PAGE_ALIGN | MEM_INFO */
    .long -(0x1BADB002 + 0x00000003 + (multiboot1_header_end - multiboot1_header_start))
multiboot1_header_end:

/* PVH ELF note：qemu -kernel 直接加载 ELF 所需
   (XEN_ELFNOTE_PHYS32_ENTRY, type 18;desc=32 位物理入口) */
.section .note.pvh,"a",@note
.align 4
    .long 2f - 1f                    /* namesz */
    .long 5f - 4f                    /* descsz */
    .long 0x12                       /* type = XEN_ELFNOTE_PHYS32_ENTRY(18) */
1:  .asciz "Xen"                     /* name */
2:  .align 4
4:  .long 0x100000                   /* 32 位物理入口 = _start */
5:

.section .multiboot
.align 8
multiboot_header_start:
    .long 0xE85250D6
    .long 0
    .long multiboot_header_end - multiboot_header_start
    .long -(0xE85250D6 + 0 + (multiboot_header_end - multiboot_header_start))
    /* framebuffer tag：请求 1024x768x32（GRUB 在 BIOS 上走 VBE）。
       tag 结构 = u16 type + u16 flags + u32 size + 3xu32，
       size 必须含 8 字节 tag 头（=20）。
       v0.6.11 N1' 修复：end tag 曾误写在 fb tag 之前——GRUB 解析到
       第一个 end tag 即停，fb tag 被无视，GRUB 不切图形（用户 T1 F
       实锤：fb tag 退化为 0xB8000 文本模式）。end tag 必须最后。 */
    .align 8
    .short 5        /* type = MULTIBOOT_HEADER_TAG_FRAMEBUFFER */
    .short 1        /* flags bit0 = OPTIONAL（图形不可用时 GRUB 仍启动，headless 走 DISPI 兜底） */
    .long 20        /* size = header(8) + width/height/depth(12) */
    .long 1024      /* width */
    .long 768       /* height */
    .long 32        /* bpp */
    /* end tag：必须是 header 的最后一个 tag（v0.6.11 移回末尾） */
    .align 8
    .short 0
    .short 0
    .long 8
multiboot_header_end:
.section .data
/* 临时 GDT:与 gdt.c 的布局一致(0x08 码 / 0x10 数据),
   供 qemu -kernel(PVH)路径使用——PVH 启动时不提供 GDT/段,
   内核入口必须自建并加载;GRUB 路径下 lgdt 会被 gdt_init 重做 */
.p2align 4
pvh_gdt:
    .long 0, 0                    /* null */
    .long 0x0000FFFF, 0x00CF9A00  /* 0x08 code */
    .long 0x0000FFFF, 0x00CF9200  /* 0x10 data */
pvh_gdt_desc:
    .word 3*8 - 1
    .long pvh_gdt

.section .text
.global _start
.extern kernel_main
.extern stack_top
_start:
    cli
    mov $stack_top, %esp
    lgdt %cs:pvh_gdt_desc
    ljmp $0x08, $flat
flat:
    /* v0.6.10 N5 关键修复：先保存引导 magic(eax)/mbi(ebx) 再动段寄存器。
       此前 push 在 mov %ax 之后——ax 装载会摧毁 eax 低 16 位，
       实测 GRUB 传 0x36D76289 到 kernel_main 时变成 0x36D70031，
       协议识别永远失败，MB2 信息(mmap/fb tag)全部丢失走 fallback */
    push %ebx
    push %eax
    mov $0x10, %ax
    mov %ax, %ds
    mov %ax, %es
    mov %ax, %fs
    mov %ax, %gs
    mov %ax, %ss
    /* 入口存活诊断：直接写 COM1（UART 已被 GRUB serial 初始化为 115200）。
       若串口只有 '1' 没有后续 banner，说明死在栈设置/调用之前 */
    mov $0x3F8, %dx
    mov $'1', %al
    out %al, %dx
    call kernel_main
1:
    hlt
    jmp 1b
.section .note.GNU-stack,"",@progbits
