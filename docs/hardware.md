# Hardware implementation

This document describes the hardware access used by this bootloader and micro-shell.

## A. x86 real mode

The shell executes in 16-bit real mode. General-purpose registers are 16-bit
(`AX`, `BX`, `CX`, `DX`, `SI`, `DI`, `BP`, and `SP`). `CS`, `DS`, `ES`, and `SS`
hold segment values. The stack is initialized by the shell at `SS:SP = 0000:7C00`.

Real mode computes a physical address as:

`physical = (segment << 4) + offset`

The bootloader is linked at `org 0x7C00` and is executed as `0000:7C00`. It loads
the shell at segment `0000`, offset `8000h`, so the shell's physical address is
`0x0000 * 16 + 0x8000 = 0x8000`.

## B. Boot process

The BIOS loads the 512-byte boot sector from the selected drive to physical
address `00007C00h` and jumps to `0000:7C00`. The final two bytes are `55 AA`,
which the BIOS recognizes as a boot signature.

The bootloader saves BIOS's `DL` boot-drive value, initializes `DS`, `ES`, `SS`,
and `SP`, prints diagnostics, resets INT 13h disk state, and reads 16 sectors
starting at cylinder 0, head 0, sector 2. It writes the shell at `ES:BX =
0000:8000`. A failed read is retried three times after an INT 13h reset. After
three failures, it prints the BIOS AH status as hexadecimal and halts.

Successful reads end with a far jump to `0000:8000`, handing control to the
shell.

## C. Interrupts

Real mode stores an interrupt vector as a four-byte pair in the Interrupt Vector
Table: a 16-bit offset followed by a 16-bit segment. INT 1Ch uses address
`0000:0070h` and INT 09h uses address `0000:0024h`.

### Timer and uptime

The BIOS timer interrupt, IRQ0/INT 08h, is normally invoked at approximately
18.2 Hz. The uptime command replaces INT 1Ch, saves the old four-byte vector,
increments a 32-bit tick counter, and chains to the old handler with:

`jmp far [cs:uptime_old_vector]`

The counter starts at zero when `uptime` is first executed. It does not reset on
later uptime calls. The shell reads it with interrupts disabled, then converts
ticks to seconds as `(ticks * 10) / 182`.

The interrupt handler saves/restores AX and DS and uses `pushf`/`popf` to protect
its flags. It performs only the counter increment and does not print or perform
division. No printing routine is called from interrupt context.

### Keyboard IRQ1

The keytest command temporarily replaces the INT 09h vector. Its IRQ1 handler
checks the keyboard-controller status port before reading port 60h, places scan
codes in a 64-byte queue, and sends `20h` to master-PIC port `20h` as the IRQ1
EOI. It restores DS, AX, and BX and returns with IRET.

The queue never overwrites unread data. It drops a code when it is full.
Interrupt flags are restored when keytest exits, and the original INT 09h vector
is installed again.

## D. Video memory

Text-mode memory begins at physical address `0xB8000`. In real mode it is
addressed as `B800:0000`.

Each character cell uses two bytes:

- byte 0: character
- byte 1: text attribute

`vidtest` loads ES with `B800h`, DI with `0000h`, and writes character/attribute
words with `STOSW`. Its test is confined to the beginning of the text screen and
uses attribute `0x0F` (bright foreground on a black background). It does not use
BIOS INT 10h character printing.

## E. Keyboard controller

Port `60h` carries keyboard-controller data. Port `64h` reports controller
status; keytest tests status bit 0 (output buffer full) before executing `IN AL,
60h`.

A QEMU/BIOS keyboard test supplies PC-style scan codes. The high bit marks a break code:

- make code: for example `01h` for Esc
- break code: for example `81h` for Esc

The low-status demonstration handles E0 and E1 prefix bytes. E0 is tracked for
the following code; E1 is tracked across the following two bytes. Esc exits only
for a non-prefixed make code `01h`, not for `81h` or an extended-code variant.
This is a scan-code demonstration, not a complete keyboard protocol decoder.

## F. Hardware access methods

This project uses all three common x86 hardware-access styles:

- **BIOS interrupts:** the bootloader uses INT 13h disk services and INT 10h
  printing; the shell also uses BIOS INT 16h for input.
- **Memory-mapped I/O:** `vidtest` writes directly to `B800:0000`.
- **Port-mapped I/O:** `keytest` uses `IN` on ports `60h` and `64h` and `OUT`
  on the PIC port `20h`.
