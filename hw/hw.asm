; ===== PERSON A: hardware-level demos =====
; Each command should show one way software reaches hardware:
;   uptime  - hook the timer interrupt (INT 08h / IRQ0) and count ticks
;   vidtest - write characters straight into video memory at B800:0000 (memory-mapped I/O)
;   keytest - read the keyboard controller directly with IN AL, 60h (port I/O)
%include "hw/uptime.asm"
%include "hw/vidtest.asm"
%include "hw/keytest.asm"
