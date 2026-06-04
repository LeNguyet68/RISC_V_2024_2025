.data
prompt_a:       .asciz "Nhap he so a: "   # Thong bao nhap he so a
prompt_b:       .asciz "Nhap he so b: "   # Thong bao nhap he so b
prompt_c:       .asciz "Nhap he so c: "   # Thong bao nhap he so c
prompt_color:   .asciz "Nhap ma mau (hex, vi du 0x00FFFF cho mau xanh ngoc): "  # Thong bao nhap ma mau
continue_msg:   .asciz "Ban co muon ve do thi khac khong?"   # Hoi nguoi dung co muon tiep tuc
error_int:      .asciz "Gia tri nhap khong hop le! Vui long nhap so nguyen.\n"   # Thong bao loi cho so nguyen khong hop le
error_hex:      .asciz "Ma mau khong hop le! Vui long nhap ma mau hex hop le (vi du 0x00FF0000).\n"  # Thong bao loi cho ma mau khong hop le
buffer:         .space 10    # Bo dem luu du lieu nhap tu nguoi dung

.eqv MAN_HINH 0x10010000  # Dia chi co so man hinh
.eqv CHIEU_RONG 512           # Chieu rong man hinh (pixel)
.eqv CHIEU_CAO 512          # Chieu cao man hinh (pixel)

# Cac mau dinh nghia san
.eqv DO 0xFF0000
.eqv XANH_LA 0x00FF00
.eqv XANH_DUONG 0x0000FF
.eqv TRANG 0xFFFFFF
.eqv VANG 0xFFFF00
.eqv DEN 0x000000

.text

main:
nhap_a:
    # Hien thi thong bao nhap he so a
    li a7, 4
    la a0, prompt_a
    ecall

    # Doc du lieu nhap
    li a7, 8
    la a0, buffer
    li a1, 20
    ecall

    # Kiem tra va chuyen doi chuoi thanh so nguyen
    jal kiem_tra_so_nguyen
    beqz a0, loi_so_a  # Neu du lieu khong hop le, chuyen den xu ly loi
    mv s0, a1               # Luu gia tri hop le vao s0
    j nhap_b                # Chuyen den nhap he so tiep theo

loi_so_a:
    # Hien thi thong bao loi
    li a7, 4
    la a0, error_int
    ecall
    j nhap_a  # Thu lai nhap he so a

nhap_b:
    # Hien thi thong bao nhap he so b
    li a7, 4
    la a0, prompt_b
    ecall

    li a7, 8
    la a0, buffer
    li a1, 20
    ecall

    # Kiem tra va chuyen doi chuoi thanh so nguyen
    jal kiem_tra_so_nguyen
    beqz a0, loi_so_b
    mv s1, a1               # Luu gia tri hop le vao s1
    j nhap_c                # Chuyen den nhap he so tiep theo

loi_so_b:
    # Hien thi thong bao loi
    li a7, 4
    la a0, error_int
    ecall
    j nhap_b  # Thu lai nhap he so b

nhap_c:
    # Hien thi thong bao nhap he so c
    li a7, 4
    la a0, prompt_c
    ecall

    li a7, 8
    la a0, buffer
    li a1, 20
    ecall

    # Kiem tra va chuyen doi chuoi thanh so nguyen
    jal kiem_tra_so_nguyen
    beqz a0, loi_so_c
    mv s2, a1               # Luu gia tri hop le vao s2
    j nhap_mau            # Chuyen den nhap mau

loi_so_c:
    # Hien thi thong bao loi
    li a7, 4
    la a0, error_int
    ecall
    j nhap_c  # Thu lai nhap he so c

nhap_mau:
    # Hien thi thong bao nhap ma mau
    li a7, 4
    la a0, prompt_color
    ecall

    li a7, 8
    la a0, buffer
    li a1, 20
    ecall

    # Kiem tra va chuyen doi ma mau hex
    jal kiem_tra_ma_mau
    beqz a0, loi_mau
    mv s3, a1               # Luu ma mau hop le vao s3
    j ve_truc             # Tien hanh ve do thi

loi_mau:
    # Hien thi thong bao loi
    li a7, 4
    la a0, error_hex
    ecall
    j nhap_mau           # Thu lai nhap mau

