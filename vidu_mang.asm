.data
    msgA: .asciz "Nhap xau A: "
    msgB: .asciz "Nhap xau B: "
    msgRes: .asciz "Cac chu cai hoa co trong ca A va B: "
    xauA: .space 100         
    xauB: .space 100         
    uppercaseA: .space 100   # Bộ nhớ chứa chữ hoa trong A
    uppercaseB: .space 100   # Bộ nhớ chứa chữ hoa trong B
    result: .space 100       # Bộ nhớ chứa chữ hoa chung

.text
main:
    # Nhập xâu A
    li a7, 4
    la a0, msgA
    ecall
    li a7, 8
    la a0, xauA
    li a1, 100
    ecall

    # Nhập xâu B
    li a7, 4
    la a0, msgB
    ecall
    li a7, 8
    la a0, xauB
    li a1, 100
    ecall

    # Lọc ký tự hoa trong xâu A
    la t0, xauA
    la t1, uppercaseA
    li t3, 65          # 'A'
    li t4, 90          # 'Z'

scanA:
    lb t2, 0(t0)
    beq t2, zero, scanB 
    blt t2, t3, nextA  
    bgt t2, t4, nextA  
    sb t2, 0(t1)       
    addi t1, t1, 1
nextA:
    addi t0, t0, 1
    j scanA

    # Lọc ký tự hoa trong xâu B
scanB:
    la t0, xauB
    la t1, uppercaseB  # Trỏ vào vùng nhớ chứa chữ hoa từ B
scanB_loop:
    lb t2, 0(t0)
    beq t2, zero, compareChars 
    blt t2, t3, nextB  
    bgt t2, t4, nextB  
    sb t2, 0(t1)       
    addi t1, t1, 1
nextB:
    addi t0, t0, 1
    j scanB_loop

    # So sánh chữ hoa trong A và B
compareChars:
    la t0, uppercaseA
    la t1, uppercaseB
    la t2, result      

compareLoop:
    lb t3, 0(t0)      
    beq t3, zero, printRes 
    la t4, uppercaseB  

searchB:
    lb t5, 0(t4)
    beq t5, zero, nextCompare  
    beq t3, t5, storeResult    
    addi t4, t4, 1
    j searchB

storeResult:
    sb t3, 0(t2)      
    addi t2, t2, 1    

nextCompare:
    addi t0, t0, 1    
    j compareLoop
# In kết quả
printRes:
    li a7, 4
    la a0, msgRes
    ecall
    la t0, result
printLoop:
    lb a0, 0(t0)
    beq a0, zero, exit
    li a7, 11
    ecall
    addi t0, t0, 1
    j printLoop

exit:
    li a7, 10
    ecall
