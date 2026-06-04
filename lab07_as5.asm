.data
Largest: .asciz "Largest: "
Space: .asciz " "
Smallest: .asciz "Smallest: "
.text
main:
li s0, -1000 # max tạm thời để luôn thỏa mãn new max
li a0, 2
li a1, 4
li a2, 6
li a3, 9
li a4, 1
li a5, 7
li a6, -3
li a7, 0
push: #push các phần tử vào stack
addi sp, sp, -28 #khởi tạo stack cho 7 phần tử
sw a7, 28(sp)
sw a6, 24(sp)
sw a5, 20(sp)
sw a4, 16(sp)
sw a3, 12(sp)
sw a2,8(sp)
sw a1, 4(sp)
sw a0, 0(sp)
add t1, zero, sp #con trỏ t1
start_max:
sub t4, t1, sp #t4 = t1 - sp
li t6, 4 #gán t6=4
div t4, t4, t6 #t4 = con trỏ
li t6, 7 # trỏ đến a7
bgt t4, t6, end_max #nếu trỏ đến giá trị lớn hơn a7=> end
pop_of_max:
lw s1, 0(t1) # pop và lưu vào s1
compare_max:
blt s1, s0, nochange # nếu s1<= s0 sai , update new_max
new_max:
lw s0, 0(t1) # lưu giá trị new max vào s0
sub t0, t1, sp #t0 = sp * 4
li t6, 4 #gán t6=4
div t0, t0, t6 # con trỏ t0
nochange:
addi t1, t1, 4 #chuyển đến phần tử tiếp theo t1 = t1 + 4
j start_max
end_max:
li a7, 4 #in “Largest”
la a0, Largest
ecall
li a7, 1 # in số lớn nhất
add a0, zero, s0
ecall
li a7, 4 #in dấu cách
la a0, Space
ecall
li a7, 1 # in con trỏ đến số lớn nhất
add a0, zero, t0
ecall
li a7,11 #xuống dòng
li a0, 10
ecall
BRANCH:
li s0, 1000 # min tạm thời để luôn thỏa mãn new min
add t1, zero, sp # t1=sp=con trỏ
start_min:
sub t4, t1, sp #t0 = con trỏ *4
li t6, 4 #gán t6=4
div t4, t4, t6 #t4 = con trỏ
li t6, 7
bgt t4, t6, end_min #nếu con trỏ trỏ đến phần tử trên a7=>end
pop_of_min:
lw s1, 0(t1) # pop và lưu vào s1
compare_min:
bgt s1, s0, nochange1 # nếu s1>s0 sai , update new_min
new_Min:
lw s0, 0(t1) # lưu giá trị min mới vào s0
sub t0, t1, sp #t0 = con trỏ * 4
li t6, 4 #gán t6=4
div t0, t0, t6 #t0 = con trỏ
nochange1:
addi t1, t1, 4 #chuyển đến phần tử tiếp theo t1 = t1 + 4
j start_min
end_min:
addi sp,sp,28 #trả lại bộ nhớ
li a7, 4 #in ‘Smallest’
la a0, Smallest
ecall
li a7, 1 # in số nhỏ nhất
add a0, zero, s0
ecall
li a7, 4 #in dấu cách
la a0, Space
ecall
li a7, 1 # in con trỏ của số min
add a0, zero, t0
ecall
li a7,11 #xuống dòng
li a0, 10
ecall
