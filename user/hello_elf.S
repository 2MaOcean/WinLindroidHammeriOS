; WinLindroidHammeriOS 首个 RAMFS ELF 用户程序（P3 ELF loader 演示）
; 构建为标准 ELF32 可执行（ld -Ttext=0x00400000），内核启动时预置到
; RAMFS /bin/hello.elf，`user hello.elf` 从文件系统加载运行。
; 与内嵌裸机器码的 hello.S 区分文案以便测试判定。
[bits 32]

section .text
global _start
_start:
    mov esi, msg
.char_loop:
    lodsb
    test al, al
    jz .done
    movzx ebx, al
    mov eax, 0            ; SYS_PUTCHAR
    int 0x80
    jmp .char_loop
.done:
    mov eax, 3            ; SYS_EXIT
    mov ebx, 0
    int 0x80
.spin:
    jmp .spin

section .data
msg: db "Hello from RAMFS ELF program (P3 loader)!", 13, 10, "ELF32 loaded from /bin via vfs_read", 13, 10, 0
