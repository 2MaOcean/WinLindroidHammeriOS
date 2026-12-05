[bits 32]
section .text
global enter_user_mode
global tss_flush
extern user_resume_eip
extern user_resume_esp

; Ring3 的一次性进入（Cdecl: [esp+4]=entry, [esp+8]=user_stack）。
; 进入前把内核返回点存到全局变量，供 SYS_EXIT 系统调用伪造中断帧跳回。
; resume 语义：eip = 返回地址（call 的下一条，gcc 参数清理之前），
; esp = 进入时的 esp+4（弹掉 retaddr 后；entry/stack 两参数仍留在栈上，
; 由 user_start 的 add esp,8 清理——与正常 ret 流程完全一致）。
; v0.5.1 曾写成 esp+8，差 4 字节导致 -O2 esp 相对寻址全部错位、
; SYS_EXIT 返回后跳飞（实测 EIP=0x15201E FATAL）。
enter_user_mode:
    mov eax, [esp]
    mov [user_resume_eip], eax
    lea eax, [esp+4]
    mov [user_resume_esp], eax

    mov ax, 0x23          ; 用户数据段选择子 | RPL3
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax

    push dword 0x23       ; ss（RPL3）
    push dword [esp+12]   ; 用户栈顶
    push dword 0x202      ; eflags：IF=1 + 保留位
    push dword 0x1B       ; 用户代码段选择子 | RPL3
    push dword [esp+20]   ; 用户入口
    iretd

tss_flush:
    mov ax, 0x2B          ; TSS 描述符选择子 | RPL0
    ltr ax
    ret
