.data
A: .word 8, -8, 6, 1, 2, 7, 1,-13
Aend: .word
.text
main:
la a0, A # a0 = address(A[0])
la a1, Aend
addi a1, a1, -4 # a1 = address(A[n-1])
add a5, zero, a1
j sort # sort
after_sort:
li a7, 10
ecall
end_main:
# --------------------------------------------------------------
# Procedure sort (ascending selection sort using pointer)
# Registers usage in sort program:
# a0 pointer to the first element in unsorted part
# a1 pointer to the last element in unsorted part
# t0 temporary place for value of last element
# s0 pointer to max element in unsorted part
# s1 value of max element in unsorted part
# --------------------------------------------------------------
sort:
#because the pointer to first and last is equal to eachother
beq a0, a1, done # single element list is sorted
j max # call the max procedure
after_max:
lw t0, 0(a1) # load last element into t0
sw t0, 0(s0) # copy last element to max location
sw s1, 0(a1) # copy max value to last element
addi a1, a1, -4 # decrement pointer to last element
print:
# Print all elements in the array after each sorting steps
add t6, a0, zero # save the initial value of a0 into t6, a0 is the address of A[0]
add t3, a0, zero # t3 holds the address of A[0]
printcrement:
bgt t3, a5, exitprint # if j > last
lw a0, 0(t3) # load int in a0
li a7, 1 # printint
ecall
addi t3, t3, 4 #A[j] =A[j+1]
#print a spacer
li a0,44 # “,”
li a7, 11 # print a char
ecall
j printcrement
exitprint:
li a0, 10 # line feed : \n
li a7, 11 # print a line break
ecall
add a0, t6, zero # return the a0 value
j sort # repeat sort for smaller list
done:
j after_sort
# ---------------------------------------------------------------------
# Procedure max
# function: find the value and address of max element in the list
# a0 pointer to first element
# a1 pointer to last element
# ---------------------------------------------------------------------
max:
addi s0, a0, 0 # init max pointer to first element
lw s1, 0(s0) # init max value to first value
addi t0, a0, 0 # init next pointer to first
loop:
beq t0, a1, ret # if next=last, return
addi t0, t0, 4 # advance to next element
lw t1, 0(t0) # load next element into t1
blt t1, s1, loop # if (next)<(max), repeat
addi s0, t0, 0 # next element is new max element
addi s1, t1, 0 # next value is new max value
j loop # change completed; now repeat
ret:
j after_max