; bootloader (512-byte boot sector)

; 16 bits instructions 
[bits 16]
; tells assembler this code is loaded at this mem location 
[org 0x7C00]
%include "common/config.inc"

start:
	cli ; clears the interrupt flag 
	; segment registers because they hold the segment part of a memory address in real mode.
    xor ax, ax ; initialises ax to 0 | ax is a general purpose register 
    ; syntax mov dest, src 
	mov ds, ax	; data segment to 0 
    mov es, ax	; extra segment to 0 
    mov ss, ax	; stack segment to 0 
    mov sp, 0x7C00 ; stack pointer | stack grows downward from just below this code
    sti	;re enables the interrupt 
    cld  
    mov [boot_drive], dl    ; BIOS passes the boot drive number in DL | boot drive no. is the particular storage device

	; this msg boot and all r labels given in the bottom
	move si, msg_boot
	call print ; this is function declared below 

    mov si, msg_drive ; again label | defn given at end 
    call print
    mov al, [boot_drive]
    call print_hex8
    mov si, msg_crlf
    call print

    xor ax, ax              ; INT 13h AH=0: reset disk controller
    mov dl, [boot_drive]
    int 0x13

    mov byte [retries], 3
.read:
    xor ax, ax
    mov es, ax
    mov bx, SHELL_ADDR      ; ES:BX = 0000:8000
    mov ah, 0x02            ; INT 13h AH=2: read sectors
    mov al, SHELL_SECTORS
    mov ch, 0               ; cylinder 0
    mov cl, 2               ; first sector = 2 (sector 1 is this boot sector)
    mov dh, 0               ; head 0
    mov dl, [boot_drive]
    int 0x13
    jnc loaded

    mov [disk_status], ah
    dec byte [retries]
    jz disk_error

    xor ah, ah              ; reset the disk system before retrying
    mov dl, [boot_drive]
    int 0x13
    jmp .read

loaded:
    mov dl, [boot_drive]
    jmp 0x0000:SHELL_ADDR   ; hand control to the micro-shell

disk_error:
    mov si, msg_err
    call print
    mov al, [disk_status]
    call print_hex8
    mov si, msg_err_end
    call print
.halt:
    cli
    hlt
    jmp .halt

print_hex8:                 ; AL = byte to print
    push ax
    mov ah, al
    shr al, 4
    call print_hex_nibble
    pop ax
    and al, 0x0F
    call print_hex_nibble
    ret

print_hex_nibble:           ; AL = value from 0 to 15
    cmp al, 9
    jbe .digit
    add al, 'A' - 10
    jmp .emit
.digit:
    add al, '0'
.emit:
    mov ah, 0x0E
    xor bx, bx
    int 0x10
    ret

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
msg_drive  db "Boot drive: 0x", 0
msg_err    db "Disk read failed (BIOS AH=0x", 0
msg_err_end db ")", 13, 10, 0
msg_crlf   db 13, 10, 0
boot_drive db 0
disk_status db 0
retries    db 0

times 510-($-$$) db 0
dw 0xAA55
