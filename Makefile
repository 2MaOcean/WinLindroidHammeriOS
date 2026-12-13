.RECIPEPREFIX := >
CC ?= gcc
LD ?= ld
NASM ?= nasm

CFLAGS := -m32 -ffreestanding -fno-pie -fno-stack-protector -fno-builtin -Wall -Wextra -O2 -Iinclude -Ibuild
LDFLAGS := -m elf_i386 -T linker.ld

# 自动收集 kernel/ 下的 C 源文件，新增 .c 无需改 Makefile
# v0.6.12: 头文件全依赖(此前 version.h 改动不触发重编,banner/ver 混代)
HDRS := $(wildcard include/*.h)
CSRC := $(wildcard kernel/*.c)
COBJ := $(patsubst kernel/%.c,build/%.o,$(CSRC))
AOBJ := build/boot.o build/gdt.asm.o build/interrupt.asm.o build/enter_user.asm.o build/switch_task.asm.o build/proc.asm.o
OBJS := $(AOBJ) $(COBJ) build/pkgs.tar.o

all: build/wlhios-kernel.elf

build:
>mkdir -p build

# 内核 C 源
build/%.o: kernel/%.c $(HDRS) | build
>$(CC) $(CFLAGS) -c $< -o $@

# user.c 内嵌用户程序二进制（生成头必须先于编译产出；依赖在下方双程序规则处声明）

# P3 ELF loader 演示程序：标准 ELF32 可执行 → 内嵌头 → RAMFS /bin/hello.elf
build/hello_elf.o: user/hello_elf.S | build
>$(NASM) -f elf32 -o $@ $<
build/hello.elf: build/hello_elf.o | build
>$(LD) -m elf_i386 -Ttext=0x00400000 -e _start -s -o $@ build/hello_elf.o
build/hello_elf_bin.h: build/hello.elf | build
>python3 tools/bin2h.py build/hello.elf hello_elf_bin > $@

# P3 第二个 ELF 程序（证明 loader 可复制扩展）
build/echo_elf.o: user/echo_elf.S | build
>$(NASM) -f elf32 -o $@ $<
build/echo.elf: build/echo_elf.o | build
>$(LD) -m elf_i386 -Ttext=0x00400000 -e _start -s -o $@ build/echo_elf.o
build/echo_elf_bin.h: build/echo.elf | build
>python3 tools/bin2h.py build/echo.elf echo_elf_bin > $@

# v0.6.19 抢占/异常回收演示程序（广义 P3）
build/spin_elf.o: user/spin_elf.S | build
>$(NASM) -f elf32 -o $@ $<
build/spin.elf: build/spin_elf.o | build
>$(LD) -m elf_i386 -Ttext=0x00400000 -e _start -s -o $@ build/spin_elf.o
build/spin_elf_bin.h: build/spin.elf | build
>python3 tools/bin2h.py build/spin.elf spin_elf_bin > $@

build/bad_elf.o: user/bad_elf.S | build
>$(NASM) -f elf32 -o $@ $<
build/bad.elf: build/bad_elf.o | build
>$(LD) -m elf_i386 -Ttext=0x00400000 -e _start -s -o $@ build/bad_elf.o
build/bad_elf_bin.h: build/bad.elf | build
>python3 tools/bin2h.py build/bad.elf bad_elf_bin > $@

# 内核汇编入口
build/%.asm.o: boot/%.asm | build
>$(NASM) -f elf32 $< -o $@

build/%.o: boot/%.S | build
>$(CC) -m32 -c $< -o $@

# Ring3 用户程序：汇编 → 链接到 0x400000 → 裸二进制 → C 数组头
build/hello.bin: user/hello.S | build
>$(NASM) -f elf32 -o build/hello_asm.o user/hello.S
>$(LD) -m elf_i386 -Ttext=0x00400000 --oformat binary -o $@ build/hello_asm.o

build/echo.bin: user/echo.S | build
>$(NASM) -f elf32 -o build/echo_asm.o user/echo.S
>$(LD) -m elf_i386 -Ttext=0x00400000 --oformat binary -o $@ build/echo_asm.o

build/hello_bin.h: build/hello.bin
>python3 tools/bin2h.py build/hello.bin hello_bin > $@

build/echo_bin.h: build/echo.bin
>python3 tools/bin2h.py build/echo.bin echo_bin > $@

build/user.o: build/hello_bin.h build/echo_bin.h build/hello_elf_bin.h build/echo_elf_bin.h build/spin_elf_bin.h build/bad_elf_bin.h build/lnx_elf_bin.h

build/wlhios-kernel.elf: $(OBJS) linker.ld build/hello_bin.h build/echo_bin.h build/hello_elf_bin.h build/echo_elf_bin.h build/spin_elf_bin.h build/bad_elf_bin.h build/lnx_elf_bin.h
>$(LD) $(LDFLAGS) -o $@ $(OBJS)

iso: build/wlhios-kernel.elf
>mkdir -p build/iso/boot/grub
>cp build/wlhios-kernel.elf build/iso/boot/wlhios-kernel.elf
>cp grub/grub.cfg build/iso/boot/grub/grub.cfg
>grub-mkrescue -o build/wlhios.iso build/iso

run: iso
>qemu-system-i386 -cdrom build/wlhios.iso -serial stdio -monitor none -no-reboot

clean:
>rm -rf build

.PHONY: all iso run clean

# v0.6.23 Linux 应用兼容：真实 Linux i386 ELF 测试程序（无 libc，裸 syscall）
build/lnx.elf: user/lnxapp.c | build
>$(CC) -m32 -static -nostdlib -ffreestanding -fno-pie -fno-stack-protector -O1 -o $@ $<
build/lnx_elf_bin.h: build/lnx.elf | build
>python3 tools/bin2h.py build/lnx.elf lnx_elf_bin > $@


# v0.6.24 Linux 软件安装路线1：pkgs.tar 内嵌内核（objcopy 二进制段）
# 安装软件 = 把 .elf 放进 pkgs/ 目录 → tar → objcopy 进内核 → 重打 ISO
OBJCOPY := i686-linux-gnu-objcopy
PKGS_DIR := pkgs
build/pkgs.tar: $(wildcard $(PKGS_DIR)/*) | build
>@mkdir -p $(PKGS_DIR)
>@printf 'placeholder' > $(PKGS_DIR)/.keep 2>/dev/null || true
>tar cf $@ -C $(PKGS_DIR) .
build/pkgs.tar.o: build/pkgs.tar
>$(OBJCOPY) -I binary -O elf32-i386 -B i386 $< $@

include Makefile.arm64
