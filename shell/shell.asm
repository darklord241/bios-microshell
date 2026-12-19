; ===== PERSON B: micro-shell core =====
; Loaded at 0x8000 by the bootloader. Everything is %included into this one file,
; so NASM builds a single shell.bin and no linker is needed.
[bits 16]
%include "common/config.inc"
[org SHELL_ADDR]

shell_start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti
    cld
    call cls
    mov si, msg_banner
    call print_str
main_loop:
    mov si, msg_prompt
    call print_str
    call read_line
    call dispatch
    jmp main_loop

%include "shell/io.asm"          ; B: print_char, print_str, print_nl, cls, read_line
%include "shell/strings.asm"     ; B: strlen, strcmp, strcmp_nocase, to_lower
%include "shell/dispatch.asm"    ; B: finds the command in cmd_table and calls it
%include "shell/builtins.asm"    ; B: help, clear, reboot, echo
%include "utils/utils.asm"       ; C: calc, date, mem, memdump, conv + number helpers
%include "hw/hw.asm"             ; A: uptime, vidtest, keytest (hardware-level demos)

; ---- command table: name, 0, handler address. Ends with a single 0 byte. ----
cmd_table:
    db "help", 0
    dw cmd_help
    db "clear", 0
    dw cmd_clear
    db "reboot", 0
    dw cmd_reboot
    db "echo", 0
    dw cmd_echo
%include "utils/commands.inc"    ; C's entries
%include "hw/commands.inc"       ; A's entries
    db 0

msg_banner  db "x86 micro-shell (16-bit real mode)", 13, 10, "Type 'help' for commands.", 13, 10, 0
msg_prompt  db "> ", 0
msg_unknown db "Unknown command. Type 'help'.", 13, 10, 0
msg_todo    db "Not implemented yet.", 13, 10, 0
line_buf    times LINE_MAX db 0

times SHELL_SECTORS*512-($-$$) db 0   ; pads the shell; build fails if it grows past the limit
