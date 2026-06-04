.data
prompt_a:       .asciz "Nhap he so a: "
prompt_b:       .asciz "Nhap he so b: "
prompt_c:       .asciz "Nhap he so c: "
prompt_color:   .asciz "Nhap ma mau (hex, vi du 0x00FFFF): "
prompt_zoom:    .asciz "Nhap he so zoom (1-8): "
prompt_xoffset: .asciz "Nhap dich chuyen X (-100 to 100): "
prompt_yoffset: .asciz "Nhap dich chuyen Y (-100 to 100): "
continue_msg:   .asciz "Ban co muon ve do thi khac? (0: Khong, 1: Co): "
error_int:      .asciz "Gia tri nhap khong hop le! Vui long nhap lai.\n"
error_hex:      .asciz "Ma mau khong hop le! Vi du hop le: 0x00FF00\n"
buffer:         .space 32

.eqv MAN_HINH 0x10010000
.eqv CHIEU_RONG 512
.eqv CHIEU_CAO 512
.eqv TRANG 0xFFFFFF
.eqv DEN 0x000000

.text
.globl main

main:
    # Nhập hệ số a
nhap_a:
    li a7, 4
    la a0, prompt_a
    ecall
    jal nhap_so_nguyen
    beqz a0, loi_nhap_a
    mv s0, a1  # Lưu a vào s0
    j nhap_b

loi_nhap_a:
    li a7, 4
    la a0, error_int
    ecall
    j nhap_a

nhap_b:
    # Nhập hệ số b (tương tự a)
    li a7, 4
    la a0, prompt_b
    ecall
    jal nhap_so_nguyen
    beqz a0, loi_nhap_b
    mv s1, a1  # Lưu b vào s1
    j nhap_c

loi_nhap_b:
    li a7, 4
    la a0, error_int
    ecall
    j nhap_b

nhap_c:
    # Nhập hệ số c (tương tự a)
    li a7, 4
    la a0, prompt_c
    ecall
    jal nhap_so_nguyen
    beqz a0, loi_nhap_c
    mv s2, a1  # Lưu c vào s2
    j nhap_mau

loi_nhap_c:
    li a7, 4
    la a0, error_int
    ecall
    j nhap_c

nhap_mau:
    # Nhập mã màu
    li a7, 4
    la a0, prompt_color
    ecall
    jal nhap_ma_mau
    beqz a0, loi_nhap_mau
    mv s3, a1  # Lưu màu vào s3
    j nhap_zoom

loi_nhap_mau:
    li a7, 4
    la a0, error_hex
    ecall
    j nhap_mau

nhap_zoom:
    # Nhập hệ số zoom
    li a7, 4
    la a0, prompt_zoom
    ecall
    jal nhap_so_nguyen
    beqz a0, loi_nhap_zoom
    # Giới hạn zoom từ 1-8
    li t0, 1
    blt a1, t0, loi_nhap_zoom
    li t0, 8
    bgt a1, t0, loi_nhap_zoom
    mv s4, a1  # Lưu zoom vào s4
    j nhap_xoffset

loi_nhap_zoom:
    li a7, 4
    la a0, error_int
    ecall
    j nhap_zoom

nhap_xoffset:
    # Nhập dịch chuyển X
    li a7, 4
    la a0, prompt_xoffset
    ecall
    jal nhap_so_nguyen
    beqz a0, loi_nhap_xoffset
    # Giới hạn từ -100 đến 100
    li t0, -100
    blt a1, t0, loi_nhap_xoffset
    li t0, 100
    bgt a1, t0, loi_nhap_xoffset
    mv s5, a1  # Lưu X offset vào s5
    j nhap_yoffset

loi_nhap_xoffset:
    li a7, 4
    la a0, error_int
    ecall
    j nhap_xoffset

nhap_yoffset:
    # Nhập dịch chuyển Y
    li a7, 4
    la a0, prompt_yoffset
    ecall
    jal nhap_so_nguyen
    beqz a0, loi_nhap_yoffset
    # Giới hạn từ -100 đến 100
    li t0, -100
    blt a1, t0, loi_nhap_yoffset
    li t0, 100
    bgt a1, t0, loi_nhap_yoffset
    mv s6, a1  # Lưu Y offset vào s6
    j ve_do_thi

loi_nhap_yoffset:
    li a7, 4
    la a0, error_int
    ecall
    j nhap_yoffset

ve_do_thi:
    # Vẽ trục tọa độ
    jal ve_truc_toa_do
    
    # Vẽ đồ thị hàm số
    li t0, MAN_HINH
    li t1, -512          # Bắt đầu từ x = -512
    li t2, 512           # Kết thúc tại x = 512

vong_lap_ve:
    # Tính x' = (x / zoom) + x_offset
    div t3, t1, s4       # Chia cho zoom factor
    add t3, t3, s5       # Cộng với x_offset
    
    # Tính y = a*x'² + b*x' + c + y_offset
    mul t4, t3, t3       # x'²
    mul t4, t4, s0       # a*x'²
    mul t5, s1, t3       # b*x'
    add t4, t4, t5       # a*x'² + b*x'
    add t4, t4, s2       + c
    add t4, t4, s6       # + y_offset
    
    # Chuyển đổi tọa độ màn hình
    neg t4, t4           # Đảo ngược trục Y
    addi t4, t4, 256     # Dịch vào giữa
    
    # Kiểm tra giới hạn màn hình
    li t5, 0
    blt t4, t5, bo_qua_diem
    li t5, 511
    bgt t4, t5, bo_qua_diem
    
    # Tính địa chỉ pixel
    addi t5, t1, 512     # x_màn_hình = x + 512
    li t6, 512
    mul t6, t6, t4       # y * CHIEU_RONG
    add t6, t6, t5       # + x
    slli t6, t6, 2       # Nhân 4 (bytes/pixel)
    add t6, t6, t0       # Địa chỉ pixel
    
    sw s3, 0(t6)         # Vẽ điểm

