.eqv SEVENSEG_LEFT 0xFFFF0011   # Địa chỉ LED 7 đoạn bên trái
.eqv SEVENSEG_RIGHT 0xFFFF0010  # Địa chỉ LED 7 đoạn bên phải
.eqv SYSCALL_READ_CHAR 12       # Syscall đọc ký tự từ bàn phím
.eqv SYSCALL_EXIT 10            # Syscall thoát chương trình

.data
    seg_map: .byte 0x3F, 0x06, 0x5B, 0x4F, 0x66, 0x6D, 0x7D, 0x07, 0x7F, 0x6F  # Bảng mã LED 7 đoạn
.text
main:
    # Nhận ký tự từ bàn phím
    li a7, SYSCALL_READ_CHAR
    ecall
    mv t1, a0          # Lưu ký tự nhận được vào t1

    # Chuyển đổi ký tự sang mã ASCII
    mv t2, t1          # Mã ASCII nằm trong t2

    # Lấy hai chữ số cuối cùng của mã ASCII
    li t3, 10
    rem t4, t2, t3     # Chữ số cuối cùng
    div t2, t2, t3
    rem t5, t2, t3     # Chữ số áp cuối

    # Chuyển đổi sang mã LED 7 đoạn
    la t6, seg_map
    add t6, t6, t4
    lb t4, 0(t6)       # Mã LED 7 đoạn cho chữ số cuối
    la t6, seg_map
    add t6, t6, t5
    lb t5, 0(t6)       # Mã LED 7 đoạn cho chữ số áp cuối

    # Hiển thị hai chữ số cuối trên LED 7 đoạn
    li t0, SEVENSEG_LEFT
    sb t5, 0(t0)       # Hiển thị chữ số áp cuối trên LED trái

    li t0, SEVENSEG_RIGHT
    sb t4, 0(t0)       # Hiển thị chữ số cuối trên LED phải

exit:
    li a7, SYSCALL_EXIT
    ecall
