cmd_vidtest:
    push es
    mov ax, 0xB800
    mov es, ax
    xor di, di
    mov si, msg_vidtest
.write:
    lodsb
    test al, al
    jz .done
    mov ah, 0x0F
    stosw
    jmp .write
.done:
    pop es
    ret

msg_vidtest db "VIDTEST: direct B800h video memory OK", 0
