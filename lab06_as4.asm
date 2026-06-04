.data 

A: .word 2,-5,9,6,3,-8 

Aend: .word 

.text 

# for i=first; i< last; i++ 

# j=i 

# while(A[j]>A[j+1]) 

# swap A[j], A[j+1] 

# j-- 

#end insertion sort 

main: 

la a1, A # a1 is the adress of first 

la a2, Aend 

addi a2, a2, -4 # a2 is the address of last 

add t0, a1 ,zero # t0 = i = 1 

add t1, t0, zero # j = i 

j after_increment 

swap: 

sw t4,0(t1) 

sw t3,4(t1) 

ble t1, a1, for_insertion 

addi t1, t1, -4 

j while_insertion 

for_insertion: 

addi t0, t0, 4 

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

after_increment: 

bge t0, a2, end_insertionsort 

add t1, t0, zero # j = i 

while_insertion: 

lw t3, 0(t1) # t3 = A[j] 

lw t4, 4(t1) #t4 = A[j+1] 

ble t3, t4 ,for_insertion # if (A[j>A[j+1]])! j swap 

j swap 

end_insertionsort: 