bo_qua_diem:
    addi t1, t1, 1       # Tăng x
    ble t1, t2, vong_lap_ve

    # Hỏi có vẽ đồ thị mới không
    li a7, 4
    la a0, continue_msg
    ecall
    li a7, 5
    ecall
    beqz a0, ket_thuc
    j main

ket_thuc:
    li a7, 10
    ecall

# ============ CÁC HÀM PHỤ TRỢ ============

nhap_so_nguyen:
    # Nhập chuỗi và chuyển thành số nguyên
    li a7, 8
    la a0, buffer
    li a1, 32
    ecall
    
    # Kiểm tra và chuyển đổi
    la t0, buffer
    li t1, 0       # Kết quả
    li t2, 0       # Dấu (0 = +, 1 = -)
    lb t3, 0(t0)
    
    # Kiểm tra dấu âm
    li t4, '-'
    bne t3, t4, kt_so_duong
    li t2, 1
    addi t0, t0, 1
    lb t3, 0(t0)

kt_so_duong:
    # Kiểm tra từng ký tự
    li t5, 10      # Hệ số 10
chuyen_doi:
    lb t3, 0(t0)
    beqz t3, kt_hop_le
    li t4, '\n'
    beq t3, t4, kt_hop_le
    
    # Kiểm tra chữ số
    li t4, '0'
    blt t3, t4, loi_so
    li t4, '9'
    bgt t3, t4, loi_so
    
    # Chuyển thành số
    addi t3, t3, -48
    mul t1, t1, t5
    add t1, t1, t3
    
    addi t0, t0, 1
    j chuyen_doi

kt_hop_le:
    # Áp dụng dấu
    beqz t2, tra_ve_so
    neg t1, t1
tra_ve_so:
    li a0, 1
    mv a1, t1
    ret

loi_so:
    li a0, 0
    ret

nhap_ma_mau:
    # Nhập chuỗi mã màu hex
    li a7, 8
    la a0, buffer
    li a1, 32
    ecall
    
    # Kiểm tra định dạng 0x...
    la t0, buffer
    lb t1, 0(t0)
    li t2, '0'
    bne t1, t2, loi_mau_hex
    lb t1, 1(t0)
    li t2, 'x'
    bne t1, t2, loi_mau_hex
    addi t0, t0, 2
    
    # Chuyển đổi hex
    li t1, 0       # Kết quả
    li t3, 6       # Tối đa 6 ký tự hex
chuyen_hex:
    beqz t3, kt_mau_hop_le
    lb t2, 0(t0)
    beqz t2, kt_mau_hop_le
    li t4, '\n'
    beq t2, t4, kt_mau_hop_le
    
    # Kiểm tra 0-9
    li t4, '0'
    blt t2, t4, kt_chu_hoa
    li t4, '9'
    ble t2, t4, la_so
    j kt_chu_hoa

la_so:
    addi t2, t2, -48
    j luu_hex

kt_chu_hoa:
    li t4, 'A'
    blt t2, t4, kt_chu_thuong
    li t4, 'F'
    bgt t2, t4, kt_chu_thuong
    addi t2, t2, -55
    j luu_hex

kt_chu_thuong:
    li t4, 'a'
    blt t2, t4, loi_mau_hex
    li t4, 'f'
    bgt t2, t4, loi_mau_hex
    addi t2, t2, -87

luu_hex:
    slli t1, t1, 4
    or t1, t1, t2
    addi t0, t0, 1
    addi t3, t3, -1
    j chuyen_hex

kt_mau_hop_le:
    li a0, 1
    mv a1, t1
    ret

loi_mau_hex:
    li a0, 0
    ret

ve_truc_toa_do:
    # Vẽ trục X (ngang)
    li t0, MAN_HINH
    li t1, CHIEU_RONG
    li t2, CHIEU_CAO
    li t3, TRANG
    
    # Tính vị trí giữa (y = 256)
    li t4, 256
    mul t4, t4, t1
    slli t4, t4, 2
    add t4, t4, t0
    
    # Vẽ đường ngang
    li t5, 0
ve_truc_x:
    sw t3, 0(t4)
    addi t4, t4, 4
    addi t5, t5, 1
    blt t5, t1, ve_truc_x
    
    # Vẽ trục Y (dọc)
    li t0, MAN_HINH
    li t4, 256      # Vị trí giữa X
    slli t4, t4, 2
    add t4, t4, t0
    
    # Vẽ đường dọc
    li t5, 0
    li t6, CHIEU_RONG
    slli t6, t6, 2
ve_truc_y:
    sw t3, 0(t4)
    add t4, t4, t6
    addi t5, t5, 1
    blt t5, t2, ve_truc_y
    
    ret