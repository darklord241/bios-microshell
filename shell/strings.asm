; ===== PERSON B: string helpers =====
; All routines assume DS = ES = 0 and operate on zero-terminated byte strings.

strlen:
    push si
    xor cx, cx
.loop:
    lodsb
    test al, al
    jz .done
    inc cx
    jmp .loop
.done:
    pop si
    ret

strcmp:
    push si
    push di
.loop:
    lodsb
    cmp al, [di]
    jne .out
    inc di
    test al, al
    jnz .loop
.out:
    pop di
    pop si
    ret

strcmp_nocase:
    push si
    push di
.loop:
    mov al, [si]
    call to_lower
    mov ah, al
    mov al, [di]
    call to_lower
    cmp ah, al
    jne .out
    test al, al
    jz .out
    inc si
    inc di
    jmp .loop
.out:
    pop di
    pop si
    ret

to_lower:
    cmp al, 'A'
    jb .done
    cmp al, 'Z'
    ja .done
    add al, 32
.done:
    ret
