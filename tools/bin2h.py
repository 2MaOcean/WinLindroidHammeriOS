#!/usr/bin/env python3
# 把二进制文件转成 C 头文件数组（供内核内嵌用户程序）
import sys

if len(sys.argv) != 2:
    print("usage: bin2h.py <binary>", file=sys.stderr)
    sys.exit(1)

data = open(sys.argv[1], "rb").read()
print("// generated from %s - do not edit" % sys.argv[1])
print("#ifndef USERPROG_BIN_H")
print("#define USERPROG_BIN_H")
print("#define USERPROG_SIZE %d" % len(data))
print("static const unsigned char userprog_bin[USERPROG_SIZE] = {")
print(",".join("0x%02X" % b for b in data))
print("};")
print("#endif")
