.eqv IN_ADDRESS_HEXA_KEYBOARD 0xFFFF0012
.eqv OUT_ADDRESS_HEXA_KEYBOARD 0xFFFF0014
.data
 message: .asciz "Key scan code: "
 newline: .asciz "\n"
# -----------------------------------------------------------------
# MAIN Procedure
# -----------------------------------------------------------------
.text
main:
 # Load the interrupt service routine address to the UTVEC register
 la t0, handler
 csrrs zero, utvec, t0

 # Set the UEIE (User External Interrupt Enable) bit in UIE register
 li t1, 0x100
 csrrs zero, uie, t1 # uie - ueie bit (bit 8)
 # Set the UIE (User Interrupt Enable) bit in USTATUS register
 csrrsi zero, ustatus, 1 # ustatus - enable uie (bit 0)
 # Enable the interrupt of keypad of Digital Lab Sim
 li t1, IN_ADDRESS_HEXA_KEYBOARD
 li t3, 0x80 # bit 7 = 1 to enable interrupt
 sb t3, 0(t1)
 # ---------------------------------------------------------
 # Loop to print a sequence numbers
 # ---------------------------------------------------------
 xor s0, s0, s0 # count = s0 = 0
loop:
 addi s0, s0, 1 # count = count + 1
prn_seq:
 addi a7, zero, 1
 add a0, s0, zero # Print auto sequence number
 ecall
 addi a7, zero, 11
 li a0, '\n' # Print EOL
 ecall
sleep:
 addi a7, zero, 32
 li a0, 300 # Sleep 300 ms
 ecall
 j loop
end_main:

# -----------------------------------------------------------------
# Interrupt service routine
# -----------------------------------------------------------------
handler:
 # Saves the context
 addi sp, sp, -16
 sw a0, 0(sp)
 sw a7, 4(sp)
 sw t1, 8(sp)
 sw t2, 12(sp)

 # Handles the interrupt
prn_msg:
 addi a7, zero, 4
 la a0, message
 ecall

scan_all_rows:
 li t1, IN_ADDRESS_HEXA_KEYBOARD
 li t2, OUT_ADDRESS_HEXA_KEYBOARD
 li t3, 0x1   # Bắt đầu quét từ hàng đầu tiên (0x1 -> 0x2 -> 0x4 -> 0x8)

row_loop:
 sb t3, 0(t1)   # Gửi tín hiệu quét hàng hiện tại
 lb a0, 0(t2)   # Đọc mã phím bấm

 bnez a0, print_key # Nếu có phím bấm, in mã phím

next_row:
 slli t3, t3, 1  # Dịch trái để quét hàng tiếp theo
 li t4, 0x10
 blt t3, t4, row_loop # Nếu t3 < 0x10, tiếp tục vòng lặp

 j interrupt_end # Quay lại kết thúc ngắt nếu không có phím nào được nhấn trong lần quét này

print_key:
 li a7, 34      # In mã phím bấm ở hệ hexa
 ecall

 li a7, 11
 li a0, '\n'
 ecall

 li a0, 100    # Ngủ 100ms (có thể không cần thiết trong ISR)
 li a7, 32
 ecall

 j next_row    # Tiếp tục quét các hàng còn lại sau khi in

interrupt_end:
 # Re-enable keypad interrupt (assuming bit 7 is the enable bit)
 li t1, IN_ADDRESS_HEXA_KEYBOARD
 li t3, 0x80
 sb t3, 0(t1)

 # Restores the context
 lw t2, 12(sp)
 lw t1, 8(sp)
 lw a7, 4(sp)
 lw a0, 0(sp)
 addi sp, sp, 16
 # Back to the main procedure
 uret