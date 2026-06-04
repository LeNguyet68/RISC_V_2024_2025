.data
thong_bao_a:     .asciz "Nhap he so a "         
thong_bao_b:     .asciz "Nhap he so b: "      
thong_bao_c:     .asciz "Nhap he so c: "       
thong_bao_mau:   .asciz "Nhap ma mau (hex, vd: 0x00ffff cho xanh ngoc): "  
thong_bao_tiep_tuc:.asciz " Ve do thi tiep khong nguoi dep?"  
loi_so_nguyen:   .asciz "Khong hop le. Hay nhap so nguyen.\n"  
loi_hex:        .asciz "Ma mau khong hop le. Hay nhap lai ma mau (hex, vd: 0x00ffff cho xanh ngoc) .\n"  
bo_dem:         .space 10   

.eqv MAN_HINH_MONITOR 0x10010000  # Địa chỉ cơ sở của bộ nhớ màn hình
.eqv CHIEU_RONG_MAN_HINH 512           # Chiều rộng màn hình theo pixel
.eqv CHIEU_CAO_MAN_HINH 512            # Chiều cao màn hình theo pixel

# Màu sắc định nghĩa trước
.eqv DO 0xFF0000
.eqv XANH_LA 0x00FF00
.eqv XANH_DUONG 0x0000FF
.eqv TRANG 0xFFFFFF
.eqv VANG 0xFFFF00
.eqv DEN 0x000000

.text

main:
nhap_a:
    # Nhắc nhập hệ số a
    li a7, 4
    la a0, thong_bao_a
    ecall

    # Đọc đầu vào dưới dạng chuỗi
    li a7, 8
    la a0, bo_dem
    li a1, 20
    ecall

    # Xác thực và chuyển đổi chuỗi sang số nguyên
    jal kiem_tra_so_nguyen
    beqz a0, loi_nhap_a  # Nếu đầu vào không hợp lệ, chuyển đến xử lý lỗi
    mv s0, a1               # Lưu số nguyên hợp lệ vào s0
    j nhap_b                # Chuyển sang nhập hệ số tiếp theo

loi_nhap_a:
    # Hiển thị lỗi cho đầu vào số nguyên không hợp lệ
    li a7, 4
    la a0, loi_so_nguyen
    ecall
    j nhap_a  # Thử lại nhập hệ số a

nhap_b:
    # Nhắc nhập hệ số b
    li a7, 4
    la a0, thong_bao_b
    ecall

    li a7, 8
    la a0, bo_dem
    li a1, 20
    ecall

    # Xác thực và chuyển đổi chuỗi sang số nguyên
    jal kiem_tra_so_nguyen
    beqz a0, loi_nhap_b
    mv s1, a1               # Lưu số nguyên hợp lệ vào s1
    j nhap_c                # Chuyển sang nhập hệ số tiếp theo

loi_nhap_b:
    # Hiển thị lỗi cho đầu vào số nguyên không hợp lệ
    li a7, 4
    la a0, loi_so_nguyen
    ecall
    j nhap_b  # Thử lại nhập hệ số b

nhap_c:
    # Nhắc nhập hệ số c
    li a7, 4
    la a0, thong_bao_c
    ecall

    li a7, 8
    la a0, bo_dem
    li a1, 20
    ecall

    # Xác thực và chuyển đổi chuỗi sang số nguyên
    jal kiem_tra_so_nguyen
    beqz a0, loi_nhap_c
    mv s2, a1               # Lưu số nguyên hợp lệ vào s2
    j nhap_mau                # Chuyển sang nhập màu

loi_nhap_c:
    # Hiển thị lỗi cho đầu vào số nguyên không hợp lệ
    li a7, 4
    la a0, loi_so_nguyen
    ecall
    j nhap_c  # Thử lại nhập hệ số c

nhap_mau:
    # Nhắc nhập mã màu
    li a7, 4
    la a0, thong_bao_mau
    ecall

    li a7, 8
    la a0, bo_dem
    li a1, 20
    ecall

    # Xác thực và chuyển đổi mã màu hex
    jal kiem_tra_mau_hex
    beqz a0, loi_mau
    mv s3, a1               # Lưu mã màu hợp lệ vào s3
    j ve_truc             # Tiếp tục vẽ đồ thị

loi_mau:
    # Hiển thị lỗi cho mã màu hex không hợp lệ
    li a7, 4
    la a0, loi_hex
    ecall
    j nhap_mau               # Thử lại nhập màu

# ---------------------- Các Hàm Xác Thực ---------------------- #

# Hàm xác thực đầu vào số nguyên
# Trả về: a0 = 1 nếu hợp lệ, 0 nếu không hợp lệ
#          a1 = giá trị số nguyên đã chuyển đổi
kiem_tra_so_nguyen:
    # Lưu các thanh ghi
    addi sp, sp, -12
    sw ra, 0(sp)
    sw s0, 4(sp)
    sw s1, 8(sp)

    la t0, bo_dem
    li t1, 0       # Khởi tạo kết quả bằng 0
    li t2, 0       # Khởi tạo dấu (0 = dương, 1 = âm)
    lb t3, 0(t0)   # Tải ký tự đầu tiên

    # Kiểm tra xem đầu vào có dấu âm không
    li t4, '-'
    bne t3, t4, khong_am
    li t2, 1
    addi t0, t0, 1
    lb t3, 0(t0)

