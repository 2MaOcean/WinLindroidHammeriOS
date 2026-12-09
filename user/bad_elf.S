; v0.6.19 异常回收演示程序（广义 P3）
; ud2 = 无效操作码 → #UD(6) 在 Ring3 触发——
; 内核 idt_handler 检测 CPL==3 后回收任务切回 shell（系统不停机）。
[bits 32]
section .text
global _start
_start:
    ud2                 ; #UD → [USER] crashed: Invalid Opcode → 回 shell
