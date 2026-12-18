# x86 Bootloader and Real-Mode Micro-Shell (ADLD PBL CS - F)

## One-time setup (WSL Ubuntu)
    sudo apt update
    sudo apt install -y nasm qemu-system-x86 gdb make git

## Everyday commands
    make            # build build/os.img
    make run        # boot it in QEMU (window)
    make run-curses # boot it in QEMU inside the terminal (if no window appears)
    make debug      # start QEMU paused, then in a 2nd terminal:  make gdb
    make clean

## Who owns what
| Person | Folders |
|---|---|
| A | boot/, hw/, Makefile, docs/ |
| B | shell/ |
| C | utils/ |
common/config.inc is shared: change it only after telling the others.

## Handler contract (every command)
Entry: SI = argument string (zero-terminated). Exit: RET. Any general register may change.
Available helpers from B: print_char (AL), print_str (SI), print_nl.
Available helpers from C (once written): print_dec16, print_hex16, print_bin16, parse_dec.
