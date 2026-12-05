; WinLindroidHammeriOS 首个 Ring3 用户程序
; 链接在 0x00400000（内核加载器把它拷到该处并映射为用户页）。
; 通过 int 0x80 使用内核服务：
;   eax=0 SYS_PUTCHAR, ebx=字符
;   eax=3 SYS_EXIT,   ebx=退出码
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
    ; 若 SYS_EXIT 失败（不应发生），保守死循环（Ring3 不能 hlt）
.spin:
    jmp .spin

section .data
msg: db "Hello from Ring 3 user mode!", 13, 10, "int 0x80 works: PUTCHAR + EXIT", 13, 10, 0
