; ===== PERSON C: 'memdump' command =====
; Usage: memdump <hex_offset>  (e.g., memdump 7C00 or memdump 0x7DC0)
; Read-only dump of 64 bytes (4 rows x 16 bytes) from segment 0.
; Entry: SI = argument string (leading spaces stripped). Exit: RET.

cmd_memdump:
    cmp byte [si], 0
    je .usage

    call parse_hex
    jc .invalid
    call num_skip_spaces
    cmp byte [si], 0
    jne .invalid

    mov bx, ax              ; BX = current row offset in segment 0
    cmp bx, 0xFFC0
    ja .invalid             ; 64-byte range would cross the 16-bit offset boundary
    mov dx, 4               ; 4 rows of 16 bytes = 64 bytes
.row:
    ; Print 4-digit hex address and ": "
    mov ax, bx
    call print_hex16
    mov si, mdump_sep
    call print_str

    ; Print 16 hex bytes
    mov si, bx
    mov cx, 16
.hex_loop:
    lodsb
    call num_print_hex8
    mov al, ' '
    call print_char
    loop .hex_loop

    ; Print 16 ASCII characters inside |...|
    mov al, '|'
    call print_char
    mov si, bx
    mov cx, 16
.asc_loop:
    lodsb
    cmp al, 0x20
    jb .nonprint
    cmp al, 0x7E
    jbe .print_ch
.nonprint:
    mov al, '.'
.print_ch:
    call print_char
    loop .asc_loop
    mov al, '|'
    call print_char
    call print_nl

    add bx, 16
    dec dx
    jnz .row
    ret

.invalid:
    mov si, mdump_msg_err
    call print_str
    ret

.usage:
    mov si, mdump_msg_usage
    call print_str
    ret

mdump_sep       db ": ", 0
mdump_msg_usage db "Usage: memdump <hex_offset>", 13, 10, 0
mdump_msg_err   db "Invalid hex offset (expected 0000..FFC0).", 13, 10, 0
