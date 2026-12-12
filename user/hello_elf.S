; WinLindroidHammeriOS RAMFS ELF 用户程序（P3 ELF loader 演示）
; v0.6.23：迁移到标准 Linux i386 ABI——write(1,msg,len)=4、exit(0)=1。
; 与内嵌裸机器码 hello.S（旧号段）区分；所有 ELF 程序统一走 lnxabi。
[bits 32]

section .text
global _start
_start:
    mov eax, 4            ; Linux write(fd=1, buf=msg, len)
    mov ebx, 1
    mov ecx, msg
    mov edx, msg_end - msg
    int 0x80

    mov eax, 1            ; Linux exit(0)
    xor ebx, ebx
    int 0x80
.spin:
    jmp .spin

section .data
msg: db "Hello from RAMFS ELF program (P3 loader)!", 13, 10, "ELF32 loaded from /bin via vfs_read", 13, 10
msg_end:
