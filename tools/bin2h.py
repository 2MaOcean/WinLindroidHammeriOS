#!/usr/bin/env python3
# 把二进制文件转成 C 头文件数组（供内核内嵌用户程序）
# 用法: bin2h.py <binary> <varname>   →  输出到 stdout
import sys

if len(sys.argv) != 3:
    print("usage: bin2h.py <binary> <varname>", file=sys.stderr)
    sys.exit(1)

src, var = sys.argv[1], sys.argv[2]
data = open(src, "rb").read()
print("// generated from %s - do not edit" % src)
print("#ifndef %s_H" % var.upper())
print("#define %s_H" % var.upper())
print("#define %s_SIZE %d" % (var.upper(), len(data)))
print("static const unsigned char %s[%s_SIZE] = {" % (var, var.upper()))
print(",".join("0x%02X" % b for b in data))
print("};")
print("#endif")