khong_am:
    # Xử lý các chữ số trong chuỗi
xu_ly_chu_so:
    lb t3, 0(t0)
    beqz t3, ket_thuc_kiem_tra_so_nguyen    # Kết thúc chuỗi
    li t4, '\n'
    beq t3, t4, ket_thuc_kiem_tra_so_nguyen # Xử lý ký tự xuống dòng

    # Kiểm tra xem ký tự có phải là chữ số (0-9) không
    li t4, '0'
    blt t3, t4, so_nguyen_khong_hop_le
    li t4, '9'
    bgt t3, t4, so_nguyen_khong_hop_le

    # Chuyển đổi ký tự thành chữ số
    addi t3, t3, -48
    li t4, 10
    mul t1, t1, t4
    add t1, t1, t3
    
    addi t0, t0, 1
    j xu_ly_chu_so

so_nguyen_khong_hop_le:
    li a0, 0   # Đầu vào không hợp lệ, trả về 0
    j thoat_kiem_tra_so_nguyen

ket_thuc_kiem_tra_so_nguyen:
    # Áp dụng dấu (âm nếu cần)
    beqz t2, bo_qua_phu_dinh
    neg t1, t1  # Đảo dấu nếu tìm thấy dấu âm
bo_qua_phu_dinh:
    li a0, 1    # Đầu vào hợp lệ
    mv a1, t1   # Lưu kết quả

thoat_kiem_tra_so_nguyen:
    # Khôi phục các thanh ghi
    lw ra, 0(sp)
    lw s0, 4(sp)
    lw s1, 8(sp)
    addi sp, sp, 12
    ret

# Hàm xác thực mã màu hex
# Trả về: a0 = 1 nếu hợp lệ, 0 nếu không hợp lệ
#          a1 = giá trị hex đã chuyển đổi
kiem_tra_mau_hex:
    # Lưu các thanh ghi
    addi sp, sp, -12
    sw ra, 0(sp)
    sw s0, 4(sp)
    sw s1, 8(sp)

    la t0, bo_dem
    li t1, 0       # Khởi tạo kết quả bằng 0

    # Kiểm tra tiền tố "0x"
    lb t2, 0(t0)
    li t3, '0'
    bne t2, t3, hex_khong_hop_le
    lb t2, 1(t0)
    li t3, 'x'
    bne t2, t3, hex_khong_hop_le
    addi t0, t0, 2

    # Xử lý các chữ số hex (0-9, A-F, a-f)
    li t6, 6       # Giới hạn 6 chữ số hex
xu_ly_hex:
    beqz t6, ket_thuc_kiem_tra_hex  # Dừng sau 6 chữ số
    lb t2, 0(t0)
    beqz t2, hex_khong_hop_le    # Chuỗi quá ngắn
    
    # Chuyển đổi chữ số hex
    li t3, '0'
    blt t2, t3, kiem_tra_chu_thuong
    li t3, '9'
    ble t2, t3, chu_so_hex
    
    # Kiểm tra các ký tự A-F
    li t3, 'A'
    blt t2, t3, kiem_tra_chu_thuong
    li t3, 'F'
    bgt t2, t3, kiem_tra_chu_thuong
    addi t2, t2, -55        # Chuyển A-F sang 10-15
    j hex_hop_le

kiem_tra_chu_thuong:
    li t3, 'a'
    blt t2, t3, hex_khong_hop_le
    li t3, 'f'
    bgt t2, t3, hex_khong_hop_le
    addi t2, t2, -87        # Chuyển a-f sang 10-15
    j hex_hop_le

chu_so_hex:
    addi t2, t2, -48        # Chuyển '0'-'9' sang 0-9

hex_hop_le:
    slli t1, t1, 4          # Dịch trái kết quả 4 bit
    or t1, t1, t2           # Kết hợp chữ số hex
    addi t0, t0, 1           # Chuyển sang ký tự tiếp theo
    addi t6, t6, -1          # Giảm số chữ số còn lại
    j xu_ly_hex

hex_khong_hop_le:
    li a0, 0   # Hex không hợp lệ, trả về 0
    j thoat_kiem_tra_hex

ket_thuc_kiem_tra_hex:
    li a0, 1    # Hex hợp lệ
    mv a1, t1   # Lưu giá trị hex

thoat_kiem_tra_hex:
    # Khôi phục các thanh ghi
    lw ra, 0(sp)
    lw s0, 4(sp)
    lw s1, 8(sp)
    addi sp, sp, 12
    ret

