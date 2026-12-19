; ===== PERSON B: built-in commands =====
HELP_COL equ 10

cmd_echo:
    call print_str
    call print_nl
    ret

cmd_help:
    mov bx, cmd_table
.entry:
    cmp byte [bx], 0
    je .done
    mov si, bx
    call print_str
    mov si, bx
    call help_lookup
    test si, si
    jz .no_desc
    push si
    mov al, ' '
    call print_char
    mov al, ' '
    call print_char
    pop si
    call print_str
.no_desc:
    call print_nl
.skip_name:
    cmp byte [bx], 0
    je .skip_done
    inc bx
    jmp .skip_name
.skip_done:
    add bx, 3
    jmp .entry
.done:
    ret

help_lookup:
    push bx
    mov bx, help_table
.next:
    cmp byte [bx], 0
    je .none
    mov di, bx
    call strcmp
    je .found
.skip_name:
    cmp byte [bx], 0
    je .skip_desc_start
    inc bx
    jmp .skip_name
.skip_desc_start:
    inc bx
.skip_desc:
    cmp byte [bx], 0
    je .next_entry
    inc bx
    jmp .skip_desc
.next_entry:
    inc bx
    jmp .next
.found:
    cmp byte [bx], 0
    je .got_desc
    inc bx
    jmp .found
.got_desc:
    inc bx
    mov si, bx
    pop bx
    ret
.none:
    xor si, si
    pop bx
    ret

cmd_clear:
    call cls
    ret

cmd_reboot:
    jmp 0xFFFF:0x0000

help_table:
    db "help", 0
    db "show this list", 0
    db "clear", 0
    db "clear the screen", 0
    db "reboot", 0
    db "restart the computer", 0
    db "echo", 0
    db "print the arguments", 0
    db "calc", 0
    db "integer calculator", 0
    db "date", 0
    db "show the current date and time", 0
    db "mem", 0
    db "show the memory info", 0
    db "memdump", 0
    db "dump memory at an address", 0
    db "conv", 0
    db "convert a number to base 2/8/10/16", 0
    db "uptime", 0
    db "show elapsed uptime since first invocation", 0
    db "vidtest", 0
    db "write characters to video memory", 0
    db "keytest", 0
    db "read the keyboard controller (Esc exits)", 0
    db 0
