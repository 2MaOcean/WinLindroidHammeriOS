[bits 32]
section .text
global switch_to

; 内核任务上下文切换（仅 callee-saved：ebx/esi/edi/ebp）。
; Cdecl: 进入时 [esp+4]=&prev_esp(arg1)，[esp+8]=next_esp(arg2)。
; v0.6.12 关键修复：4 个 push 后参数偏移是 +20/+24（[esp+16] 是返回
; 地址！）——旧代码读 [esp+16]/[esp+20]，把 esp 写进内核 text 段、
; 把返回地址当 esp 加载，首次真正执行（P3 多任务）即 #DF@EIP=0
;（-d int 实锤：e=0x102，text 段被 esp 覆写）。
; 调用者视角：switch_to 返回后已在 next 任务的上下文中继续执行。
switch_to:
    push ebx
    push esi
    push edi
    push ebp

    mov eax, [esp + 20]   ; &prev_esp（arg1：4 push + ret = +20）
    mov [eax], esp        ; 保存当前任务栈指针（含已压的 4 个寄存器）
    mov esp, [esp + 24]   ; 加载 next 任务栈指针（arg2）

    pop ebp
    pop edi
    pop esi
    pop ebx
    ret                   ; 弹出 next 任务的返回地址
