.eqv KEY_CODE 0xFFFF0004      # Đọc ký tự từ bàn phím
.eqv KEY_READY 0xFFFF0000     # Kiểm tra sẵn sàng của bàn phím
.eqv DISPLAY_CODE 0xFFFF000C  # Ghi ký tự lên màn hình
.eqv DISPLAY_READY 0xFFFF0008 # Kiểm tra sẵn sàng của màn hình
.data
exit_str: .asciiz "exit"      # Chuỗi thoát chương trình
star_char: .byte '*'          # Ký tự thay thế cho ký tự không hợp lệ
.text
main:
    li a0, KEY_CODE
    li a1, KEY_READY
    li s0, DISPLAY_CODE
    li s1, DISPLAY_READY
    la s3, exit_str
    lb t6, star_char           # Ký tự '*' lưu vào t6
    li s2, 0                   # Bộ đếm trạng thái "exit"
loop:
WaitForKey:
    lw t1, 0(a1)
    beqz t1, WaitForKey    
ReadKey:
    lw t0, 0(a0)            
CheckExit:
    add t3, s3, s2
    lb t4, 0(t3)
    beq t0, t4, MatchedExit
    li s2, 0                 
    lb t4, 0(s3)
    beq t0, t4, SetExitState
    j ProcessChar
MatchedExit:
    addi s2, s2, 1          
    li t5, 4
    beq s2, t5, ExitProgram 
    j ProcessChar
SetExitState:
    li s2, 1
    j ProcessChar
ProcessChar:
    mv t5, t0              
    # Kiểm tra có phải chữ thường ('a' → 'z')
    li t1, 'a'
    li t2, 'z'
    blt t0, t1, CheckUpper  
    bgt t0, t2, CheckUpper  
    addi t0, t0, -32       # Chuyển chữ thường → chữ hoa
    j DisplayChar

CheckUpper:
    li t1, 'A'
    li t2, 'Z'
    blt t0, t1, CheckDigit  
    bgt t0, t2, CheckDigit  
    addi t0, t0, 32    # Chuyển chữ hoa → chữ thường
    j DisplayChar
CheckDigit:
    li t1, '0'
    li t2, '9'
    blt t0, t1, SetStar    
    bgt t0, t2, SetStar    
    mv t0, t5              
    j DisplayChar
SetStar:
    mv t0, t6             
DisplayChar:
WaitForDisplay:
    lw t1, 0(s1)
    beqz t1, WaitForDisplay

ShowKey:
    sw t0, 0(s0)         
    j loop
ExitProgram:
    li a7, 10
    ecall
