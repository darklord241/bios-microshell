; INT 1Ch is called by the BIOS timer handler. The counter starts at zero when
; uptime is first executed and continues while the shell remains resident.
cmd_uptime:
    call uptime_install

    pushf
    cli
    mov ax, [uptime_ticks]
    mov dx, [uptime_ticks+2]
    popf
    mov [uptime_ticks_copy], ax
    mov [uptime_ticks_copy+2], dx

    call uptime_ticks_to_seconds

    mov si, msg_uptime
    call print_str
    mov ax, [uptime_seconds]
    mov dx, [uptime_seconds+2]
    call uptime_print_u32
    mov si, msg_seconds
    call print_str
    ret

uptime_install:
    pushf
    cli
    cmp byte [uptime_installed], 0
    jne .done

    mov ax, [0x70]           ; INT 1Ch offset
    mov [uptime_old_vector], ax
    mov ax, [0x72]           ; INT 1Ch segment
    mov [uptime_old_vector+2], ax
    mov word [0x70], uptime_int1c
    mov word [0x72], 0
    mov byte [uptime_installed], 1
.done:
    popf
    ret

uptime_int1c:
    pushf
    push ax
    push ds
    push cs
    pop ds
    add word [uptime_ticks], 1
    adc word [uptime_ticks+2], 0
    pop ds
    pop ax
    popf
    jmp far [cs:uptime_old_vector]

; Convert uptime_ticks_copy (32-bit ticks) to uptime_seconds.
; seconds = (ticks * 10) / 182, the integer approximation of ticks / 18.2.
uptime_ticks_to_seconds:
    mov word [uptime_remainder], 0
    mov word [uptime_quotient], 0
    mov word [uptime_quotient+2], 0

    mov ax, [uptime_ticks_copy]
    mov dx, [uptime_ticks_copy+2]
    mov cx, 32
.div_loop:
    shl ax, 1
    rcl dx, 1
    rcl word [uptime_remainder], 1
    shl word [uptime_quotient], 1
    rcl word [uptime_quotient+2], 1
    cmp word [uptime_remainder], 182
    jb .div_next
    sub word [uptime_remainder], 182
    or word [uptime_quotient], 1
.div_next:
    dec cx
    jnz .div_loop

    ; seconds = quotient * 10
    mov ax, [uptime_quotient]
    mov cx, 10
    mul cx
    mov [uptime_seconds], ax
    mov bx, dx
    mov ax, [uptime_quotient+2]
    mul cx
    add bx, ax
    adc dx, 0
    mov [uptime_seconds+2], bx

    ; seconds += remainder * 10 / 182
    mov ax, [uptime_remainder]
    mul cx
    mov cx, 182
    div cx
    add [uptime_seconds], ax
    adc word [uptime_seconds+2], 0
    ret

; Private formatter for uptime while Person C's print_dec16 is unavailable.
; Input: DX:AX = unsigned 32-bit value.
uptime_print_u32:
    mov [uptime_value], ax
    mov [uptime_value+2], dx
    mov byte [uptime_digit_count], 0
    or ax, dx
    jnz .extract
    mov al, '0'
    call print_char
    ret
.extract:
    mov ax, [uptime_value]
    mov dx, [uptime_value+2]
    mov word [uptime_digit_quotient], 0
    mov word [uptime_digit_quotient+2], 0
    mov word [uptime_remainder], 0
    mov cx, 32
.divide_loop:
    shl ax, 1
    rcl dx, 1
    rcl word [uptime_remainder], 1
    shl word [uptime_digit_quotient], 1
    rcl word [uptime_digit_quotient+2], 1
    cmp word [uptime_remainder], 10
    jb .divide_next
    sub word [uptime_remainder], 10
    or word [uptime_digit_quotient], 1
.divide_next:
    dec cx
    jnz .divide_loop

    push word [uptime_remainder]
    inc byte [uptime_digit_count]
    mov ax, [uptime_digit_quotient]
    mov dx, [uptime_digit_quotient+2]
    mov [uptime_value], ax
    mov [uptime_value+2], dx
    or ax, dx
    jnz .extract
.emit:
    pop ax
    add al, '0'
    call print_char
    dec byte [uptime_digit_count]
    jnz .emit
    ret

msg_uptime             db "Uptime: ", 0
msg_seconds            db " seconds", 13, 10, 0
uptime_old_vector      dw 0, 0
uptime_ticks           dd 0
uptime_ticks_copy      dd 0
uptime_quotient        dd 0
uptime_seconds         dd 0
uptime_value           dd 0
uptime_digit_quotient  dd 0
uptime_remainder       dw 0
uptime_digit_count     db 0
uptime_installed       db 0
