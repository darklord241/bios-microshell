; ===== PERSON C: 'conv' command =====
; Usage: conv <number>  (decimal or 0x/0X-prefixed hex, 0..65535)
; Entry: SI = argument string (leading spaces stripped). Exit: RET.

cmd_conv:
    cmp byte [si], 0
    je .usage
    ; Detect 0x / 0X prefix to choose hex vs decimal parsing
    cmp byte [si], '0'
    jne .dec
    mov al, [si+1]
    cmp al, 'x'
    je .hex
    cmp al, 'X'
    je .hex
.dec:
    call parse_dec
    jmp .parsed
.hex:
    call parse_hex
.parsed:
    jc .invalid
    call num_skip_spaces
    cmp byte [si], 0
    jne .invalid

    mov bx, ax              ; save parsed value in BX

    mov si, conv_lbl_dec
    call print_str
    mov ax, bx
    call print_dec16
    call print_nl

    mov si, conv_lbl_hex
    call print_str
    mov ax, bx
    call print_hex16
    call print_nl

    mov si, conv_lbl_bin
    call print_str
    mov ax, bx
    call print_bin16
    call print_nl
    ret

.invalid:
    mov si, conv_msg_err
    call print_str
    ret

.usage:
    mov si, conv_msg_usage
    call print_str
    ret

conv_lbl_dec   db "DEC: ", 0
conv_lbl_hex   db "HEX: 0x", 0
conv_lbl_bin   db "BIN: ", 0
conv_msg_usage db "Usage: conv <dec|0xhex>", 13, 10, 0
conv_msg_err   db "Invalid number (expected 0..65535 or 0x0..0xFFFF).", 13, 10, 0
