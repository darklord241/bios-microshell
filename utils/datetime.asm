; ===== PERSON C: 'date' command =====
; Reads RTC date (INT 1Ah AH=04h) and time (INT 1Ah AH=02h), converts BCD,
; and prints "YYYY-MM-DD HH:MM:SS".
; Entry: SI = argument string. Exit: RET.

cmd_date:
    clc
    mov ah, 0x04            ; BIOS RTC read date
    int 0x1A
    jc .err
    push cx                 ; CH = century (BCD), CL = year (BCD)
    push dx                 ; DH = month (BCD), DL = day (BCD)

    clc
    mov ah, 0x02            ; BIOS RTC read time
    int 0x1A
    jc .err_pop
    mov bx, cx              ; BH = hours (BCD), BL = minutes (BCD)
    mov si, dx              ; high byte of SI = seconds (BCD)

    pop dx                  ; restore month/day
    pop cx                  ; restore century/year

    ; Print YYYY-MM-DD
    mov al, ch
    call dt_print_bcd
    mov al, cl
    call dt_print_bcd
    mov al, '-'
    call print_char
    mov al, dh
    call dt_print_bcd
    mov al, '-'
    call print_char
    mov al, dl
    call dt_print_bcd

    mov al, ' '
    call print_char

    ; Print HH:MM:SS
    mov al, bh
    call dt_print_bcd
    mov al, ':'
    call print_char
    mov al, bl
    call dt_print_bcd
    mov al, ':'
    call print_char
    mov dx, si
    mov al, dh
    call dt_print_bcd

    call print_nl
    ret

.err_pop:
    add sp, 4
.err:
    mov si, dt_msg_err
    call print_str
    ret

; dt_print_bcd: print packed BCD byte in AL as two decimal ASCII digits
dt_print_bcd:
    push ax
    push cx
    mov ah, al
    mov cl, 4
    shr al, cl
    add al, '0'
    call print_char
    mov al, ah
    and al, 0x0F
    add al, '0'
    call print_char
    pop cx
    pop ax
    ret

dt_msg_err db "Error: RTC unavailable.", 13, 10, 0
