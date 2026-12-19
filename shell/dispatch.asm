; ===== PERSON B: command dispatcher =====
dispatch:
    push si
    mov si, line_buf
.skip_lead:
    cmp byte [si], ' '
    jne .first
    inc si
    jmp .skip_lead
.first:
    cmp byte [si], 0
    je .ret

    mov di, si
.find_end:
    mov al, [di]
    test al, al
    jz .have_end
    cmp al, ' '
    je .have_end
    inc di
    jmp .find_end
.have_end:
    push ax
    mov byte [di], 0
    mov bp, di
    mov bx, cmd_table
.next:
    cmp byte [bx], 0
    je .unknown
    mov di, bx
    call strcmp_nocase
    je .match
.skip_name:
    cmp byte [bx], 0
    je .skip_done
    inc bx
    jmp .skip_name
.skip_done:
    add bx, 3
    jmp .next
.match:
    mov di, bx
.find_nul:
    cmp byte [di], 0
    je .got_handler
    inc di
    jmp .find_nul
.got_handler:
    mov bx, [di+1]
    pop ax
    mov [bp], al
    test al, al
    jz .no_args
    mov si, bp
    inc si
.skip_args:
    cmp byte [si], ' '
    jne .call_handler
    inc si
    jmp .skip_args
.no_args:
    mov si, bp
.call_handler:
    cld
    call bx
    pop si
    ret
.unknown:
    pop ax
    mov [bp], al
    mov si, msg_unknown
    call print_str
    pop si
    ret
.ret:
    pop si
    ret

; next_arg:
;   Input: SI points into a zero-terminated string.
;   Output: CF=1 and DI=SI when no word remains.
;   CF=0, DI points to the NUL-terminated next word, and SI points to the
;   byte following that word. Leading spaces are skipped.
next_arg:
.na_skip:
    cmp byte [si], ' '
    jne .na_check
    inc si
    jmp .na_skip
.na_check:
    cmp byte [si], 0
    je .na_none
    mov di, si
.na_word:
    cmp byte [si], 0
    je .na_last
    cmp byte [si], ' '
    je .na_split
    inc si
    jmp .na_word
.na_split:
    mov byte [si], 0
    inc si
    clc
    ret
.na_last:
    clc
    ret
.na_none:
    mov di, si
    stc
    ret
