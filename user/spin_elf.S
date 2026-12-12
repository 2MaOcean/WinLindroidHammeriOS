; v0.6.19 抢占调度演示程序（广义 P3）
; v0.6.23：打印改用 Linux write(1,msg,len)，然后死循环等待被抢占。
[bits 32]
section .text
global _start
_start:
    mov eax, 4            ; Linux write(1, msg, len)
    mov ebx, 1
    mov ecx, msg
    mov edx, msg_end - msg
    int 0x80
.spin:
    jmp .spin          ; 死循环：等待被抢占（shell 侧 kill 终止）

section .data
msg: db "SPIN", 10
msg_end:
