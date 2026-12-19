; ===== PERSON B: basic input/output through BIOS =====
; print_char: AL = character          (preserves general-purpose registers)
print_char:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push bp
    mov ah, 0x0E
    mov bx, 0x0007
    int 0x10
    pop bp
    pop di
    pop si
    pop dx
    pop cx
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
    push bp
    push di
    push si
    push dx
    push cx
    push bx
    push ax
    mov ax, 0x0003
    int 0x10
    pop ax
    pop bx
    pop cx
    pop dx
    pop si
    pop di
    pop bp
    ret

; read_line: reads a line from the keyboard into line_buf.
;   Entry:  none.
;   Exit:   line_buf holds the typed text, always zero-terminated.
;   Uses:   AX, CX, SI, DI (main loop does not depend on them afterwards).
; Rules:
;   - Enter (13) finishes the line.
;   - Backspace (8) erases one character and never moves before the start.
;   - Only printable ASCII 32..126 is stored, at most LINE_MAX-1 characters.
;   - Control characters, extended keys (AL=0, scan code in AH) and bytes
;     above 126 are ignored, so they can never overrun or corrupt the buffer.
;   - Up/Down arrows recall entries from the small command history.
read_line:
    cld
    mov di, line_buf
    xor cx, cx
    mov byte [hist_pos], 0
.key:
    xor ah, ah
    int 0x16
    test al, al
    jz .extended
    cmp al, 13
    je .done
    cmp al, 8
    je .back
    cmp al, 32
    jb .key
    cmp al, 126
    ja .key
    cmp cx, LINE_MAX-1
    jae .key
    stosb
    inc cx
    mov byte [hist_pos], 0
    call print_char
    jmp .key
.extended:
    cmp ah, 0x48
    je .hist_up
    cmp ah, 0x50
    je .hist_down
    jmp .key
.hist_up:
    mov al, [hist_pos]
    cmp al, [hist_count]
    jae .key
    inc al
    mov [hist_pos], al
    jmp .hist_show
.hist_down:
    mov al, [hist_pos]
    test al, al
    jz .key
    dec al
    mov [hist_pos], al
    jmp .hist_show
.hist_show:
    test cx, cx
    jz .hist_erased
.hist_erase:
    mov al, 8
    call print_char
    mov al, ' '
    call print_char
    mov al, 8
    call print_char
    loop .hist_erase
.hist_erased:
    mov al, [hist_pos]
    test al, al
    jz .hist_blank
    mov al, [hist_next]
    sub al, [hist_pos]
    and al, HIST_COUNT-1
    xor ah, ah
    shl ax, 6
    add ax, hist_buf
    mov si, ax
    mov di, line_buf
    xor cx, cx
.hist_copy:
    cmp cx, LINE_MAX-1
    jae .hist_copy_done
    lodsb
    test al, al
    jz .hist_copy_done
    stosb
    inc cx
    jmp .hist_copy
.hist_copy_done:
    mov byte [di], 0
    mov si, line_buf
    call print_str
    jmp .key
.hist_blank:
    mov byte [line_buf], 0
    mov di, line_buf
    xor cx, cx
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
    mov byte [hist_pos], 0
    jmp .key
.done:
    mov byte [di], 0
    call print_nl
    test cx, cx
    jz .ret
    mov si, line_buf
.check_nonspace:
    lodsb
    test al, al
    jz .ret
    cmp al, ' '
    je .check_nonspace
    mov al, [hist_next]
    xor ah, ah
    shl ax, 6
    add ax, hist_buf
    mov di, ax
    mov si, line_buf
.hist_store:
    lodsb
    stosb
    test al, al
    jnz .hist_store
    mov al, [hist_next]
    inc al
    and al, HIST_COUNT-1
    mov [hist_next], al
    mov al, [hist_count]
    cmp al, HIST_COUNT
    jae .ret
    inc al
    mov [hist_count], al
.ret:
    ret

HIST_COUNT equ 4
hist_buf times HIST_COUNT*LINE_MAX db 0
hist_count db 0
hist_next db 0
hist_pos db 0
