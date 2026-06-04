.data
    msgA: .asciz "Nhap xau A: "
    msgB: .asciz "Nhap xau B: "
    msgRes: .asciz "Cac chu cai hoa trong A va B: "
    xauA: .space 100         # Bộ nhớ cho xâu A
    xauB: .space 100         # Bộ nhớ cho xâu B
    uppercase: .space 100    # Bộ nhớ tạm cho chữ cái hoa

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
    la t1, uppercase
    li t3, 65          # 'A'
    li t4, 90          # 'Z'

scanA:
    lb t2, 0(t0)       # Đọc ký tự từ xâu A
    beq t2, zero, scanB  # Nếu kết thúc xâu, chuyển sang xâu B
    blt t2, t3, nextA  # Nếu < 'A', bỏ qua
    bgt t2, t4, nextA  # Nếu > 'Z', bỏ qua
    sb t2, 0(t1)       # Nếu là chữ hoa, lưu vào uppercase
    addi t1, t1, 1
nextA:
    addi t0, t0, 1
    j scanA

    # Lọc ký tự hoa trong xâu B
scanB:
    la t0, xauB
scanB_loop:
    lb t2, 0(t0)
    beq t2, zero, printRes
    blt t2, t3, nextB
    bgt t2, t4, nextB
    sb t2, 0(t1)
    addi t1, t1, 1
nextB:
    addi t0, t0, 1
    j scanB_loop

    # In kết quả
printRes:
    li a7, 4
    la a0, msgRes
    ecall
    la t0, uppercase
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
