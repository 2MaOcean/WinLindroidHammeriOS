.RECIPEPREFIX := >
CC ?= gcc
LD ?= ld

CFLAGS := -m32 -ffreestanding -fno-pie -fno-stack-protector -fno-builtin -Wall -Wextra -O2 -Iinclude
LDFLAGS := -m elf_i386 -T linker.ld

# 自动收集 kernel/ 下的 C 源文件，新增 .c 无需改 Makefile
CSRC := $(wildcard kernel/*.c)
COBJ := $(patsubst kernel/%.c,build/%.o,$(CSRC))
AOBJ := build/boot.o build/gdt.asm.o build/interrupt.asm.o
OBJS := $(AOBJ) $(COBJ)

all: build/wlhios-kernel.elf

build:
>mkdir -p build

build/%.o: kernel/%.c | build
>$(CC) $(CFLAGS) -c $< -o $@

build/%.asm.o: boot/%.asm | build
>nasm -f elf32 $< -o $@

build/%.o: boot/%.S | build
>$(CC) -m32 -c $< -o $@

build/wlhios-kernel.elf: $(OBJS) linker.ld
>$(LD) $(LDFLAGS) -o $@ $(OBJS)

iso: build/wlhios-kernel.elf
>mkdir -p build/iso/boot/grub
>cp build/wlhios-kernel.elf build/iso/boot/wlhios-kernel.elf
>cp grub/grub.cfg build/iso/boot/grub/grub.cfg
>grub-mkrescue -o build/wlhios.iso build/iso

run: iso
>qemu-system-i386 -cdrom build/wlhios.iso -serial stdio -display none -monitor none -no-reboot

clean:
>rm -rf build

.PHONY: all iso run clean
