[bits 32]
section .text
global switch_to

; 内核任务上下文切换（仅 callee-saved：ebx/esi/edi/ebp）。
; Cdecl: [esp+4] = &prev_esp（保存点），[esp+8] = next_esp（加载值）。
; 调用者视角：switch_to 返回后已在 next 任务的上下文中继续执行。
switch_to:
    push ebx
    push esi
    push edi
    push ebp

    mov eax, [esp + 16]   ; &prev_esp（4 个 push 后参数偏移 +16）
    mov [eax], esp        ; 保存当前任务栈指针（含已压的 4 个寄存器）
    mov esp, [esp + 20]   ; 加载 next 任务栈指针

    pop ebp
    pop edi
    pop esi
    pop ebx
    ret                   ; 弹出 next 任务的返回地址
