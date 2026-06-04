.data
buffer:      .space 256
array:       .space 256       # max 64 số nguyên
msg:         .asciz "Nhap mang so nguyen: "
result_msg:  .asciz "Cap co tong nho nhat la: "
space:       .byte ' '
newline:     .asciz "\n"

.text
    # In msg
    li a7, 4
    la a0, msg
    ecall
    # Đọc chuỗi số
    li a7, 8
    la a0, buffer
    li a1, 256
    ecall
    la t0, buffer       # con trỏ chuỗi đầu vào
    la s0, array        # con trỏ mảng để lưu số 
    li s1, 0            # tạm chứa số đang tạo
    li s2, 0            # dấu âm (0: dương, 1: âm)
    li s3, 0            # số lượng phần tử
parse_loop:
    lb t1, 0(t0)
    beq t1, zero, end_parse   # kết thúc chuỗi null
    li t2, 32
    beq t1, t2, save_number   # gặp space thì lưu số
    li t2, 10
    beq t1, t2, save_number   # gặp newline thì lưu số
    li t2, 45         # ký tự '-'
    beq t1, t2, mark_negative
    # nếu là số:
    li t2, '0'
    li t3, '9'
    blt t1, t2, next_char
    bgt t1, t3, next_char
    # chuyển ký tự số sang số
    addi t1, t1, -48  #con trỏ hiện tại phải trừ đi 48
    li  s4,10    
    mul s1, s1, s4  #lấy các hàng đơn vị cho các số trên 2 chữ số
    add s1, s1, t1  #cộng tổng ra số hoàn chỉnh
    j next_char
mark_negative:
    li s2, 1
    j next_char
save_number:
 beq s2, zero, store_pos #nếu s2 = 0 =>là số dương=>nhảy đến lưu            
 sub s1,zero,s1  # nếu s2 = 1 (có dấu âm) => đổi dấu s1
store_pos:
    sw s1, 0(s0)     # lưu s1 vào vị trí s0 (mảng)
    addi s0, s0, 4    # trỏ đến char tiếp theo trong mảng
    li s1, 0               #reset về 0 để đọc số tiếp theo
    li s2, 0               #reset dấu
    addi s3, s3, 1   # tăng số lượng phần tử đã lưu 
    j next_char
next_char:
    addi t0, t0, 1  # tăng con trỏ lên 1
    j parse_loop
end_parse:
    # tìm cặp có tổng nhỏ nhất
    la t0, array     # t0: con trỏ đến đầu mảng
    lw t1, 0(t0)      # t1 = phần tử đầu tiên
    lw t2, 4(t0)      # t2 = phần tử thứ hai
    add t3, t1, t2   # t3:min=t1+t2
    mv t4, t0          # t4: lưu con trỏ phần tử đầu của cặp min
    li t5, 1              # i = 1
loop_find:
    addi t5, t5, 1    # tăng i
    bge t5, s3, print_result  # nếu i >= s3 thì hết mảng => in kết quả
    addi t0, t0, 4    # t0 trỏ sang phần tử tiếp theo
    lw t1, 0(t0)       # phần tử thứ i
    lw t2, 4(t0)        # phần tử thứ i+1
    add t6, t1, t2    #tổng mới
    blt t6, t3, update_min  #nếu tổng mới<min=>tổng mới sẽ là new min=>update min
    j loop_find  # ngược lại thì tiếp tục vòng lặp
update_min:
    mv t3, t6   #t3=giá trị new min
    mv t4, t0   #t4 chứa địa chỉ new min
    j loop_find
print_result:
    li a7, 4
    la a0, result_msg
    ecall
    lw a0, 0(t4)   #in phần tử thứ nhất
    li a7, 1
    ecall
    li a7, 11
    li a0, 32       # in dấu cách
    ecall
    lw a0, 4(t4) #in phần tử thứ hai
    li a7, 1
    ecall
    li a7, 4
    la a0, newline
    ecall
    li a7, 10
    ecall