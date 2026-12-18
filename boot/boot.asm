; ===== PERSON A: bootloader (512-byte boot sector) =====
[bits 16]
[org 0x7C00]
%include "common/config.inc"

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00          ; stack grows downward from just below this code
    sti
    cld
    mov [boot_drive], dl    ; BIOS passes the boot drive number in DL

    mov si, msg_boot
    call print

    xor ax, ax              ; INT 13h AH=0: reset disk controller
    mov dl, [boot_drive]
    int 0x13

    mov ah, 0x02            ; INT 13h AH=2: read sectors
    mov al, SHELL_SECTORS
    mov ch, 0               ; cylinder 0
    mov cl, 2               ; first sector = 2 (sector 1 is this boot sector)
    mov dh, 0               ; head 0
    mov dl, [boot_drive]
    mov bx, SHELL_ADDR      ; ES:BX = 0000:8000
    int 0x13
    jc disk_error

    mov dl, [boot_drive]
    jmp 0x0000:SHELL_ADDR   ; hand control to the micro-shell

disk_error:
    mov si, msg_err
    call print
.halt:
    cli
    hlt
    jmp .halt

print:                      ; SI = zero-terminated string
    lodsb
    test al, al
    jz .done
    mov ah, 0x0E
    xor bx, bx
    int 0x10
    jmp print
.done:
    ret

msg_boot   db "Booting micro-shell...", 13, 10, 0
msg_err    db "Disk read error", 13, 10, 0
boot_drive db 0

times 510-($-$$) db 0
dw 0xAA55