# ------------------------- Vẽ Trục Tọa Độ ------------------------- #
# Hàm vẽ trục tọa độ (trục X và Y trên màn hình)
ve_truc:
    # Vẽ trục X (đường ngang ở giữa)
    li t0, MAN_HINH_MONITOR     # Địa chỉ cơ sở cho bộ nhớ màn hình
    li t1, CHIEU_RONG_MAN_HINH       # Chiều rộng màn hình theo pixel
    li t2, CHIEU_CAO_MAN_HINH      # Chiều cao màn hình theo pixel
    li t3, TRANG              # Màu trục (trắng)

    # Tính hàng giữa cho trục Y
    srli t4, t2, 1           # t4 = chiều cao/2 (y=chiều cao/2 cho trục X)
    mul t4, t4, t1           # Nhân với chiều rộng màn hình
    slli t4, t4, 2           # Nhân với 4 (byte trên mỗi pixel)
    add t4, t4, t0           # Cộng địa chỉ cơ sở cho trục X
    
    # Vẽ đường ngang cho trục X
    li t5, 0                 # Khởi tạo bộ đếm
ve_truc_x:
    sw t3, 0(t4)            # Vẽ pixel
    addi t4, t4, 4          # Pixel tiếp theo
    addi t5, t5, 1          # Tăng bộ đếm
    blt t5, t1, ve_truc_x # Tiếp tục cho đến khi đạt chiều rộng

    # Vẽ trục Y (đường dọc ở giữa)
    li t0, MAN_HINH_MONITOR    # Đặt lại địa chỉ cơ sở
    srli t4, t1, 1           # t4 = chiều rộng/2 cho trục Y
    slli t4, t4, 2           # Nhân với 4 (byte trên mỗi pixel)
    add t4, t4, t0           # Cộng vào địa chỉ cơ sở cho trục Y
    
    # Vẽ đường dọc cho trục Y
    li t5, 0                # Khởi tạo bộ đếm
    li t6, CHIEU_RONG_MAN_HINH     # Chiều rộng màn hình để tính độ lệch
    slli t6, t6, 2          # Nhân với 4 (byte trên mỗi pixel)
ve_truc_y:
    sw t3, 0(t4)           # Vẽ pixel
    add t4, t4, t6         # Di chuyển xuống một hàng (chiều rộng màn hình * 4)
    addi t5, t5, 1         # Tăng bộ đếm
    blt t5, t2, ve_truc_y # Tiếp tục cho đến khi đạt chiều cao

# -------------------------- Vẽ Hàm Bậc Hai -------------------------- #
# Hàm vẽ phương trình bậc hai y = ax² + bx + c
ve_ham:
    # Tham số: s0 = a (hệ số của x²), s1 = b (hệ số của x), s2 = c (hằng số), s3 = màu
    li t0, MAN_HINH_MONITOR    # Địa chỉ cơ sở cho bộ nhớ màn hình
    li t1, -256             # Bắt đầu tọa độ x tại -256 (bên trái)
    li t2, 256              # Kết thúc tọa độ x tại 256 (bên phải)
    
vong_lap_ve:
    # Tính y = ax² + bx + c
    mul t3, t1, t1          # t3 = x²
    mul t3, t3, s0          # t3 = ax²
    mul t4, s1, t1          # t4 = bx
    add t3, t3, t4          # t3 = ax² + bx
    add t3, t3, s2          # t3 = ax² + bx + c
    
    # Chuyển đổi sang tọa độ màn hình (đảo ngược trục Y)
    neg t3, t3              # Đảo dấu giá trị y (vì tọa độ màn hình bị đảo ngược)
    addi t3, t3, 256        # Căn giữa tọa độ Y trên màn hình (chiều cao/2)
    
    # Đảm bảo y nằm trong giới hạn màn hình
    li t4, 0
    blt t3, t4, bo_qua_diem  # Bỏ qua nếu y < 0
    li t4, 512
    bge t3, t4, bo_qua_diem  # Bỏ qua nếu y >= chiều cao màn hình
    
    # Tính địa chỉ pixel cho (x, y)
    li t4, CHIEU_RONG_MAN_HINH
    mul t4, t4, t3          # t4 = y * chiều rộng màn hình
    add t4, t4, t1          # Cộng x để có vị trí pixel chính xác
    addi t4, t4, 256        # Căn giữa tọa độ x trên màn hình
    slli t4, t4, 2          # Nhân với 4 (byte trên mỗi pixel)
    add t4, t4, t0          # Cộng địa chỉ cơ sở
    
    # Vẽ pixel tại địa chỉ đã tính
    sw s3, 0(t4)            # Lưu màu tại vị trí pixel

bo_qua_diem:
    addi t1, t1, 1          # Tăng tọa độ x
    ble t1, t2, vong_lap_ve   # Tiếp tục cho đến khi tất cả các điểm được vẽ
    
    # Nhắc hỏi người dùng có muốn vẽ đồ thị khác không
nhac_tiep_tuc:
    li a7, 50
    la a0, thong_bao_tiep_tuc
    ecall
    
    beqz a0, main           # Nếu người dùng chọn 'có', khởi động lại chương trình

    # Thoát chương trình nếu người dùng chọn 'không'
    li a7, 10
    ecall