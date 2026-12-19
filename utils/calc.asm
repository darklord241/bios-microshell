; ===== PERSON C: 'calc' command =====
; Usage: calc <num1> <op> <num2>  (supports spaced "12 + 5" and unspaced "12+5")
; Operators: +, -, *, / on unsigned 16-bit integers (0..65535).
; Entry: SI = argument string (leading spaces stripped). Exit: RET.

cmd_calc:
    cmp byte [si], 0
    je .usage

    call parse_dec
    jc .bad_syntax
    mov bx, ax              ; BX = num1

    call num_skip_spaces
    mov dl, [si]            ; DL = operator
    cmp dl, '+'
    je .op_ok
    cmp dl, '-'
    je .op_ok
    cmp dl, '*'
    je .op_ok
    cmp dl, '/'
    jne .bad_syntax
.op_ok:
    inc si
    call num_skip_spaces

    call parse_dec
    jc .bad_syntax
    mov cx, ax              ; CX = num2

    call num_skip_spaces
    cmp byte [si], 0
    jne .bad_syntax

    ; Perform operation
    mov ax, bx
    cmp dl, '+'
    je .do_add
    cmp dl, '-'
    je .do_sub
    cmp dl, '*'
    je .do_mul

    ; Division: BX / CX
    test cx, cx
    jz .div_zero
    xor dx, dx
    div cx                  ; AX = quotient, DX = remainder
    call print_dec16
    test dx, dx
    jz .done_nl
    mov si, calc_msg_rem
    call print_str
    mov ax, dx
    call print_dec16
    mov al, ')'
    call print_char
    jmp .done_nl

.do_add:
    add ax, cx
    jc .overflow
    jmp .print_res

.do_sub:
    sub ax, cx
    jc .underflow
    jmp .print_res

.do_mul:
    mul cx                  ; DX:AX = AX * CX
    test dx, dx
    jnz .overflow

.print_res:
    call print_dec16
.done_nl:
    call print_nl
    ret

.div_zero:
    mov si, calc_msg_div0
    call print_str
    ret

.overflow:
    mov si, calc_msg_ovf
    call print_str
    ret

.underflow:
    mov si, calc_msg_udf
    call print_str
    ret

.bad_syntax:
    mov si, calc_msg_err
    call print_str
    ret

.usage:
    mov si, calc_msg_usage
    call print_str
    ret

calc_msg_usage db "Usage: calc <n1> <+|-|*|/> <n2>", 13, 10, 0
calc_msg_err   db "Error: invalid syntax or number (0..65535).", 13, 10, 0
calc_msg_div0  db "Error: division by zero.", 13, 10, 0
calc_msg_ovf   db "Error: unsigned 16-bit overflow.", 13, 10, 0
calc_msg_udf   db "Error: unsigned underflow.", 13, 10, 0
calc_msg_rem   db " (rem ", 0
