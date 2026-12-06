; 交互式 Ring3 用户程序：读键盘 → 回显；回车退出
; 演示 SYS_GETCHAR（eax=1）+ SYS_PUTCHAR（eax=0）+ SYS_EXIT（eax=3）
[bits 32]

section .text
global _start
_start:
    ; 打印横幅（SYS_WRITE 一次性输出更高效，此处仍逐字符走 PUTCHAR）
    mov esi, banner
.banner:
    lodsb
    test al, al
    jz .read
    movzx ebx, al
    mov eax, 0
    int 0x80
    jmp .banner

.read:
    mov eax, 1            ; SYS_GETCHAR
    int 0x80
    test al, al
    jz .read              ; 无输入继续轮询
    cmp al, 13
    je .exit
    cmp al, 10
    je .exit
    movzx ebx, al
    mov eax, 0            ; SYS_PUTCHAR 回显
    int 0x80
    jmp .read

.exit:
    mov eax, 3            ; SYS_EXIT(0)
    mov ebx, 0
    int 0x80
.spin:
    jmp .spin

section .data
banner: db "elfecho> type something (Enter to exit)", 13, 10, 0
