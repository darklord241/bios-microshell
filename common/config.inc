; ===== SHARED CONTRACT - change only after telling all three of us =====
SHELL_ADDR    equ 0x8000     ; where the bootloader puts the shell in RAM
SHELL_SECTORS equ 16         ; sectors read from disk (16 x 512 = 8 KB max shell size)
LINE_MAX      equ 64         ; longest command line (including the final 0 byte)
