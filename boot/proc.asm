; v0.6.19 抢占调度恢复跳板（广义 P3）
; 任务1 被 PIT 抢占时：中断帧（pusha 起点）指针存 g_preempt_frame_esp，
; switch_to 伪帧 ret 到这里——加载保存的帧并重放 isr_common_stub 的尾部，
; 完整恢复 GPR/段寄存器后 iret 回 Ring3 断点。
section .text
extern g_preempt_frame_esp

global preempt_entry_asm
preempt_entry_asm:
    mov esp, [g_preempt_frame_esp]  ; 切到保存的中断帧（interrupt_stack 上）
    pop eax                         ; ds（stub push 的段寄存器镜像）
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    popa                            ; 8 个 GPR
    add esp, 8                      ; int_no + reserved(err 槽)
    iret                            ; 回 Ring3（EFLAGS 来自帧，IF=1）
