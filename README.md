# x86 Bootloader and Real-Mode Micro-Shell (ADLD PBL CS - F)

## One-time setup (WSL Ubuntu)
    sudo apt update
    sudo apt install -y nasm qemu-system-x86 gdb make git

## Everyday commands
    make            # build build/os.img
    make run        # boot it in QEMU (window)
    make run-curses # boot it in QEMU inside the terminal (if no window appears)
    make debug      # start QEMU paused, then in a 2nd terminal:  make gdb
    make gdb        # connect GDB to QEMU on localhost:1234
    make clean

## Implemented commands
Person A:

    uptime          # elapsed timer ticks converted to seconds
    vidtest         # direct character/attribute writes to B8000h video memory
    keytest         # direct keyboard-controller scan-code capture; press Esc to exit

Person B shell built-ins:

    help
    clear
    reboot

Person C utility names are registered by the starter project. Their implementations
and shared number-conversion routines are separate Person C work.

See docs/hardware.md for the real-mode, interrupt, video-memory and keyboard
controller implementation details.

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
