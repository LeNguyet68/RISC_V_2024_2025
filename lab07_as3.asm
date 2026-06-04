.text
li s0,6 #khởi tạo s0,s1
li s1,8
push:
addi sp,sp,-8 #khởi tạo bộ nhớ 8 byte cho s0,s1
sw s0,4(sp) #push s0
sw s1,0(sp) #push s1
work:
nop
nop
nop
pop:
lw s0,0(sp) #pop s0
lw s1,4(sp) #pop s1
addi sp,sp,8