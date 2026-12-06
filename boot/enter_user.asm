[bits 32]
section .text
global enter_user_mode
global tss_flush
extern user_resume_eip
extern user_resume_esp
extern user_gpr_mirror

; Ring3 的一次性进入（Cdecl: [esp+4]=entry, [esp+8]=user_stack）。
; 进入前用 pushad 保存调用者全部 8 个通用寄存器到全局镜像
;（user_gpr_mirror: edi,esi,ebp,orig_esp,ebx,edx,ecx,eax）——
; 用户程序会破坏所有 GPR,而 resume 点之后的内核代码依赖它们
;（v0.6.3 实测:esi 被用户 lodsb 破坏,shell resume 后跑飞）。
; SYS_EXIT 时 user_exit_return 把镜像写回中断帧,由 stub 的 popa 恢复。
enter_user_mode:
    pushad                       ; 栈顶=edi,依次 esi,ebp,orig_esp,ebx,edx,ecx,eax
    mov eax, [esp + 32]          ; 返回地址（pushad 32B + 之上）
    mov [user_resume_eip], eax
    lea eax, [esp + 40]          ; 正常 ret 后的参数槽基址（esp+4 语义）
    mov [user_resume_esp], eax

    mov eax, [esp + 0]           ; edi
    mov [user_gpr_mirror + 0], eax
    mov eax, [esp + 4]           ; esi
    mov [user_gpr_mirror + 4], eax
    mov eax, [esp + 8]           ; ebp
    mov [user_gpr_mirror + 8], eax
    mov eax, [esp + 16]          ; ebx
    mov [user_gpr_mirror + 16], eax
    mov eax, [esp + 20]          ; edx
    mov [user_gpr_mirror + 20], eax
    mov eax, [esp + 24]          ; ecx
    mov [user_gpr_mirror + 24], eax
    mov eax, [esp + 28]          ; eax(调用者的)
    mov [user_gpr_mirror + 28], eax
    popad                        ; 恢复调用者 GPR（esp 回到 E0-12）

    mov ax, 0x23                 ; 用户数据段选择子 | RPL3
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax

    push dword 0x23              ; ss（RPL3）
    push dword [esp + 12]        ; 用户栈顶
    push dword 0x202             ; eflags：IF=1 + 保留位
    push dword 0x1b              ; 用户代码段选择子 | RPL3
    push dword [esp + 20]        ; 用户入口
    iretd

tss_flush:
    mov ax, 0x2b                 ; TSS 描述符选择子 | RPL0
    ltr ax
    ret
