.data
A: .word 6,5,4,-6,-5,-4
Aend: .word
.text
# for i=first-> elements-1; i++
# for j=first->last - 2 ; j++
# if(left>right) swap;
# last--
#end bubble sort
main:
la a1, A # a1 is the adress of first
la a2, Aend
addi a2, a2, -4 # a2 is the address of last
j bubblesort
swap:
# swap t3 and t4 (swap the values of 0(t0) and 4(t0))
# input the values into their perspective address!
sw t3, 4(t0)
sw t4, 0(t0)
add t6, a1, zero
print:
bgt t6 ,a2,print_feed
lw a0, 0(t6)
li a7, 1
ecall
li a0, 44
li a7, 11
ecall
addi t6, t6, 4
j print
print_feed:
li a0, 10
li a7, 11
ecall
j loop
bubblesort:
# first = a0
# last = a2
add t0, a1, zero # i = a1 = first
add t1, a2, zero #j = a2 = last
j loop2
outer_bubblesort:
add t0, a1, zero # i = a1 = first
addi t1, t1, -4 #j = a2 = last
blt t1,a1, end_bubblesort
j loop2
loop:
addi t0, t0, 4
bge t0, t1, outer_bubblesort # if first = last
loop2:
# lw of A[j] into t3 and A[j+1] into t4
lw t3, 0(t0) # t3 = A[i]
#addi t5, t0, 4 # t5 = A[i]++. reduntdent, check the next line
lw t4, 4(t0) # t4 = A[i++]
bgt t3,t4, swap
j loop
end_bubblesort:

