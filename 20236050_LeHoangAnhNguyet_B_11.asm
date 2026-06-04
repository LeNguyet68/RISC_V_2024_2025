.data
    array: .space 400    # Cấp phát bộ nhớ cho 100 số nguyên
    prompt_size: .asciz "Nhap kich thuoc mang A (0 <= size <= 100): "
    prompt_elem1: .asciz "Nhap phan tu A["
    prompt_elem2: .asciz "]: "
    prompt_k:    .asciz "Nhap k (1 <= k <= size): "  # Điều chỉnh k nhập từ 1
    warn_size:   .asciz "Kich thuoc khong hop le!\n"
    warn_k:      .asciz "Gia tri k khong hop le!\n"
    message:     .asciz "Mang A sau khi xoa phan tu tai vi tri k ( A[k-1] ):\n"

.text
main:
    la s0, array             # s0: địa chỉ cơ sở của mảng
    li s1, 100               # s1 = kích thước tối đa của mảng

# Nhập số lượng phần tử
get_size:
    li a7, 4
    la a0, prompt_size       # Hiển thị yêu cầu nhập size
    ecall

    li a7, 5
    ecall                    # Đọc giá trị nhập vào a0

    blt a0, zero, size_error # Nếu size < 0 , báo lỗi
    bgt a0, s1, size_error   # Nếu size > 100 , báo lỗi

    mv s2, a0                # s2 = kích thước mảng
    j input_array            # Nếu hợp lệ, tiếp tục nhập mảng

size_error:
    li a7, 4
    la a0, warn_size
    ecall
    j get_size

# Nhập các phần tử của mảng
input_array:
    li t0, 0                 # Chỉ số i = 0

input_loop:
    bge t0, s2, input_k      # Nếu i >= kích thước , nhập k

    li a7, 4
    la a0, prompt_elem1
    ecall
    li a7, 1
    mv a0, t0
    ecall
    li a7, 4
    la a0, prompt_elem2
    ecall

    li a7, 5
    ecall                    # Nhập số nguyên vào a0

    slli t1, t0, 2           # t1 = 4 * i (tính offset)
    add t1, s0, t1
    sw a0, 0(t1)             # Lưu giá trị vào mảng

    addi t0, t0, 1           # i++
    j input_loop

# --- Nhập giá trị k ---
input_k:
    li a7, 4
    la a0, prompt_k
    ecall

    li a7, 5
    ecall                    # Nhập k vào a0

    addi a0, a0, -1          # Điều chỉnh k thành k-1
    blt a0, zero, k_error    # Nếu k-1 < 0 , lỗi 
    bge a0, s2, k_error      # Nếu k-1 >= kích thước , lỗi

    mv s3, a0                # s3 = giá trị k-1
    j remove_k

k_error:
    li a7, 4
    la a0, warn_k
    ecall
    j input_k

# --- Xóa phần tử A[k-1] ---
remove_k:
    addi s2, s2, -1          # Giảm kích thước mảng đi 1
    mv t0, s3                # i = k-1

shift_loop:
    bge t0, s2, done_shift   # Nếu i >= kích thước - 1 → hoàn tất

    slli t1, t0, 2           # t1 = 4 * i (offset của A[i])
    add t1, s0, t1
    slli t2, t0, 2
    addi t2, t2, 4           # t2 = 4 * (i+1) (offset của A[i+1])
    add t2, s0, t2           # Địa chỉ của A[i+1]

    lw t3, 0(t2)             # Lấy A[i+1]
    sw t3, 0(t1)             # Gán A[i] = A[i+1]

    addi t0, t0, 1           # i++
    j shift_loop

done_shift:
    # Xóa giá trị cuối cùng (tùy chọn)
    slli t1, s2, 2
    add t1, s0, t1
    sw zero, 0(t1)

# --- In mảng sau khi xóa ---
    li a7, 4
    la a0, message
    ecall

    li t0, 0

print_loop:
    bge t0, s2, exit         # Duyệt đến khi i < kích thước

    slli t1, t0, 2           # t1 = 4 * i
    add t1, s0, t1
    lw a0, 0(t1)             # Load giá trị A[i]

    li a7, 1
    ecall                    # In số nguyên

    li a7, 11
    li a0, ' '               # In khoảng trắng
    ecall

    addi t0, t0, 1
    j print_loop

exit:
    li a7, 10
    ecall                    # Kết thúc chương trình
