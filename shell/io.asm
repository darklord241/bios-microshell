; ===== PERSON B: basic input/output through BIOS =====
; print_char: AL = character          (preserves all registers)
print_char:
    push ax
    push bx
    mov ah, 0x0E
    mov bx, 0x0007
    int 0x10
    pop bx
    pop ax
    ret

; print_str: SI = zero-terminated string
print_str:
    push ax
    push si
.next:
    lodsb
    test al, al
    jz .done
    call print_char
    jmp .next
.done:
    pop si
    pop ax
    ret

print_nl:
    push ax
    mov al, 13
    call print_char
    mov al, 10
    call print_char
    pop ax
    ret

cls:                         ; setting text mode again clears the screen
    push ax
    mov ax, 0x0003
    int 0x10
    pop ax
    ret

; read_line: reads a line from the keyboard into line_buf (zero-terminated)
read_line:
    mov di, line_buf
    xor cx, cx
.key:
    xor ah, ah
    int 0x16                 ; BIOS keyboard read, AL = ASCII
    cmp al, 13
    je .done
    cmp al, 8
    je .back
    cmp al, 32
    jb .key
    cmp cx, LINE_MAX-1
    jae .key
    stosb
    inc cx
    call print_char
    jmp .key
.back:
    test cx, cx
    jz .key
    dec di
    dec cx
    mov al, 8
    call print_char
    mov al, ' '
    call print_char
    mov al, 8
    call print_char
    jmp .key
.done:
    mov byte [di], 0
    call print_nl
    ret
