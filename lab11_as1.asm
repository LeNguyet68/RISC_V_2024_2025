.eqv IN_ADDRESS_HEXA_KEYBOARD 0xFFFF0012
.eqv OUT_ADDRESS_HEXA_KEYBOARD 0xFFFF0014
.text 
main: 
    li t1, IN_ADDRESS_HEXA_KEYBOARD 
    li t2, OUT_ADDRESS_HEXA_KEYBOARD 

scan_all_rows:
    li t3, 0x1      # Bắt đầu quét từ hàng đầu tiên (0x1 -> 0x2 -> 0x4 -> 0x8)

row_loop:
    sb t3, 0(t1)    # Gửi tín hiệu quét hàng hiện tại
    lb a0, 0(t2)    # Đọc mã phím bấm

    bnez a0, print_key  # Nếu có phím bấm, in mã phím

next_row: 
    slli t3, t3, 1   # Dịch trái để quét hàng tiếp theo
    li t4, 0x10  
    blt t3, t4, row_loop # Nếu t3 < 0x10, tiếp tục vòng lặp

    j scan_all_rows  # Quay lại quét toàn bộ bàn phím

print_key:
    li a7, 34       # In mã phím bấm ở hệ hexa
    ecall

    li a7, 11       
    li a0, '\n'     
    ecall 
      
    li a0, 100      # Ngủ 100ms
    li a7, 32
    ecall 

    j next_row      # Quay lại quét hàng tiếp theo
