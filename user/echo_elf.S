; 交互式 Ring3 用户程序：标准 Linux read(0) 读一行 → write(1) 回显 → exit(0)
; v0.6.23：与真实 Linux 应用共用 ABI，不再使用旧 SYS_GETCHAR/PUTCHAR。
[bits 32]

section .text
global _start
_start:
    mov eax, 4            ; write(1, banner, len)
    mov ebx, 1
    mov ecx, banner
    mov edx, banner_end - banner
    int 0x80

    mov eax, 3            ; read(0, buf, 128)：行语义，回车返回
    xor ebx, ebx
    mov ecx, buf
    mov edx, 128
    int 0x80
    test eax, eax
    jle .exit

    mov edx, eax          ; write(1, buf, 实际读取长度)
    mov eax, 4
    mov ebx, 1
    mov ecx, buf
    int 0x80

.exit:
    mov eax, 1            ; exit(0)
    xor ebx, ebx
    int 0x80
.spin:
    jmp .spin

section .data
banner: db "elfecho> type something (Enter to exit)", 13, 10
banner_end:

section .bss
buf: resb 128