# Ham kiem tra so nguyen nhap vao
# Tra ve: a0 = 1 neu hop le, 0 neu khong hop le
#          a1 = gia tri so nguyen da chuyen doi
kiem_tra_so_nguyen:
    # Luu cac thanh ghi
    addi sp, sp, -12
    sw ra, 0(sp)
    sw s0, 4(sp)
    sw s1, 8(sp)

    la t0, buffer
    li t1, 0       # Khoi tao ket qua bang 0
    li t2, 0       # Khoi tao dau (0 = duong, 1 = am)
    lb t3, 0(t0)   # Doc ky tu dau tien

    # Kiem tra dau am
    li t4, '-'
    bne t3, t4, khong_am
    li t2, 1
    addi t0, t0, 1
    lb t3, 0(t0)

khong_am:
    # Xu ly cac chu so trong chuoi
xu_ly_chu_so:
    lb t3, 0(t0)
    beqz t3, ket_thuc_kiem_tra    # Ket thuc chuoi
    li t4, '\n'
    beq t3, t4, ket_thuc_kiem_tra # Xu ly ky tu xuong dong

    # Kiem tra ky tu co phai chu so (0-9)
    li t4, '0'
    blt t3, t4, so_khong_hop_le
    li t4, '9'
    bgt t3, t4, so_khong_hop_le

    # Chuyen doi ky tu thanh chu so
    addi t3, t3, -48
    li t4, 10
    mul t1, t1, t4
    add t1, t1, t3
    
    addi t0, t0, 1
    j xu_ly_chu_so

so_khong_hop_le:
    li a0, 0   # Du lieu khong hop le, tra ve 0
    j thoat_kiem_tra

ket_thuc_kiem_tra:
    # Ap dung dau (neu can)
    beqz t2, bo_qua_dau_am
    neg t1, t1  # Doi dau neu co dau am
bo_qua_dau_am:
    li a0, 1    # Du lieu hop le
    mv a1, t1   # Luu ket qua

thoat_kiem_tra:
    # Phuc hoi cac thanh ghi
    lw ra, 0(sp)
    lw s0, 4(sp)
    lw s1, 8(sp)
    addi sp, sp, 12
    ret

# Ham kiem tra ma mau hex
# Tra ve: a0 = 1 neu hop le, 0 neu khong hop le
#          a1 = gia tri hex da chuyen doi
kiem_tra_ma_mau:
    # Luu cac thanh ghi
    addi sp, sp, -12
    sw ra, 0(sp)
    sw s0, 4(sp)
    sw s1, 8(sp)

    la t0, buffer
    li t1, 0       # Khoi tao ket qua bang 0

    # Kiem tra tien to "0x"
    lb t2, 0(t0)
    li t3, '0'
    bne t2, t3, mau_khong_hop_le
    lb t2, 1(t0)
    li t3, 'x'
    bne t2, t3, mau_khong_hop_le
    addi t0, t0, 2

    # Xu ly cac ky tu hex (0-9, A-F, a-f)
    li t6, 6       # Gioi han 6 ky tu hex
xu_ly_hex:
    beqz t6, ket_thuc_kiem_tra_mau  # Dung sau 6 ky tu
    lb t2, 0(t0)
    beqz t2, mau_khong_hop_le    # Chuoi qua ngan
    
    # Chuyen doi ky tu hex
    li t3, '0'
    blt t2, t3, mau_khong_hop_le
    li t3, '9'
    ble t2, t3, chu_so_hex
    
    # Kiem tra ky tu A-F
    li t3, 'A'
    blt t2, t3, kiem_tra_thuong
    li t3, 'F'
    bgt t2, t3, kiem_tra_thuong
    addi t2, t2, -55        # Chuyen A-F thanh 10-15
    j hop_le_hex

kiem_tra_thuong:
    li t3, 'a'
    blt t2, t3, mau_khong_hop_le
    li t3, 'f'
    bgt t2, t3, mau_khong_hop_le
    addi t2, t2, -87        # Chuyen a-f thanh 10-15
    j hop_le_hex

chu_so_hex:
    addi t2, t2, -48        # Chuyen '0'-'9' thanh 0-9

hop_le_hex:
    slli t1, t1, 4          # Dich ket qua trai 4 bit
    or t1, t1, t2           # Ket hop ky tu hex
    addi t0, t0, 1           # Di chuyen den ky tu tiep theo
    addi t6, t6, -1          # Giam so ky tu con lai
    j xu_ly_hex

mau_khong_hop_le:
    li a0, 0   # Ma mau khong hop le, tra ve 0
    j thoat_kiem_tra_mau

ket_thuc_kiem_tra_mau:
    li a0, 1    # Ma mau hop le
    mv a1, t1   # Luu gia tri hex

thoat_kiem_tra_mau:
    # Phuc hoi cac thanh ghi
    lw ra, 0(sp)
    lw s0, 4(sp)
    lw s1, 8(sp)
    addi sp, sp, 12
    ret

