.data
array: .word 0x11223344     # Mảng 4 byte (word)
       .byte 0x55           # Byte tiếp theo
       .byte 0xAA

.text
.globl main
main:
    la t0, array        # t0 ← địa chỉ của array
    lw t1, 0(t0)        # t1 ← 0x11223344 (tải 4 byte)
    lb t2, 0(t0)        # t2 ← 0x44 (byte thấp nhất, có dấu)
    lb t3, 1(t0)        # t3 ← 0x33
   
    ecall
