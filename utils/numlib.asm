; ===== PERSON C: number helpers shared by the utilities =====
; Planned (C writes these first, they are used by calc, mem, memdump and conv):
;   print_dec16   AX = value        print as unsigned decimal
;   print_hex16   AX = value        print as 4 hex digits
;   print_bin16   AX = value        print as 16 binary digits
;   parse_dec     SI = string       returns AX = value, SI after the number, CF set on error
