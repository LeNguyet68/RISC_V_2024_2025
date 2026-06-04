.data
x: .space 21
y: .space 21
message: .asciz "The string in reversed is:"
.text
li a7, 8
la a0, y
li a1, 21 # 20 character not including null terminator
ecall
#Set registers
la a0, x # a0 = x[0]
la a1, y # a1 = y[0].
# TODO: copy the string in reversed order
strcpy_reverse:
L1:# count string
get_length:
li t0, 0 # t0 = i = 0
check_char:
add t1, a1, t0 # t1 = a1 + t0 = address y[0] + i = address of y[i]
lb t2, 0(t1) # t2 = value of y[i]
beq t2, zero, end_of_get_length # Nếu là ký tự NULL thì kết thúc
#else increment
addi t0, t0, 1 # t0 = t0 + 1 -> i = i + 1
j check_char
end_of_get_length:
addi t0, t0, -1 # Remove terminator char "\0" from string_length t0 = t0 -1
L2:# copy in reversed order
add s0, zero, t0 # i = t0 = index at the end of string (not the null terminator)
li s3, 0 # index of x, j = 0
# else
reverse:
add t1, s0, a1 # t1 = s0 + a1 = i + y[0] = address of y[i]
lb t2, 0(t1) # t2 = value at t1 = y[i]
add t3, s3, a0 # t3 = s0 + a0 = j + x[0] = address of x[j]
sb t2, 0(t3) # x[j]= t2 = y[i], copy the value from y[i] to x[j]
blt s0,zero,add_null # if i=0, add null to end of string
#decrement and loop
addi s0, s0, -1 # s0 = s0 -1 <-> i--
addi s3, s3, 1 # j++
j reverse # Ký tự tiếp theo
add_null:
# currently s0 = 0 , t3 is the address of x[j], j = len
li t2, 0 # t2 = \0
sb t2, 0(t3)
print_string:
li a7, 59 #Service to display a message followed by a string to user
la a0, message # address of message
la a1, x # address of string
ecall