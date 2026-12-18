; ===== PERSON B: built-in commands =====
cmd_help:
    mov bx, cmd_table
.l:
    cmp byte [bx], 0
    je .done
    mov si, bx
    call print_str
    mov al, ' '
    call print_char
.sk:
    cmp byte [bx], 0
    je .e
    inc bx
    jmp .sk
.e:
    add bx, 3
    jmp .l
.done:
    call print_nl
    ret

cmd_clear:
    call cls
    ret

cmd_reboot:
    jmp 0xFFFF:0x0000        ; jump to the CPU reset vector, the BIOS restarts
