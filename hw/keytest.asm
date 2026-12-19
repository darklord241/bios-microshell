cmd_keytest:
    mov si, msg_keytest
    call print_str

    pushf
    cli
    pop word [keytest_saved_flags]
    mov byte [keytest_head], 0
    mov byte [keytest_tail], 0
    mov byte [keytest_extended], 0

    mov ax, [0x24]           ; temporarily replace the BIOS INT 09h handler
    mov [keytest_old_vector], ax
    mov ax, [0x26]
    mov [keytest_old_vector+2], ax
    mov word [0x24], keytest_irq1
    mov word [0x26], 0
    sti

.next:
    cli
    mov al, [keytest_head]
    cmp al, [keytest_tail]
    jne .have_code
    sti
    hlt
    jmp .next

.have_code:
    xor bx, bx
    mov bl, [keytest_tail]
    mov al, [keytest_queue+bx]
    inc bl
    and bl, 0x3F
    mov [keytest_tail], bl
    sti
    mov [keytest_scan], al

    cmp al, 0xE0
    je .prefix
    cmp al, 0xE1
    je .prefix

    mov al, [keytest_extended]
    mov [keytest_was_extended], al
    cmp al, 0
    je .extended_done
    dec al
    mov [keytest_extended], al
.extended_done:
    mov si, msg_scan_code
    call print_str
    mov al, [keytest_scan]
    call keytest_print_hex8
    test byte [keytest_scan], 0x80
    jnz .break_code
    mov si, msg_make
    call print_str
    jmp .code_done
.break_code:
    mov si, msg_break
    call print_str
.code_done:
    call print_nl
    cmp byte [keytest_scan], 0x01
    jne .next
    cmp byte [keytest_was_extended], 0
    jne .next
    jmp .exit

.prefix:
    cmp al, 0xE0
    jne .e1_prefix
    mov byte [keytest_extended], 1
    jmp .prefix_print
.e1_prefix:
    mov byte [keytest_extended], 2
.prefix_print:
    mov si, msg_scan_code
    call print_str
    mov al, [keytest_scan]
    call keytest_print_hex8
    mov si, msg_prefix
    call print_str
    call print_nl
    jmp .next

.exit:
    cli
    mov ax, [keytest_old_vector]
    mov [0x24], ax
    mov ax, [keytest_old_vector+2]
    mov [0x26], ax
    push word [keytest_saved_flags]
    popf
    ret

; IRQ1 captures scan codes while keytest is active, preventing BIOS INT 09h
; from consuming port 60h before the test can inspect it.
keytest_irq1:
    push ax
    push bx
    push ds
    xor ax, ax
    mov ds, ax
    in al, 0x64
    test al, 0x01
    jz .ack
    in al, 0x60
    mov ah, al
    xor bx, bx
    mov bl, [keytest_head]
    mov al, bl
    inc al
    and al, 0x3F
    cmp al, [keytest_tail]
    je .ack                  ; drop input rather than overwrite unread data
    mov [keytest_queue+bx], ah
    mov [keytest_head], al
.ack:
    mov al, 0x20
    out 0x20, al             ; acknowledge IRQ1 on the master PIC
    pop ds
    pop bx
    pop ax
    iret

; AL = byte to print as two hexadecimal digits.
keytest_print_hex8:
    push ax
    mov ah, al
    shr al, 4
    call keytest_print_nibble
    pop ax
    and al, 0x0F
    call keytest_print_nibble
    ret

keytest_print_nibble:
    cmp al, 9
    jbe .digit
    add al, 'A' - 10
    jmp .emit
.digit:
    add al, '0'
.emit:
    call print_char
    ret

msg_keytest       db "Press keys to show scan codes; Esc exits.", 13, 10, 0
msg_scan_code     db "Scan code: 0x", 0
msg_make          db " make", 0
msg_break         db " break", 0
msg_prefix        db " prefix", 0
keytest_old_vector dw 0, 0
keytest_queue     times 64 db 0
keytest_head      db 0
keytest_tail      db 0
keytest_scan      db 0
keytest_extended  db 0
keytest_was_extended db 0
keytest_saved_flags dw 0
