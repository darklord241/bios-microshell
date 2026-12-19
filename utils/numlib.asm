; ===== PERSON C: number helpers shared by the utilities =====
; Routines:
;   print_dec16      AX = value   print as unsigned decimal (no leading zeros)
;   print_hex16      AX = value   print as 4 uppercase hex digits
;   print_bin16      AX = value   print as 16 binary digits
;   parse_dec        SI = string  returns AX = value, SI past digits, CF=1 on error
;   parse_hex        SI = string  returns AX = value, SI past digits, CF=1 on error
; Internal helpers:
;   num_print_hex4   AL = nibble  print low nibble as 1 uppercase hex digit
;   num_print_hex8   AL = byte    print as 2 uppercase hex digits
;   num_skip_spaces  SI = string  advance SI past spaces

; print_dec16: AX = unsigned 16-bit value (preserves all registers)
print_dec16:
    push ax
    push bx
    push cx
    push dx
    mov bx, 10
    xor cx, cx
.div_loop:
    xor dx, dx
    div bx                  ; AX = quotient, DX = remainder (0..9)
    push dx
    inc cx
    test ax, ax
    jnz .div_loop
.print_loop:
    pop ax
    add al, '0'
    call print_char
    loop .print_loop
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; num_print_hex4: print low nibble of AL as uppercase hex (preserves all registers)
num_print_hex4:
    push ax
    and al, 0x0F
    add al, '0'
    cmp al, '9'
    jbe .out
    add al, 7               ; 'A' - ('9' + 1)
.out:
    call print_char
    pop ax
    ret

; num_print_hex8: print AL as 2 uppercase hex digits (preserves all registers)
num_print_hex8:
    push ax
    push cx
    mov cl, 4
    shr al, cl
    call num_print_hex4
    pop cx
    pop ax
    call num_print_hex4
    ret

; print_hex16: AX = 16-bit value, prints 4 uppercase hex digits (preserves all registers)
print_hex16:
    push ax
    xchg al, ah             ; high byte into AL
    call num_print_hex8
    xchg al, ah             ; low byte into AL
    call num_print_hex8
    pop ax
    ret

; print_bin16: AX = 16-bit value, prints 16 binary digits (preserves all registers)
print_bin16:
    push ax
    push bx
    push cx
    mov bx, ax
    mov cx, 16
.loop:
    shl bx, 1               ; MSB -> CF
    mov al, '0'
    adc al, 0               ; '0' + CF
    call print_char
    loop .loop
    pop cx
    pop bx
    pop ax
    ret

; num_skip_spaces: advance SI past any space characters (preserves other registers)
num_skip_spaces:
.loop:
    cmp byte [si], ' '
    jne .done
    inc si
    jmp .loop
.done:
    ret

; parse_dec: SI = text -> AX = unsigned 16-bit value, SI past digits
; CF = 0 on success; CF = 1 on error (empty, non-digit, or overflow > 65535)
parse_dec:
    push bx
    push cx
    push dx
    xor ax, ax
    mov bx, 10
    xor cx, cx              ; CL = digit count flag (0 = none seen yet)
.loop:
    mov dl, [si]
    cmp dl, '0'
    jb .done
    cmp dl, '9'
    ja .done
    sub dl, '0'
    mov cl, 1               ; at least one valid digit seen
    push dx                 ; save current digit (DL)
    mul bx                  ; DX:AX = AX * 10
    test dx, dx
    jnz .overflow_pop
    pop dx
    xor dh, dh
    add ax, dx
    jc .err
    inc si
    jmp .loop
.done:
    test cl, cl
    jz .err                 ; no digits parsed
    clc
    pop dx
    pop cx
    pop bx
    ret
.overflow_pop:
    pop dx
.err:
    stc
    pop dx
    pop cx
    pop bx
    ret

; parse_hex: SI = text -> AX = unsigned 16-bit value, SI past digits
; Accepts optional 0x/0X prefix and uppercase/lowercase hex digits.
; CF = 0 on success; CF = 1 on error (empty, invalid char, or overflow > 0xFFFF)
parse_hex:
    push bx
    push cx
    push dx
    xor ax, ax
    xor ch, ch              ; CH = 1 once at least one hex digit is parsed
    ; Check optional 0x / 0X prefix
    cmp byte [si], '0'
    jne .loop
    mov dl, [si+1]
    cmp dl, 'x'
    je .skip_prefix
    cmp dl, 'X'
    jne .loop
.skip_prefix:
    add si, 2
.loop:
    mov dl, [si]
    cmp dl, '0'
    jb .done
    cmp dl, '9'
    jbe .digit_09
    cmp dl, 'A'
    jb .done
    cmp dl, 'F'
    jbe .digit_AF
    cmp dl, 'a'
    jb .done
    cmp dl, 'f'
    ja .done
    sub dl, 'a' - 10
    jmp .accum
.digit_AF:
    sub dl, 'A' - 10
    jmp .accum
.digit_09:
    sub dl, '0'
.accum:
    mov ch, 1
    test ah, 0xF0           ; shifting left by 4 would overflow 16 bits
    jnz .err
    mov cl, 4
    shl ax, cl
    or al, dl
    inc si
    jmp .loop
.done:
    test ch, ch
    jz .err                 ; no hex digits parsed
    clc
    pop dx
    pop cx
    pop bx
    ret
.err:
    stc
    pop dx
    pop cx
    pop bx
    ret
