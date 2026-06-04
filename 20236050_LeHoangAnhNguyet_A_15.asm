.data
    msg1: .asciz "Nhap M: "
    msg2: .asciz "Nhap N: "
    msg3: .asciz "UCLN: "

.text
    li a7, 4   # Hiển thị yêu cầu nhập số M
    la a0, msg1
    ecall
    li a7, 5   # Nhập số M
    ecall
    mv t0, a0  

    li a7, 4   # Hiển thị yêu cầu nhập số N
    la a0, msg2
    ecall
    li a7, 5   # Nhập số N
    ecall
    mv t1, a0  

UCLN:
    rem t2, t0, t1   # t2 = M % N
    mv t0, t1  
    mv t1, t2  
    bnez t1, UCLN    # Nếu t1 != 0, tiếp tục vòng lặp

    li a7, 4   # Hiển thị kết quả
    la a0, msg3
    ecall
    mv a0, t0  
    li a7, 1  
    ecall

    li a7, 10  # Kết thúc chương trình
    ecall
