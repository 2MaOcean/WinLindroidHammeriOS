; v0.6.19 抢占调度演示程序（广义 P3）
; 打印 "SPIN" 后进入死循环——协作式下会饿死系统；抢占式下 shell 每
; 100ms 获得一次 CPU 仍可响应 ver/kill 等命令，kill 终止本程序。
[bits 32]
section .text
global _start
_start:
    ; SYS_PUTCHAR ×4 打印 "SPIN"（eax=0, ebx=字符）
    mov eax, 0
    mov ebx, 'S'
    int 0x80
    mov eax, 0
    mov ebx, 'P'
    int 0x80
    mov eax, 0
    mov ebx, 'I'
    int 0x80
    mov eax, 0
    mov ebx, 'N'
    int 0x80
    mov eax, 0
    mov ebx, 10
    int 0x80
.spin:
    jmp .spin          ; 死循环：等待被抢占（shell 侧 kill 终止）
