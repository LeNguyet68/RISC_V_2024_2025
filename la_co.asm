.data
baseAddress: .word 0x10010000
displayWidth: .word 128
displayHeight: .word 128
redColor:     .byte 0xFF
yellowColor:  .byte 0xFE

.text
.globl main

main:
    # Load base address
    lw t0, baseAddress

    # Load display dimensions
    lw t6, displayWidth
    lw t7, displayHeight

    # --- Vẽ nền đỏ ---
    li t1, 0         # y coordinate
bg_loop_y:
    bge t1, t7, draw_star
    li t2, 0         # x coordinate
bg_loop_x:
    bge t2, t6, next_bg_row

    # Tính toán offset (1 byte/pixel)
    mul t3, t1, t6
    add t3, t3, t2
    add t4, t0, t3  # Địa chỉ bộ nhớ của pixel

    # Lưu màu đỏ
    lb t5, redColor
    sb t5, 0(t4)

    addi t2, t2, 1
    j bg_loop_x

next_bg_row:
    addi t1, t1, 1
    j bg_loop_y

draw_star:
    # --- Vẽ ngôi sao vàng (Rất đơn giản hóa) ---
    # Vẽ các đường thẳng tạo hình ngôi sao
    li t1, 0         # y
star_loop_y:
    bge t1, t7, end_program
    li t2, 0         # x
star_loop_x:
    bge t2, t6, next_star_pixel

    # Tọa độ trung tâm
    li t8, 64       # center_x
    li t9, 64       # center_y
    li t10, 20      # radius (approximate)

    # Kiểm tra xem pixel có gần các đường thẳng của ngôi sao không (rất đơn giản)
    sub t11, t2, t8  # dx
    sub t12, t1, t9  # dy
    abs t13, t11
    abs t14, t12

    # Các điều kiện gần đúng cho các cánh sao
    ble t13, 5, check_horizontal      # Đường ngang trung tâm
    ble t14, 5, draw_yellow          # Đường dọc trung tâm (nếu không phải ngang)
    add t15, t13, t14
    ble t15, 15, draw_yellow         # Các đường chéo gần đúng

    j next_star_pixel

check_horizontal:
    ble t14, t10, draw_yellow
    j next_star_pixel

draw_yellow:
    # Tính toán offset
    mul t3, t1, t6
    add t3, t3, t2
    add t4, t0, t3

    # Lưu màu vàng
    lb t5, yellowColor
    sb t5, 0(t4)

next_star_pixel:
    addi t2, t2, 1
    j star_loop_x

next_star_row:
    addi t1, t1, 1
    j star_loop_y

end_program:
    li a0, 10       # Mã syscall cho exit
    syscall