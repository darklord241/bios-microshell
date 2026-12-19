; ===== PERSON C: 'mem' command =====
; Reports conventional memory size in KB via BIOS INT 12h.
; Entry: SI = argument string. Exit: RET.

cmd_mem:
    int 0x12                ; AX = conventional memory in KB
    mov si, mem_msg_pre
    call print_str
    call print_dec16
    mov si, mem_msg_post
    call print_str
    ret

mem_msg_pre  db "Conventional memory: ", 0
mem_msg_post db " KB", 13, 10, 0
