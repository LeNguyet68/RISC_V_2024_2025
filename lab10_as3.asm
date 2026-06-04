.eqv MONITOR_SCREEN 0x10010000  # Địa chỉ bộ nhớ màn hình
.eqv BOARD_SIZE 8               # Kích thước bàn cờ (8x8 ô)
.eqv UNIT_SIZE_BYTES 4           # Kích thước mỗi ô trong bộ nhớ (bytes)
.eqv ROW_STRIDE_BYTES 32         # Khoảng cách giữa các hàng trong bộ nhớ
.eqv WHITE 0x00FFFFFF            # Màu trắng
.eqv GRAY  0x00444444            # Màu xám

.text
main:
    li s0, MONITOR_SCREEN  
    li t4, BOARD_SIZE     
    li t0, 0               # Biến đếm hàng (row index)
row_loop:
    bge t0, t4, exit  # Nếu đủ 8 hàng thì thoát
    li t1, 0               # Biến đếm cột 
    mv s1, s0              # Địa chỉ của ô đầu tiên trong hàng
col_loop:
    bge t1, t4, next_row  # Nếu đã vẽ đủ 8 cột thì chuyển sang hàng kế tiếp
    add t2, t0, t1             # Tổng hàng + cột để xác định màu
    andi t2, t2, 1             # Kiểm tra chẵn lẻ
    li t3, WHITE               # Giả định màu mặc định là trắng
    beqz t2, draw_square       # Nếu là ô chẵn, giữ nguyên màu trắng
    li t3, GRAY                # Nếu là ô lẻ, đổi sang màu xám
draw_square:
    sw t3, 0(s1)               # Lưu màu vào địa chỉ ô hiện tại
    addi s1, s1, UNIT_SIZE_BYTES  # Dịch chuyển tới ô tiếp theo trong cùng hàng (+4 bytes)
    addi t1, t1, 1             # Tăng biến đếm cột
    j col_loop                 # Tiếp tục vẽ ô tiếp theo trong hàng
next_row:
    addi t0, t0, 1             # Tăng biến đếm hàng
    addi s0, s0, ROW_STRIDE_BYTES  # Dịch chuyển tới địa chỉ ô đầu tiên của hàng kế tiếp (+32 bytes)
    j row_loop            

exit:
    li a7, 10
    ecall                     
