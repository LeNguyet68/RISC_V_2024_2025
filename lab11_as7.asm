.eqv IN_ADDRESS_HEXA_KEYBOARD 0xFFFF0012
.eqv OUT_ADDRESS_HEXA_KEYBOARD 0xFFFF0014
.eqv SEVENSEG_LEFT 0xFFFF0011
.eqv SEVENSEG_RIGHT 0xFFFF0010
.eqv TIMER_NOW 0xFFFF0018
.eqv TIMER_CMP 0xFFFF0020
.eqv MASK_CAUSE_TIMER 4
.eqv MASK_CAUSE_KEYPAD 8
.data
msg_timer: .asciz "Time inteval!\n"
msg_count_in: .asciz "Counter increased!\n"
msg_count_de: .asciz "Counter decreased!\n"
msg_period_in: .asciz "Period increased!\n"
msg_period_de: .asciz "Period decreased!\n"
font: .byte 0x3F, 0x06, 0x5B, 0x4F, 0x66, 0x6D, 0x7D, 0x07, 0x7F, 0x6F
.text
main:
la t0, handler
csrrs zero, utvec, t0
li t1, 0x100
csrrs zero, uie, t1
csrrsi zero, uie, 0x10
csrrsi zero, ustatus, 1
li t1, IN_ADDRESS_HEXA_KEYBOARD
li t2, 0x80
sb t2, 0(t1)
li t1, TIMER_CMP
li s0, 1000
sw s0, 0(t1)
li s1, 0
li s2, 1
loop:
nop
nop
nop
j loop
end_main:
handler:
addi sp, sp, -16
sw a0, 0(sp)
sw a1, 4(sp)
sw a2, 8(sp)
sw a7, 12(sp)
csrr a1, ucause
li a2, 0x7FFFFFFF
and a1, a1, a2
li a2, MASK_CAUSE_TIMER
beq a1, a2, timer_isr
li a2, MASK_CAUSE_KEYPAD
beq a1, a2, keypad_isr
j end_process
timer_isr:
li a7, 4
la a0, msg_timer
ecall
li a0, 10
rem a0, s1, a0
li a1, SEVENSEG_RIGHT
la a2, font
add a2, a2, a0
lb a0, 0(a2)
sb a0, 0(a1)
li a0, 10
div a0, s1, a0
li a1, SEVENSEG_LEFT
la a2, font
add a2, a2, a0
lb a0, 0(a2)
sb a0, 0(a1)
add s1, s1, s2
li a0, 100
beq s1, a0, reset_start
li a0, -1
beq s1, a0, reset_end
j continue_period
reset_start:
li s1, 0
j continue_period
reset_end:
li s1, 99
continue_period:
li a0, TIMER_NOW
lw a1, 0(a0)
add a1, a1, s0
li a0, TIMER_CMP
sw a1, 0(a0)
j end_process
keypad_isr:
li a0, 0x81
li a1, IN_ADDRESS_HEXA_KEYBOARD
sb a0, 0(a1)
li a1, OUT_ADDRESS_HEXA_KEYBOARD
lbu a0, 0(a1)
li a1, 0x11
beq a0, a1, count_increase
li a1, 0x21
beq a0, a1, count_decrease
li a0, 0x82
li a1, IN_ADDRESS_HEXA_KEYBOARD
sb a0, 0(a1)
li a1, OUT_ADDRESS_HEXA_KEYBOARD
lbu a0, 0(a1)
li a1, 0x12
beq a0, a1, period_decrease
li a1, 0x22
beq a0, a1, period_increase
j end_process
count_increase:
li s2, 1
li a7, 4
la a0, msg_count_in
ecall
j end_process
count_decrease:
li s2, -1
li a7, 4
la a0, msg_count_de
ecall
j end_process
period_decrease:
addi s0, s0, -1
li a7, 4
la a0, msg_period_de
ecall
j end_process
period_increase:
addi s0, s0, 1
li a7, 4
la a0, msg_period_in
ecall
j end_process
end_process:
lw a7, 12(sp)
lw a2, 8(sp)
lw a1, 4(sp)
lw a0, 0(sp)
addi sp, sp, 16
uret