#VE TRUC TOA DO
ve_truc:
    # Ve truc X (duong ngang o giua)
    li t0, MAN_HINH     # Dia chi co so man hinh
    li t1, CHIEU_RONG       # Chieu rong man hinh
    li t2, CHIEU_CAO      # Chieu cao man hinh
    li t3, TRANG              # Mau truc (trang)

    # Tinh hang giua cho truc Y
    srli t4, t2, 1           # t4 = chieu_cao/2 (y=chieu_cao/2 cho truc X)
    mul t4, t4, t1           # Nhan voi chieu rong man hinh
    slli t4, t4, 2           # Nhan voi 4 (byte tren moi pixel)
    add t4, t4, t0           # Cong dia chi co so cho truc X
    
    # Ve duong ngang cho truc X
    li t5, 0                 # Khoi tao bo dem
ve_truc_x:
    sw t3, 0(t4)            # Ve pixel
    addi t4, t4, 4          # Pixel tiep theo
    addi t5, t5, 1          # Tang bo dem
    blt t5, t1, ve_truc_x # Tiep tuc cho den khi du chieu rong

    # Ve truc Y (duong doc o giua)
    li t0, MAN_HINH    # Dat lai dia chi co so
    srli t4, t1, 1           # t4 = chieu_rong/2 cho truc Y
    slli t4, t4, 2           # Nhan voi 4 (byte tren moi pixel)
    add t4, t4, t0           # Cong dia chi co so cho truc Y
    
    # Ve duong doc cho truc Y
    li t5, 0                # Khoi tao bo dem
    li t6, CHIEU_RONG     # Chieu rong man hinh de tinh offset
    slli t6, t6, 2          # Nhan voi 4 (byte tren moi pixel)
ve_truc_y:
    sw t3, 0(t4)           # Ve pixel
    add t4, t4, t6         # Di chuyen xuong hang tiep theo (chieu_rong * 4)
    addi t5, t5, 1         # Tang bo dem
    blt t5, t2, ve_truc_y # Tiep tuc cho den khi du chieu cao

#VE DO THI y = ax² + bx + c
ve_do_thi:
    # Tham so: s0 = a (he so x²), s1 = b (he so x), s2 = c (hang so), s3 = mau
    li t0, MAN_HINH    # Dia chi co so man hinh
    li t1, -256             # Bat dau toa do x tu -256 (ben trai)
    li t2, 256              # Ket thuc toa do x tai 256 (ben phai)
    
vong_lap_ve:
    # Tinh y = ax² + bx + c
    li s9,25
    mul t3, t1, t1          # t3 = (x)²
   
    mul t3, t3, s0          # t3 = ax²
    mul t4, s1, t1          # t4 = bx
    add t3, t3, t4          # t3 = ax² + bx
    add t3, t3, s2          # t3 = ax² + bx + c
    div t3,t3,s9
    # Chuyen doi sang toa do man hinh (dao nguoc truc Y)
    neg t3, t3              # Dao nguoc gia tri y (do toa do man hinh nguoc)
    addi t3, t3, 256        # Can giua truc Y tren man hinh (chieu_cao/2)
    
    # Dam bao y nam trong gioi han man hinh
    li t4, 0
    blt t3, t4, bo_qua_diem  # Bo qua neu y < 0
    li t4, 512
    bge t3, t4, bo_qua_diem  # Bo qua neu y >= chieu cao man hinh
    
    # Tinh dia chi pixel cho (x, y)
    li t4, CHIEU_RONG
    mul t4, t4, t3          # t4 = y * chieu_rong
    add t4, t4, t1          # Cong x de lay vi tri pixel dung
    addi t4, t4, 256        # Can giua toa do x tren man hinh
    slli t4, t4, 2          # Nhan voi 4 (byte tren moi pixel)
    add t4, t4, t0          # Cong dia chi co so
    
    # Ve pixel tai dia chi da tinh
    sw s3, 0(t4)            # Luu mau tai vi tri pixel

bo_qua_diem:
    addi t1, t1, 1          # Tang toa do x
    ble t1, t2, vong_lap_ve   # Tiep tuc cho den khi ve het tat ca cac diem
    
    # Hoi nguoi dung co muon ve do thi khac
hoi_tiep_tuc:
    li a7, 50
    la a0, continue_msg
    ecall
    
    beqz a0, main           # Neu nguoi dung chon 'yes', bat dau lai chuong trinh

    # Thoat chuong trinh neu nguoi dung chon 'no'
    li a7, 10
    ecall