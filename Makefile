NASM  ?= nasm
QEMU  ?= qemu-system-i386
SRC   := $(shell find shell utils hw common -name '*.asm' -o -name '*.inc')

all: build/os.img

build/boot.bin: boot/boot.asm common/config.inc
	@mkdir -p build
	$(NASM) -f bin -I . $< -o $@
	@test $$(stat -c %s $@) -eq 512 || (echo "boot.bin must be exactly 512 bytes"; exit 1)

build/shell.bin: $(SRC)
	@mkdir -p build
	$(NASM) -f bin -I . shell/shell.asm -o $@

build/os.img: build/boot.bin build/shell.bin
	cat build/boot.bin build/shell.bin > $@
	truncate -s 1440K $@        # pad to a 1.44 MB floppy so the BIOS sees a normal geometry

run: build/os.img
	$(QEMU) -drive file=build/os.img,format=raw,if=floppy

run-curses: build/os.img        # text-only window, works without a GUI
	$(QEMU) -drive file=build/os.img,format=raw,if=floppy -display curses

debug: build/os.img             # starts paused, waits for GDB on port 1234
	$(QEMU) -drive file=build/os.img,format=raw,if=floppy -s -S

gdb:
	gdb -ex "set architecture i8086" -ex "target remote localhost:1234" -ex "break *0x7c00" -ex "continue"

clean:
	rm -rf build

.PHONY: all run run-curses debug gdb clean
