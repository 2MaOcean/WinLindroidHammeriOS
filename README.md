# WinLindroidHammeriOS

> 一个从零开始的自主操作系统项目（非 Linux/BSD 发行版、非套壳）。
> 当前版本：**v0.6.15-beta（P3 ATA修复+串口流控）** — 32 位 x86 可启动内核（BIOS+UEFI hybrid ISO）+ VBE 图形控制台 + **Ring3 多任务用户程序 + ELF 加载器** + RAMFS + 五级权限模型 + ATA 读写。

> 注意：此项目由 AI 生成，人类负责方向、测试与验收。

## 当前已实现（以代码为准）

- **启动**：i386 Multiboot2 + GRUB，BIOS/ Legacy 启动；GRUB 菜单 3 秒超时
- **中断体系**：GDT / IDT（256 项）/ PIC 重映射 / PIT 100Hz 时钟；CPU 异常捕获（页故障会打印 CR2 故障地址）
- **控制台（双输出）**：VBE framebuffer 1024x768x32 图形控制台（8x16 位图字体、光标、滚动、清屏）+ 串口 COM1（115200，脚本自动化）；内容一致，fb 不可用时自动回落串口
- **输入**：PS/2 键盘（US 布局 + Shift，IRQ1 中断驱动）与串口（IRQ4 中断驱动，v0.6.14）双源可用；`input` 命令可切换
- **物理内存管理（PMM）**：解析 Multiboot2 内存映射，精确保留 BIOS 区、内核映像、multiboot 信息区；位图分配器
  - v0.3 修复 v0.2 缺陷：旧版从 1MB 起分配，而内核恰好加载在 1MB，堆初始化会踩进内核代码段
- **虚拟内存（VMM）**：开启分页，低 1GB 恒等映射；提供 `vmm_map_page` 动态映射接口
- **内核堆**：first-fit 空闲链表分配器，用满自动向 PMM 追加页（4 字节对齐 + 空闲块合并）
- **文件系统**：RAMFS（内存盘）——目录树、块链存储（追加 O(1)）、绝对/相对路径、`cd/pwd/rm/echo >/>>/cat`；`echo` 写入自动补换行（POSIX echo 语义）
- **五级权限**：SuperRoot / Root / Admin / User / Restricted（内核全局状态）
  - Capability 细粒度授权（camera/mic/location/fs/net/usb/hotswap 位）
  - VFS 属主模型：写入/删除要求权限等级 ≥ 节点属主（/system 属 Root，/home/user 属 User）
  - SuperRoot 解锁需口令（源码仅存 CRC32，错误尝试进审计日志）
  - `/system` 目录仅 Root 及以上可写（属主模型）；Admin 可写其余全部
  - 降权无门槛：`enter-restricted` 任何等级可进入
  - 审计日志：权限变更 + 文件操作的权限类拒绝，`audit` 命令查看
- **系统调用**：int 0x80 门（Ring3 可触发）；SYS_PUTCHAR / SYS_GETCHAR / SYS_UPTIME / SYS_EXIT / SYS_WRITE（用户缓冲→控制台）
- **用户程序（Ring3）**：协作式多任务（v0.6.12）——user 程序跑在独立内核任务栈，退出经 switch_to 自动回到 shell；程序来源：内置 `hello`/`echo`（裸机器码）或 **RAMFS ELF32**（v0.6.13/14：`user hello.elf` / `user echo.elf`，启动预置 /bin，ELF32/i386/EXEC 校验 + PT_LOAD 流式映射）；`ps` 查看进程表（ZOMBIE 留档退出码）
- **进程表**：静态槽位（pid/状态/退出码），`ps` 可见；抢占时间片调度地基保留（协作式当前不激活）
- **CI**：push 自动构建并上传 ISO artifact；打 `v*` tag 自动构建并发布 GitHub Release（附 SHA256）

## 尚不支持（诚实声明）

- 图形界面、网络栈、多核/SMP、抢占式时间片调度、持久化文件系统（当前 RAMFS 重启即失）、用户程序崩溃回收（Ring3 异常仍 FATAL 停机）
- Windows exe / macOS app / Linux deb / Android apk / 鸿蒙 / iOS 应用兼容层
- arm64 / RISC-V / LoongArch 等多架构（当前仅 i386）
- 真实认证（`unlock-superroot` 为演示口令，非密钥文件/硬件密钥）
- FDE/FBE、MAC（SELinux 思路）、防毒、内核热替换（策略占位）

## 运行

从 [Releases](https://github.com/2MaOcean/WinLindroidHammeriOS/releases) 下载 `wlhios.iso`（或从 Actions artifact 下载）。

**QEMU（推荐）**：

```bash
qemu-system-i386 -cdrom wlhios.iso -serial stdio -monitor none
# 屏幕窗口直接显示控制台；-serial stdio 供脚本自动化（可去掉）
```

**UTM / VirtualBox / Vectras**：挂载 ISO 启动即可——**VM 窗口就是控制台**，直接用键盘打字；串口终端仍可用（内容同步显示）。

## Shell 命令

```
help  ver  whoami  clear  uptime  meminfo  audit
ls [path]  cd <path>  pwd  mkdir <path>  touch <path>
echo <text> [> file | >> file]  cat <file>  rm <path>
perm <restricted|user|admin|root>      # 演示等级切换
input <serial|keyboard|both>           # 输入源开关（默认双源；keyboard 模式下串口按回车可恢复）
user [hello|echo]                      # 运行 Ring3 用户程序（demo）
ps                                     # 进程表
ata / ataread <lba>                    # ATA 设备识别 / 读扇区 hexdump
```

隐藏命令：`unlock-superroot <passcode>`（口令认证）、`enter-restricted`。

权限演示：

```
whoami                      # User
mkdir /abc                  # 拒绝：/ 属 Root
mkdir /tmp/mydir            # 成功：/tmp 属 User
echo hi > /tmp/mydir/a.txt  # 成功
cat /tmp/mydir/a.txt        # hi
perm restricted             # 切到 Restricted
echo x > /tmp/b.txt         # 拒绝：无 fs capability
audit                       # 查看审计日志
unlock-superroot wlhios-2026   # 口令解锁（演示口令）
```

## 从源码构建

依赖：`gcc-multilib`（32 位）、`nasm`、`grub-pc-bin`、`grub-common`、`xorriso`、`mtools`

```bash
make iso    # 产出 build/wlhios.iso
make run    # 构建并 QEMU 启动
```

也可直接依赖 GitHub Actions 自动构建。

## 目录结构

```
boot/       启动与中断入口（boot.S, gdt.asm, interrupt.asm）
kernel/     内核主体（内存、VFS、权限、syscall、shell、驱动）
include/    头文件
grub/       GRUB 配置
docs/       阶段报告（P0/P2 等）
```

## 路线图

- P0：骨架 + 权限 + 可启动内核 ✅
- P1：串口交互 + 命令行基础 ✅
- P2：内存管理修复 + RAMFS 文件读写 + 权限接线 + syscall + 审计 ✅（本版本）
- P3：用户态进程 + 多架构研究 + 应用兼容测试框架
- P4：开发者 SDK + 商店与社区生态

## 安全声明

本项目处于早期技术验证阶段：权限与安全机制为策略骨架，无真实隔离与认证能力，请勿用于生产环境。

## License

MIT，见 `LICENSE`。
