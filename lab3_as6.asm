.data
    array: .word -3, 8, -15, -42, -25, 10, 5, -40 # Khai báo mảng các số nguyên 32-bit
    length: .word 8                             # Độ dài của mảng

.text
    .globl main
main:
    la t0, array         # t0 = địa chỉ của mảng
    lw t1, length        # t1 = độ dài của mảng
    li t2, 0             # t2 = chỉ số i = 0
    li t3, -2147483648   # t3 = max_value (giá trị nhỏ nhất có thể để bắt đầu)

loop:
    beq t2, t1, end      # Nếu i == length thì kết thúc vòng lặp
    lw t4, 0(t0)         # Đọc giá trị array[i] vào t4
    blt t4, zero, neg    # Nếu array[i] < 0 thì chuyển đến nhãn 'neg'
pos:
    # Nếu array[i] >= 0
    bgt t4, t3, update   # Nếu array[i] > max_value thì chuyển đến nhãn 'update'
    j next               # Ngược lại, chuyển đến nhãn 'next'
neg:
    # Nếu array[i] < 0
    neg t4, t4           # t4 = -array[i]
    bgt t4, t3, update   # Nếu -array[i] > max_value thì chuyển đến nhãn 'update'
    j next               # Ngược lại, chuyển đến nhãn 'next'
update:
    # Cập nhật max_value nếu array[i] có giá trị tuyệt đối lớn hơn
    add t3, t4, zero     # max_value = array[i] hoặc -array[i]
next:
    addi t2, t2, 1       # Tăng chỉ số i
    addi t0, t0, 4       # Di chuyển đến phần tử tiếp theo trong mảng
    j loop               # Lặp lại

end:
    li a7, 1             # Số hiệu của hàm hệ thống in số nguyên
    add a0, t3, zero     # Chuyển max_value vào a0 để in
    ecall               