.data 
messageException: .asciz "Overflow occurred.\n" 
messagePrint: .asciz "Sum of two integer:\n" 
.text 
main: 
    csrrsi zero, ustatus, 1    
    csrrsi zero, uie, 1         

try: 
    la t0, catch 
    csrrw zero, utvec, t0       # Set utvec to the handler address 

    li a7, 5 
    ecall 

    mv s1, a0 

    li a7, 5 
    ecall 

    mv s2, a0     

    add s3, s1, s2 

    xor t0, s1, s2 
    blt t0, zero, print         # Opposite sign -> can't overflow 

    xor t0, s3, s1 
    bge t0, zero, print         # Same sign -> can't overflow 

    csrrsi zero, uip, 1 

print: 
    li a7, 4 
    la a0, messagePrint 
    ecall 

    mv a0, s3 
    li a7, 1 
    ecall 

finally: 
    li a7, 10                   # Exit the program 
    ecall 
catch: 
    li a7, 4 
    la a0, messageException 
    ecall 

    la t0, finally 
    csrrw zero, uepc, t0 
    uret 
