; ===== PERSON B: command dispatcher =====
; Handler contract (everyone follows this):
;   on entry  SI = pointer to the arguments (zero-terminated, leading spaces skipped; "" if none)
;             DS = ES = SS = 0, direction flag clear
;   on exit   just RET. Handlers may change any general register.
dispatch:
    mov si, line_buf
.sp:
    cmp byte [si], ' '
    jne .sp_done
    inc si
    jmp .sp
.sp_done:
    cmp byte [si], 0
    je .ret                  ; empty line
    mov bx, cmd_table
.next:
    cmp byte [bx], 0
    je .unknown
    mov di, bx               ; DI walks the table name
    push si                  ; SI walks the typed word
.cmp:
    mov al, [di]
    mov ah, [si]
    cmp ah, ' '
    jne .nz
    xor ah, ah               ; a space ends the typed command word
.nz:
    cmp al, ah
    jne .nomatch
    test al, al
    jz .match
    inc di
    inc si
    jmp .cmp
.nomatch:
    pop si
.skipname:
    cmp byte [bx], 0
    je .skipdone
    inc bx
    jmp .skipname
.skipdone:
    add bx, 3                ; the 0 byte + 2-byte handler address
    jmp .next
.match:
    add sp, 2                ; drop the saved SI
    mov bx, [di+1]           ; handler address
.args:
    cmp byte [si], ' '
    jne .go
    inc si
    jmp .args
.go:
    call bx
.ret:
    ret
.unknown:
    mov si, msg_unknown
    call print_str
    ret
