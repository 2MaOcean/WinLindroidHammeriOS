
build/wlhios-kernel.elf:     file format elf32-i386


Disassembly of section .text:

00100000 <kernel_start>:
  100000:	d6                   	salc
  100001:	50                   	push   %eax
  100002:	52                   	push   %edx
  100003:	e8 00 00 00 00       	call   100008 <kernel_start+0x8>
  100008:	38 00                	cmp    %al,(%eax)
  10000a:	00 00                	add    %al,(%eax)
  10000c:	f2 ae                	repnz scas %es:(%edi),%al
  10000e:	ad                   	lods   %ds:(%esi),%eax
  10000f:	17                   	pop    %ss
  100010:	00 00                	add    %al,(%eax)
  100012:	00 00                	add    %al,(%eax)
  100014:	08 00                	or     %al,(%eax)
  100016:	00 00                	add    %al,(%eax)
  100018:	05 00 00 00 14       	add    $0x14000000,%eax
  10001d:	00 00                	add    %al,(%eax)
  10001f:	00 00                	add    %al,(%eax)
  100021:	04 00                	add    $0x0,%al
  100023:	00 00                	add    %al,(%eax)
  100025:	03 00                	add    (%eax),%eax
  100027:	00 20                	add    %ah,(%eax)
	...
  100031:	00 00                	add    %al,(%eax)
  100033:	00 08                	add    %cl,(%eax)
  100035:	00 00                	add    %al,(%eax)
	...

00100038 <_start>:
  100038:	fa                   	cli
  100039:	bc 00 50 15 00       	mov    $0x155000,%esp
  10003e:	66 ba f8 03          	mov    $0x3f8,%dx
  100042:	b0 31                	mov    $0x31,%al
  100044:	ee                   	out    %al,(%dx)
  100045:	53                   	push   %ebx
  100046:	50                   	push   %eax
  100047:	e8 44 24 00 00       	call   102490 <kernel_main>
  10004c:	f4                   	hlt
  10004d:	eb fd                	jmp    10004c <_start+0x14>
  10004f:	90                   	nop

00100050 <gdt_flush>:
  100050:	8b 44 24 04          	mov    0x4(%esp),%eax
  100054:	0f 01 10             	lgdtl  (%eax)
  100057:	66 b8 10 00          	mov    $0x10,%ax
  10005b:	8e d8                	mov    %eax,%ds
  10005d:	8e c0                	mov    %eax,%es
  10005f:	8e e0                	mov    %eax,%fs
  100061:	8e e8                	mov    %eax,%gs
  100063:	8e d0                	mov    %eax,%ss
  100065:	ea 6c 00 10 00 08 00 	ljmp   $0x8,$0x10006c

0010006c <gdt_flush.flush>:
  10006c:	c3                   	ret
  10006d:	66 90                	xchg   %ax,%ax
  10006f:	90                   	nop

00100070 <isr0>:
  100070:	fa                   	cli
  100071:	6a 00                	push   $0x0
  100073:	6a 00                	push   $0x0
  100075:	e9 0e 01 00 00       	jmp    100188 <isr_common_stub>

0010007a <isr1>:
  10007a:	fa                   	cli
  10007b:	6a 00                	push   $0x0
  10007d:	6a 01                	push   $0x1
  10007f:	e9 04 01 00 00       	jmp    100188 <isr_common_stub>

00100084 <isr2>:
  100084:	fa                   	cli
  100085:	6a 00                	push   $0x0
  100087:	6a 02                	push   $0x2
  100089:	e9 fa 00 00 00       	jmp    100188 <isr_common_stub>

0010008e <isr3>:
  10008e:	fa                   	cli
  10008f:	6a 00                	push   $0x0
  100091:	6a 03                	push   $0x3
  100093:	e9 f0 00 00 00       	jmp    100188 <isr_common_stub>

00100098 <isr4>:
  100098:	fa                   	cli
  100099:	6a 00                	push   $0x0
  10009b:	6a 04                	push   $0x4
  10009d:	e9 e6 00 00 00       	jmp    100188 <isr_common_stub>

001000a2 <isr5>:
  1000a2:	fa                   	cli
  1000a3:	6a 00                	push   $0x0
  1000a5:	6a 05                	push   $0x5
  1000a7:	e9 dc 00 00 00       	jmp    100188 <isr_common_stub>

001000ac <isr6>:
  1000ac:	fa                   	cli
  1000ad:	6a 00                	push   $0x0
  1000af:	6a 06                	push   $0x6
  1000b1:	e9 d2 00 00 00       	jmp    100188 <isr_common_stub>

001000b6 <isr7>:
  1000b6:	fa                   	cli
  1000b7:	6a 00                	push   $0x0
  1000b9:	6a 07                	push   $0x7
  1000bb:	e9 c8 00 00 00       	jmp    100188 <isr_common_stub>

001000c0 <isr8>:
  1000c0:	fa                   	cli
  1000c1:	6a 08                	push   $0x8
  1000c3:	e9 c0 00 00 00       	jmp    100188 <isr_common_stub>

001000c8 <isr9>:
  1000c8:	fa                   	cli
  1000c9:	6a 00                	push   $0x0
  1000cb:	6a 09                	push   $0x9
  1000cd:	e9 b6 00 00 00       	jmp    100188 <isr_common_stub>

001000d2 <isr10>:
  1000d2:	fa                   	cli
  1000d3:	6a 0a                	push   $0xa
  1000d5:	e9 ae 00 00 00       	jmp    100188 <isr_common_stub>

001000da <isr11>:
  1000da:	fa                   	cli
  1000db:	6a 0b                	push   $0xb
  1000dd:	e9 a6 00 00 00       	jmp    100188 <isr_common_stub>

001000e2 <isr12>:
  1000e2:	fa                   	cli
  1000e3:	6a 0c                	push   $0xc
  1000e5:	e9 9e 00 00 00       	jmp    100188 <isr_common_stub>

001000ea <isr13>:
  1000ea:	fa                   	cli
  1000eb:	6a 0d                	push   $0xd
  1000ed:	e9 96 00 00 00       	jmp    100188 <isr_common_stub>

001000f2 <isr14>:
  1000f2:	fa                   	cli
  1000f3:	6a 0e                	push   $0xe
  1000f5:	e9 8e 00 00 00       	jmp    100188 <isr_common_stub>

001000fa <isr15>:
  1000fa:	fa                   	cli
  1000fb:	6a 00                	push   $0x0
  1000fd:	6a 0f                	push   $0xf
  1000ff:	e9 84 00 00 00       	jmp    100188 <isr_common_stub>

00100104 <isr16>:
  100104:	fa                   	cli
  100105:	6a 00                	push   $0x0
  100107:	6a 10                	push   $0x10
  100109:	eb 7d                	jmp    100188 <isr_common_stub>

0010010b <isr17>:
  10010b:	fa                   	cli
  10010c:	6a 11                	push   $0x11
  10010e:	eb 78                	jmp    100188 <isr_common_stub>

00100110 <isr18>:
  100110:	fa                   	cli
  100111:	6a 00                	push   $0x0
  100113:	6a 12                	push   $0x12
  100115:	eb 71                	jmp    100188 <isr_common_stub>

00100117 <isr19>:
  100117:	fa                   	cli
  100118:	6a 00                	push   $0x0
  10011a:	6a 13                	push   $0x13
  10011c:	eb 6a                	jmp    100188 <isr_common_stub>

0010011e <isr20>:
  10011e:	fa                   	cli
  10011f:	6a 00                	push   $0x0
  100121:	6a 14                	push   $0x14
  100123:	eb 63                	jmp    100188 <isr_common_stub>

00100125 <isr21>:
  100125:	fa                   	cli
  100126:	6a 00                	push   $0x0
  100128:	6a 15                	push   $0x15
  10012a:	eb 5c                	jmp    100188 <isr_common_stub>

0010012c <isr22>:
  10012c:	fa                   	cli
  10012d:	6a 00                	push   $0x0
  10012f:	6a 16                	push   $0x16
  100131:	eb 55                	jmp    100188 <isr_common_stub>

00100133 <isr23>:
  100133:	fa                   	cli
  100134:	6a 00                	push   $0x0
  100136:	6a 17                	push   $0x17
  100138:	eb 4e                	jmp    100188 <isr_common_stub>

0010013a <isr24>:
  10013a:	fa                   	cli
  10013b:	6a 00                	push   $0x0
  10013d:	6a 18                	push   $0x18
  10013f:	eb 47                	jmp    100188 <isr_common_stub>

00100141 <isr25>:
  100141:	fa                   	cli
  100142:	6a 00                	push   $0x0
  100144:	6a 19                	push   $0x19
  100146:	eb 40                	jmp    100188 <isr_common_stub>

00100148 <isr26>:
  100148:	fa                   	cli
  100149:	6a 00                	push   $0x0
  10014b:	6a 1a                	push   $0x1a
  10014d:	eb 39                	jmp    100188 <isr_common_stub>

0010014f <isr27>:
  10014f:	fa                   	cli
  100150:	6a 00                	push   $0x0
  100152:	6a 1b                	push   $0x1b
  100154:	eb 32                	jmp    100188 <isr_common_stub>

00100156 <isr28>:
  100156:	fa                   	cli
  100157:	6a 00                	push   $0x0
  100159:	6a 1c                	push   $0x1c
  10015b:	eb 2b                	jmp    100188 <isr_common_stub>

0010015d <isr29>:
  10015d:	fa                   	cli
  10015e:	6a 00                	push   $0x0
  100160:	6a 1d                	push   $0x1d
  100162:	eb 24                	jmp    100188 <isr_common_stub>

00100164 <isr30>:
  100164:	fa                   	cli
  100165:	6a 1e                	push   $0x1e
  100167:	eb 1f                	jmp    100188 <isr_common_stub>

00100169 <isr31>:
  100169:	fa                   	cli
  10016a:	6a 00                	push   $0x0
  10016c:	6a 1f                	push   $0x1f
  10016e:	eb 18                	jmp    100188 <isr_common_stub>

00100170 <isr32>:
  100170:	fa                   	cli
  100171:	6a 00                	push   $0x0
  100173:	6a 20                	push   $0x20
  100175:	eb 11                	jmp    100188 <isr_common_stub>

00100177 <isr33>:
  100177:	fa                   	cli
  100178:	6a 00                	push   $0x0
  10017a:	6a 21                	push   $0x21
  10017c:	eb 0a                	jmp    100188 <isr_common_stub>

0010017e <isr128>:
  10017e:	fa                   	cli
  10017f:	6a 00                	push   $0x0
  100181:	68 80 00 00 00       	push   $0x80
  100186:	eb 00                	jmp    100188 <isr_common_stub>

00100188 <isr_common_stub>:
  100188:	60                   	pusha
  100189:	66 8c d8             	mov    %ds,%ax
  10018c:	50                   	push   %eax
  10018d:	66 b8 10 00          	mov    $0x10,%ax
  100191:	8e d8                	mov    %eax,%ds
  100193:	8e c0                	mov    %eax,%es
  100195:	8e e0                	mov    %eax,%fs
  100197:	8e e8                	mov    %eax,%gs
  100199:	54                   	push   %esp
  10019a:	e8 e1 1d 00 00       	call   101f80 <idt_handler>
  10019f:	83 c4 04             	add    $0x4,%esp
  1001a2:	58                   	pop    %eax
  1001a3:	8e d8                	mov    %eax,%ds
  1001a5:	8e c0                	mov    %eax,%es
  1001a7:	8e e0                	mov    %eax,%fs
  1001a9:	8e e8                	mov    %eax,%gs
  1001ab:	61                   	popa
  1001ac:	83 c4 08             	add    $0x8,%esp
  1001af:	cf                   	iret

001001b0 <enter_user_mode>:
  1001b0:	8b 04 24             	mov    (%esp),%eax
  1001b3:	a3 14 f2 12 00       	mov    %eax,0x12f214
  1001b8:	8d 44 24 04          	lea    0x4(%esp),%eax
  1001bc:	a3 10 f2 12 00       	mov    %eax,0x12f210
  1001c1:	66 b8 23 00          	mov    $0x23,%ax
  1001c5:	8e d8                	mov    %eax,%ds
  1001c7:	8e c0                	mov    %eax,%es
  1001c9:	8e e0                	mov    %eax,%fs
  1001cb:	8e e8                	mov    %eax,%gs
  1001cd:	6a 23                	push   $0x23
  1001cf:	ff 74 24 0c          	push   0xc(%esp)
  1001d3:	68 02 02 00 00       	push   $0x202
  1001d8:	6a 1b                	push   $0x1b
  1001da:	ff 74 24 14          	push   0x14(%esp)
  1001de:	cf                   	iret

001001df <tss_flush>:
  1001df:	66 b8 2b 00          	mov    $0x2b,%ax
  1001e3:	0f 00 d8             	ltr    %eax
  1001e6:	c3                   	ret
  1001e7:	66 90                	xchg   %ax,%ax
  1001e9:	66 90                	xchg   %ax,%ax
  1001eb:	66 90                	xchg   %ax,%ax
  1001ed:	66 90                	xchg   %ax,%ax
  1001ef:	90                   	nop

001001f0 <switch_to>:
  1001f0:	53                   	push   %ebx
  1001f1:	56                   	push   %esi
  1001f2:	57                   	push   %edi
  1001f3:	55                   	push   %ebp
  1001f4:	8b 44 24 10          	mov    0x10(%esp),%eax
  1001f8:	89 20                	mov    %esp,(%eax)
  1001fa:	8b 64 24 14          	mov    0x14(%esp),%esp
  1001fe:	5d                   	pop    %ebp
  1001ff:	5f                   	pop    %edi
  100200:	5e                   	pop    %esi
  100201:	5b                   	pop    %ebx
  100202:	c3                   	ret
  100203:	66 90                	xchg   %ax,%ax
  100205:	66 90                	xchg   %ax,%ax
  100207:	66 90                	xchg   %ax,%ax
  100209:	66 90                	xchg   %ax,%ax
  10020b:	66 90                	xchg   %ax,%ax
  10020d:	66 90                	xchg   %ax,%ax
  10020f:	66 90                	xchg   %ax,%ax
  100211:	66 90                	xchg   %ax,%ax
  100213:	66 90                	xchg   %ax,%ax
  100215:	66 90                	xchg   %ax,%ax
  100217:	66 90                	xchg   %ax,%ax
  100219:	66 90                	xchg   %ax,%ax
  10021b:	66 90                	xchg   %ax,%ax
  10021d:	66 90                	xchg   %ax,%ax
  10021f:	90                   	nop

00100220 <ata_print_model>:
  100220:	53                   	push   %ebx
  100221:	89 c3                	mov    %eax,%ebx
  100223:	31 c0                	xor    %eax,%eax
  100225:	83 ec 38             	sub    $0x38,%esp
  100228:	8d 4c 24 04          	lea    0x4(%esp),%ecx
  10022c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  100230:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  100237:	00 
  100238:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10023f:	00 
  100240:	0f b7 54 43 36       	movzwl 0x36(%ebx,%eax,2),%edx
  100245:	88 34 41             	mov    %dh,(%ecx,%eax,2)
  100248:	88 54 41 01          	mov    %dl,0x1(%ecx,%eax,2)
  10024c:	83 c0 01             	add    $0x1,%eax
  10024f:	83 f8 14             	cmp    $0x14,%eax
  100252:	75 ec                	jne    100240 <ata_print_model+0x20>
  100254:	c6 44 24 2c 00       	movb   $0x0,0x2c(%esp)
  100259:	8d 44 24 2b          	lea    0x2b(%esp),%eax
  10025d:	eb 0b                	jmp    10026a <ata_print_model+0x4a>
  10025f:	90                   	nop
  100260:	c6 00 00             	movb   $0x0,(%eax)
  100263:	39 c1                	cmp    %eax,%ecx
  100265:	74 08                	je     10026f <ata_print_model+0x4f>
  100267:	83 e8 01             	sub    $0x1,%eax
  10026a:	80 38 20             	cmpb   $0x20,(%eax)
  10026d:	74 f1                	je     100260 <ata_print_model+0x40>
  10026f:	83 ec 0c             	sub    $0xc,%esp
  100272:	51                   	push   %ecx
  100273:	e8 a8 06 00 00       	call   100920 <console_puts>
  100278:	83 c4 48             	add    $0x48,%esp
  10027b:	5b                   	pop    %ebx
  10027c:	c3                   	ret
  10027d:	8d 76 00             	lea    0x0(%esi),%esi

00100280 <ata_scan>:
  100280:	55                   	push   %ebp
  100281:	bd 02 00 00 00       	mov    $0x2,%ebp
  100286:	57                   	push   %edi
  100287:	56                   	push   %esi
  100288:	53                   	push   %ebx
  100289:	81 ec 2c 02 00 00    	sub    $0x22c,%esp
  10028f:	c7 44 24 18 f0 01 70 	movl   $0x17001f0,0x18(%esp)
  100296:	01 
  100297:	c7 44 24 1c f6 03 76 	movl   $0x37603f6,0x1c(%esp)
  10029e:	03 
  10029f:	83 ec 0c             	sub    $0xc,%esp
  1002a2:	89 eb                	mov    %ebp,%ebx
  1002a4:	68 14 60 10 00       	push   $0x106014
  1002a9:	f7 db                	neg    %ebx
  1002ab:	8d 34 1b             	lea    (%ebx,%ebx,1),%esi
  1002ae:	e8 6d 06 00 00       	call   100920 <console_puts>
  1002b3:	8b 04 9d d8 75 10 00 	mov    0x1075d8(,%ebx,4),%eax
  1002ba:	31 db                	xor    %ebx,%ebx
  1002bc:	89 44 24 18          	mov    %eax,0x18(%esp)
  1002c0:	89 04 24             	mov    %eax,(%esp)
  1002c3:	e8 58 06 00 00       	call   100920 <console_puts>
  1002c8:	83 c4 10             	add    $0x10,%esp
  1002cb:	b8 00 60 10 00       	mov    $0x106000,%eax
  1002d0:	8d 4c 34 1c          	lea    0x1c(%esp,%esi,1),%ecx
  1002d4:	89 6c 24 0c          	mov    %ebp,0xc(%esp)
  1002d8:	8d 7c 34 20          	lea    0x20(%esp,%esi,1),%edi
  1002dc:	89 4c 24 04          	mov    %ecx,0x4(%esp)
  1002e0:	83 ec 0c             	sub    $0xc,%esp
  1002e3:	50                   	push   %eax
  1002e4:	e8 37 06 00 00       	call   100920 <console_puts>
  1002e9:	8b 44 24 14          	mov    0x14(%esp),%eax
  1002ed:	0f b7 37             	movzwl (%edi),%esi
  1002f0:	0f b7 28             	movzwl (%eax),%ebp
  1002f3:	89 d8                	mov    %ebx,%eax
  1002f5:	c1 e0 04             	shl    $0x4,%eax
  1002f8:	83 c8 a0             	or     $0xffffffa0,%eax
  1002fb:	8d 55 06             	lea    0x6(%ebp),%edx
  1002fe:	ee                   	out    %al,(%dx)
  1002ff:	89 f2                	mov    %esi,%edx
  100301:	ec                   	in     (%dx),%al
  100302:	ec                   	in     (%dx),%al
  100303:	ec                   	in     (%dx),%al
  100304:	ec                   	in     (%dx),%al
  100305:	8d 55 07             	lea    0x7(%ebp),%edx
  100308:	ec                   	in     (%dx),%al
  100309:	83 c4 10             	add    $0x10,%esp
  10030c:	3c ff                	cmp    $0xff,%al
  10030e:	0f 84 69 01 00 00    	je     10047d <ata_scan+0x1fd>
  100314:	b8 ec ff ff ff       	mov    $0xffffffec,%eax
  100319:	ee                   	out    %al,(%dx)
  10031a:	ec                   	in     (%dx),%al
  10031b:	84 c0                	test   %al,%al
  10031d:	0f 84 5a 01 00 00    	je     10047d <ata_scan+0x1fd>
  100323:	be 40 42 0f 00       	mov    $0xf4240,%esi
  100328:	eb 0f                	jmp    100339 <ata_scan+0xb9>
  10032a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  100330:	83 ee 01             	sub    $0x1,%esi
  100333:	0f 84 59 01 00 00    	je     100492 <ata_scan+0x212>
  100339:	ec                   	in     (%dx),%al
  10033a:	84 c0                	test   %al,%al
  10033c:	78 f2                	js     100330 <ata_scan+0xb0>
  10033e:	a8 01                	test   $0x1,%al
  100340:	0f 85 ce 00 00 00    	jne    100414 <ata_scan+0x194>
  100346:	8d 74 24 20          	lea    0x20(%esp),%esi
  10034a:	89 ea                	mov    %ebp,%edx
  10034c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  100350:	66 ed                	in     (%dx),%ax
  100352:	66 89 06             	mov    %ax,(%esi)
  100355:	83 c6 02             	add    $0x2,%esi
  100358:	8d 84 24 20 02 00 00 	lea    0x220(%esp),%eax
  10035f:	39 f0                	cmp    %esi,%eax
  100361:	75 ed                	jne    100350 <ata_scan+0xd0>
  100363:	8b b4 24 98 00 00 00 	mov    0x98(%esp),%esi
  10036a:	83 ec 0c             	sub    $0xc,%esp
  10036d:	89 d5                	mov    %edx,%ebp
  10036f:	68 36 60 10 00       	push   $0x106036
  100374:	c1 ee 0b             	shr    $0xb,%esi
  100377:	e8 a4 05 00 00       	call   100920 <console_puts>
  10037c:	8d 44 24 30          	lea    0x30(%esp),%eax
  100380:	e8 9b fe ff ff       	call   100220 <ata_print_model>
  100385:	c7 04 24 3e 60 10 00 	movl   $0x10603e,(%esp)
  10038c:	e8 8f 05 00 00       	call   100920 <console_puts>
  100391:	89 34 24             	mov    %esi,(%esp)
  100394:	e8 17 06 00 00       	call   1009b0 <console_put_dec>
  100399:	c7 04 24 41 60 10 00 	movl   $0x106041,(%esp)
  1003a0:	e8 7b 05 00 00       	call   100920 <console_puts>
  1003a5:	a1 00 c0 10 00       	mov    0x10c000,%eax
  1003aa:	83 c4 10             	add    $0x10,%esp
  1003ad:	85 c0                	test   %eax,%eax
  1003af:	79 0f                	jns    1003c0 <ata_scan+0x140>
  1003b1:	0f b7 cd             	movzwl %bp,%ecx
  1003b4:	89 1d 00 d0 10 00    	mov    %ebx,0x10d000
  1003ba:	89 0d 00 c0 10 00    	mov    %ecx,0x10c000
  1003c0:	83 fb 01             	cmp    $0x1,%ebx
  1003c3:	75 1b                	jne    1003e0 <ata_scan+0x160>
  1003c5:	8b 6c 24 0c          	mov    0xc(%esp),%ebp
  1003c9:	83 fd 01             	cmp    $0x1,%ebp
  1003cc:	74 3b                	je     100409 <ata_scan+0x189>
  1003ce:	bd 01 00 00 00       	mov    $0x1,%ebp
  1003d3:	e9 c7 fe ff ff       	jmp    10029f <ata_scan+0x1f>
  1003d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1003df:	00 
  1003e0:	83 ec 0c             	sub    $0xc,%esp
  1003e3:	bb 01 00 00 00       	mov    $0x1,%ebx
  1003e8:	68 14 60 10 00       	push   $0x106014
  1003ed:	e8 2e 05 00 00       	call   100920 <console_puts>
  1003f2:	5a                   	pop    %edx
  1003f3:	ff 74 24 14          	push   0x14(%esp)
  1003f7:	e8 24 05 00 00       	call   100920 <console_puts>
  1003fc:	83 c4 10             	add    $0x10,%esp
  1003ff:	b8 0a 60 10 00       	mov    $0x10600a,%eax
  100404:	e9 d7 fe ff ff       	jmp    1002e0 <ata_scan+0x60>
  100409:	81 c4 2c 02 00 00    	add    $0x22c,%esp
  10040f:	5b                   	pop    %ebx
  100410:	5e                   	pop    %esi
  100411:	5f                   	pop    %edi
  100412:	5d                   	pop    %ebp
  100413:	c3                   	ret
  100414:	b8 a1 ff ff ff       	mov    $0xffffffa1,%eax
  100419:	ee                   	out    %al,(%dx)
  10041a:	be 40 42 0f 00       	mov    $0xf4240,%esi
  10041f:	eb 0c                	jmp    10042d <ata_scan+0x1ad>
  100421:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  100428:	83 ee 01             	sub    $0x1,%esi
  10042b:	74 65                	je     100492 <ata_scan+0x212>
  10042d:	ec                   	in     (%dx),%al
  10042e:	84 c0                	test   %al,%al
  100430:	78 f6                	js     100428 <ata_scan+0x1a8>
  100432:	a8 01                	test   $0x1,%al
  100434:	75 5c                	jne    100492 <ata_scan+0x212>
  100436:	8d 74 24 20          	lea    0x20(%esp),%esi
  10043a:	89 ea                	mov    %ebp,%edx
  10043c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  100440:	66 ed                	in     (%dx),%ax
  100442:	66 89 06             	mov    %ax,(%esi)
  100445:	83 c6 02             	add    $0x2,%esi
  100448:	8d 84 24 20 02 00 00 	lea    0x220(%esp),%eax
  10044f:	39 c6                	cmp    %eax,%esi
  100451:	75 ed                	jne    100440 <ata_scan+0x1c0>
  100453:	83 ec 0c             	sub    $0xc,%esp
  100456:	68 46 60 10 00       	push   $0x106046
  10045b:	e8 c0 04 00 00       	call   100920 <console_puts>
  100460:	8d 44 24 30          	lea    0x30(%esp),%eax
  100464:	e8 b7 fd ff ff       	call   100220 <ata_print_model>
  100469:	c7 04 24 4e 60 10 00 	movl   $0x10604e,(%esp)
  100470:	e8 ab 04 00 00       	call   100920 <console_puts>
  100475:	83 c4 10             	add    $0x10,%esp
  100478:	e9 43 ff ff ff       	jmp    1003c0 <ata_scan+0x140>
  10047d:	83 ec 0c             	sub    $0xc,%esp
  100480:	68 1b 60 10 00       	push   $0x10601b
  100485:	e8 96 04 00 00       	call   100920 <console_puts>
  10048a:	83 c4 10             	add    $0x10,%esp
  10048d:	e9 2e ff ff ff       	jmp    1003c0 <ata_scan+0x140>
  100492:	83 ec 0c             	sub    $0xc,%esp
  100495:	68 26 60 10 00       	push   $0x106026
  10049a:	e8 81 04 00 00       	call   100920 <console_puts>
  10049f:	83 c4 10             	add    $0x10,%esp
  1004a2:	e9 19 ff ff ff       	jmp    1003c0 <ata_scan+0x140>
  1004a7:	90                   	nop
  1004a8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1004af:	00 

001004b0 <ata_read_lba>:
  1004b0:	56                   	push   %esi
  1004b1:	53                   	push   %ebx
  1004b2:	8b 1d 00 c0 10 00    	mov    0x10c000,%ebx
  1004b8:	8b 4c 24 0c          	mov    0xc(%esp),%ecx
  1004bc:	85 db                	test   %ebx,%ebx
  1004be:	0f 88 87 00 00 00    	js     10054b <ata_read_lba+0x9b>
  1004c4:	81 f9 ff ff ff 0f    	cmp    $0xfffffff,%ecx
  1004ca:	77 77                	ja     100543 <ata_read_lba+0x93>
  1004cc:	0f b6 05 00 d0 10 00 	movzbl 0x10d000,%eax
  1004d3:	89 ca                	mov    %ecx,%edx
  1004d5:	c1 ea 18             	shr    $0x18,%edx
  1004d8:	c1 e0 04             	shl    $0x4,%eax
  1004db:	09 d0                	or     %edx,%eax
  1004dd:	8d 53 06             	lea    0x6(%ebx),%edx
  1004e0:	83 c8 e0             	or     $0xffffffe0,%eax
  1004e3:	ee                   	out    %al,(%dx)
  1004e4:	b8 01 00 00 00       	mov    $0x1,%eax
  1004e9:	8d 53 02             	lea    0x2(%ebx),%edx
  1004ec:	ee                   	out    %al,(%dx)
  1004ed:	8d 53 03             	lea    0x3(%ebx),%edx
  1004f0:	89 c8                	mov    %ecx,%eax
  1004f2:	ee                   	out    %al,(%dx)
  1004f3:	89 c8                	mov    %ecx,%eax
  1004f5:	8d 53 04             	lea    0x4(%ebx),%edx
  1004f8:	c1 e8 08             	shr    $0x8,%eax
  1004fb:	ee                   	out    %al,(%dx)
  1004fc:	89 c8                	mov    %ecx,%eax
  1004fe:	8d 53 05             	lea    0x5(%ebx),%edx
  100501:	c1 e8 10             	shr    $0x10,%eax
  100504:	ee                   	out    %al,(%dx)
  100505:	b8 20 00 00 00       	mov    $0x20,%eax
  10050a:	8d 53 07             	lea    0x7(%ebx),%edx
  10050d:	ee                   	out    %al,(%dx)
  10050e:	b9 40 42 0f 00       	mov    $0xf4240,%ecx
  100513:	eb 08                	jmp    10051d <ata_read_lba+0x6d>
  100515:	8d 76 00             	lea    0x0(%esi),%esi
  100518:	83 e9 01             	sub    $0x1,%ecx
  10051b:	74 26                	je     100543 <ata_read_lba+0x93>
  10051d:	ec                   	in     (%dx),%al
  10051e:	84 c0                	test   %al,%al
  100520:	78 f6                	js     100518 <ata_read_lba+0x68>
  100522:	a8 01                	test   $0x1,%al
  100524:	75 1d                	jne    100543 <ata_read_lba+0x93>
  100526:	8b 4c 24 10          	mov    0x10(%esp),%ecx
  10052a:	8d b1 00 02 00 00    	lea    0x200(%ecx),%esi
  100530:	89 da                	mov    %ebx,%edx
  100532:	66 ed                	in     (%dx),%ax
  100534:	66 89 01             	mov    %ax,(%ecx)
  100537:	83 c1 02             	add    $0x2,%ecx
  10053a:	39 f1                	cmp    %esi,%ecx
  10053c:	75 f2                	jne    100530 <ata_read_lba+0x80>
  10053e:	31 c0                	xor    %eax,%eax
  100540:	5b                   	pop    %ebx
  100541:	5e                   	pop    %esi
  100542:	c3                   	ret
  100543:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  100548:	5b                   	pop    %ebx
  100549:	5e                   	pop    %esi
  10054a:	c3                   	ret
  10054b:	b8 fe ff ff ff       	mov    $0xfffffffe,%eax
  100550:	eb ee                	jmp    100540 <ata_read_lba+0x90>
  100552:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  100558:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10055f:	00 

00100560 <ata_write_lba>:
  100560:	57                   	push   %edi
  100561:	8b 3d 00 c0 10 00    	mov    0x10c000,%edi
  100567:	56                   	push   %esi
  100568:	53                   	push   %ebx
  100569:	8b 4c 24 10          	mov    0x10(%esp),%ecx
  10056d:	85 ff                	test   %edi,%edi
  10056f:	0f 88 ae 00 00 00    	js     100623 <ata_write_lba+0xc3>
  100575:	81 f9 ff ff ff 0f    	cmp    $0xfffffff,%ecx
  10057b:	0f 87 99 00 00 00    	ja     10061a <ata_write_lba+0xba>
  100581:	0f b6 05 00 d0 10 00 	movzbl 0x10d000,%eax
  100588:	89 ca                	mov    %ecx,%edx
  10058a:	89 fb                	mov    %edi,%ebx
  10058c:	c1 ea 18             	shr    $0x18,%edx
  10058f:	c1 e0 04             	shl    $0x4,%eax
  100592:	09 d0                	or     %edx,%eax
  100594:	8d 57 06             	lea    0x6(%edi),%edx
  100597:	83 c8 e0             	or     $0xffffffe0,%eax
  10059a:	ee                   	out    %al,(%dx)
  10059b:	b8 01 00 00 00       	mov    $0x1,%eax
  1005a0:	8d 57 02             	lea    0x2(%edi),%edx
  1005a3:	ee                   	out    %al,(%dx)
  1005a4:	8d 57 03             	lea    0x3(%edi),%edx
  1005a7:	89 c8                	mov    %ecx,%eax
  1005a9:	ee                   	out    %al,(%dx)
  1005aa:	89 c8                	mov    %ecx,%eax
  1005ac:	8d 57 04             	lea    0x4(%edi),%edx
  1005af:	c1 e8 08             	shr    $0x8,%eax
  1005b2:	ee                   	out    %al,(%dx)
  1005b3:	89 c8                	mov    %ecx,%eax
  1005b5:	8d 57 05             	lea    0x5(%edi),%edx
  1005b8:	c1 e8 10             	shr    $0x10,%eax
  1005bb:	ee                   	out    %al,(%dx)
  1005bc:	83 c7 07             	add    $0x7,%edi
  1005bf:	b8 30 00 00 00       	mov    $0x30,%eax
  1005c4:	89 fa                	mov    %edi,%edx
  1005c6:	ee                   	out    %al,(%dx)
  1005c7:	b9 40 42 0f 00       	mov    $0xf4240,%ecx
  1005cc:	eb 07                	jmp    1005d5 <ata_write_lba+0x75>
  1005ce:	66 90                	xchg   %ax,%ax
  1005d0:	83 e9 01             	sub    $0x1,%ecx
  1005d3:	74 45                	je     10061a <ata_write_lba+0xba>
  1005d5:	89 fa                	mov    %edi,%edx
  1005d7:	ec                   	in     (%dx),%al
  1005d8:	84 c0                	test   %al,%al
  1005da:	78 f4                	js     1005d0 <ata_write_lba+0x70>
  1005dc:	a8 01                	test   $0x1,%al
  1005de:	75 3a                	jne    10061a <ata_write_lba+0xba>
  1005e0:	8b 4c 24 14          	mov    0x14(%esp),%ecx
  1005e4:	8d b1 00 02 00 00    	lea    0x200(%ecx),%esi
  1005ea:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  1005f0:	0f b7 01             	movzwl (%ecx),%eax
  1005f3:	89 da                	mov    %ebx,%edx
  1005f5:	66 ef                	out    %ax,(%dx)
  1005f7:	83 c1 02             	add    $0x2,%ecx
  1005fa:	39 ce                	cmp    %ecx,%esi
  1005fc:	75 f2                	jne    1005f0 <ata_write_lba+0x90>
  1005fe:	b9 40 42 0f 00       	mov    $0xf4240,%ecx
  100603:	eb 08                	jmp    10060d <ata_write_lba+0xad>
  100605:	8d 76 00             	lea    0x0(%esi),%esi
  100608:	83 e9 01             	sub    $0x1,%ecx
  10060b:	74 0d                	je     10061a <ata_write_lba+0xba>
  10060d:	89 fa                	mov    %edi,%edx
  10060f:	ec                   	in     (%dx),%al
  100610:	84 c0                	test   %al,%al
  100612:	78 f4                	js     100608 <ata_write_lba+0xa8>
  100614:	31 c0                	xor    %eax,%eax
  100616:	5b                   	pop    %ebx
  100617:	5e                   	pop    %esi
  100618:	5f                   	pop    %edi
  100619:	c3                   	ret
  10061a:	5b                   	pop    %ebx
  10061b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  100620:	5e                   	pop    %esi
  100621:	5f                   	pop    %edi
  100622:	c3                   	ret
  100623:	b8 fe ff ff ff       	mov    $0xfffffffe,%eax
  100628:	eb ec                	jmp    100616 <ata_write_lba+0xb6>
  10062a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi

00100630 <ata_dump_lba>:
  100630:	57                   	push   %edi
  100631:	56                   	push   %esi
  100632:	53                   	push   %ebx
  100633:	8b 74 24 10          	mov    0x10(%esp),%esi
  100637:	83 ec 0c             	sub    $0xc,%esp
  10063a:	68 00 02 00 00       	push   $0x200
  10063f:	e8 6c 16 00 00       	call   101cb0 <kmalloc>
  100644:	83 c4 10             	add    $0x10,%esp
  100647:	85 c0                	test   %eax,%eax
  100649:	0f 84 cd 00 00 00    	je     10071c <ata_dump_lba+0xec>
  10064f:	83 ec 08             	sub    $0x8,%esp
  100652:	89 c7                	mov    %eax,%edi
  100654:	50                   	push   %eax
  100655:	56                   	push   %esi
  100656:	e8 55 fe ff ff       	call   1004b0 <ata_read_lba>
  10065b:	83 c4 10             	add    $0x10,%esp
  10065e:	83 f8 fe             	cmp    $0xfffffffe,%eax
  100661:	0f 84 c5 00 00 00    	je     10072c <ata_dump_lba+0xfc>
  100667:	c1 e6 09             	shl    $0x9,%esi
  10066a:	31 db                	xor    %ebx,%ebx
  10066c:	85 c0                	test   %eax,%eax
  10066e:	0f 85 8c 00 00 00    	jne    100700 <ata_dump_lba+0xd0>
  100674:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  100678:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10067f:	00 
  100680:	f6 c3 07             	test   $0x7,%bl
  100683:	74 39                	je     1006be <ata_dump_lba+0x8e>
  100685:	0f b7 44 5f 02       	movzwl 0x2(%edi,%ebx,2),%eax
  10068a:	0f b7 14 5f          	movzwl (%edi,%ebx,2),%edx
  10068e:	83 ec 0c             	sub    $0xc,%esp
  100691:	83 c3 02             	add    $0x2,%ebx
  100694:	c1 e0 10             	shl    $0x10,%eax
  100697:	09 d0                	or     %edx,%eax
  100699:	50                   	push   %eax
  10069a:	e8 b1 02 00 00       	call   100950 <console_puthex32>
  10069f:	c7 04 24 39 61 10 00 	movl   $0x106139,(%esp)
  1006a6:	e8 75 02 00 00       	call   100920 <console_puts>
  1006ab:	83 c4 10             	add    $0x10,%esp
  1006ae:	81 fb 00 01 00 00    	cmp    $0x100,%ebx
  1006b4:	74 5a                	je     100710 <ata_dump_lba+0xe0>
  1006b6:	83 c6 04             	add    $0x4,%esi
  1006b9:	f6 c3 07             	test   $0x7,%bl
  1006bc:	75 c7                	jne    100685 <ata_dump_lba+0x55>
  1006be:	83 ec 0c             	sub    $0xc,%esp
  1006c1:	56                   	push   %esi
  1006c2:	83 c6 04             	add    $0x4,%esi
  1006c5:	e8 86 02 00 00       	call   100950 <console_puthex32>
  1006ca:	c7 04 24 bc 64 10 00 	movl   $0x1064bc,(%esp)
  1006d1:	e8 4a 02 00 00       	call   100920 <console_puts>
  1006d6:	0f b7 44 5f 02       	movzwl 0x2(%edi,%ebx,2),%eax
  1006db:	0f b7 14 5f          	movzwl (%edi,%ebx,2),%edx
  1006df:	83 c3 02             	add    $0x2,%ebx
  1006e2:	c1 e0 10             	shl    $0x10,%eax
  1006e5:	09 d0                	or     %edx,%eax
  1006e7:	89 04 24             	mov    %eax,(%esp)
  1006ea:	e8 61 02 00 00       	call   100950 <console_puthex32>
  1006ef:	c7 04 24 39 61 10 00 	movl   $0x106139,(%esp)
  1006f6:	e8 25 02 00 00       	call   100920 <console_puts>
  1006fb:	83 c4 10             	add    $0x10,%esp
  1006fe:	eb 80                	jmp    100680 <ata_dump_lba+0x50>
  100700:	83 ec 0c             	sub    $0xc,%esp
  100703:	68 69 60 10 00       	push   $0x106069
  100708:	e8 13 02 00 00       	call   100920 <console_puts>
  10070d:	83 c4 10             	add    $0x10,%esp
  100710:	89 7c 24 10          	mov    %edi,0x10(%esp)
  100714:	5b                   	pop    %ebx
  100715:	5e                   	pop    %esi
  100716:	5f                   	pop    %edi
  100717:	e9 54 16 00 00       	jmp    101d70 <kfree>
  10071c:	c7 44 24 10 51 60 10 	movl   $0x106051,0x10(%esp)
  100723:	00 
  100724:	5b                   	pop    %ebx
  100725:	5e                   	pop    %esi
  100726:	5f                   	pop    %edi
  100727:	e9 f4 01 00 00       	jmp    100920 <console_puts>
  10072c:	83 ec 0c             	sub    $0xc,%esp
  10072f:	68 34 69 10 00       	push   $0x106934
  100734:	e8 e7 01 00 00       	call   100920 <console_puts>
  100739:	83 c4 10             	add    $0x10,%esp
  10073c:	eb d2                	jmp    100710 <ata_dump_lba+0xe0>
  10073e:	66 90                	xchg   %ax,%ax

00100740 <uart_wait>:
  100740:	57                   	push   %edi
  100741:	ba fd 03 00 00       	mov    $0x3fd,%edx
  100746:	56                   	push   %esi
  100747:	89 c6                	mov    %eax,%esi
  100749:	53                   	push   %ebx
  10074a:	ec                   	in     (%dx),%al
  10074b:	89 f2                	mov    %esi,%edx
  10074d:	84 d0                	test   %dl,%al
  10074f:	75 07                	jne    100758 <uart_wait+0x18>
  100751:	83 05 08 d0 10 00 01 	addl   $0x1,0x10d008
  100758:	31 ff                	xor    %edi,%edi
  10075a:	31 c9                	xor    %ecx,%ecx
  10075c:	ba fd 03 00 00       	mov    $0x3fd,%edx
  100761:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  100768:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10076f:	00 
  100770:	ec                   	in     (%dx),%al
  100771:	89 f3                	mov    %esi,%ebx
  100773:	84 d8                	test   %bl,%al
  100775:	75 29                	jne    1007a0 <uart_wait+0x60>
  100777:	9c                   	pushf
  100778:	58                   	pop    %eax
  100779:	f6 c4 02             	test   $0x2,%ah
  10077c:	74 f2                	je     100770 <uart_wait+0x30>
  10077e:	83 c1 01             	add    $0x1,%ecx
  100781:	81 f9 40 0d 03 00    	cmp    $0x30d40,%ecx
  100787:	75 e7                	jne    100770 <uart_wait+0x30>
  100789:	83 c7 01             	add    $0x1,%edi
  10078c:	83 ff 08             	cmp    $0x8,%edi
  10078f:	77 08                	ja     100799 <uart_wait+0x59>
  100791:	83 05 04 d0 10 00 01 	addl   $0x1,0x10d004
  100798:	f4                   	hlt
  100799:	31 c9                	xor    %ecx,%ecx
  10079b:	eb d3                	jmp    100770 <uart_wait+0x30>
  10079d:	8d 76 00             	lea    0x0(%esi),%esi
  1007a0:	5b                   	pop    %ebx
  1007a1:	5e                   	pop    %esi
  1007a2:	5f                   	pop    %edi
  1007a3:	c3                   	ret
  1007a4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  1007a8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1007af:	00 

001007b0 <console_get_stats>:
  1007b0:	53                   	push   %ebx
  1007b1:	8b 4c 24 08          	mov    0x8(%esp),%ecx
  1007b5:	8b 54 24 0c          	mov    0xc(%esp),%edx
  1007b9:	8b 44 24 10          	mov    0x10(%esp),%eax
  1007bd:	85 c9                	test   %ecx,%ecx
  1007bf:	74 08                	je     1007c9 <console_get_stats+0x19>
  1007c1:	8b 1d 0c d0 10 00    	mov    0x10d00c,%ebx
  1007c7:	89 19                	mov    %ebx,(%ecx)
  1007c9:	85 d2                	test   %edx,%edx
  1007cb:	74 08                	je     1007d5 <console_get_stats+0x25>
  1007cd:	8b 0d 08 d0 10 00    	mov    0x10d008,%ecx
  1007d3:	89 0a                	mov    %ecx,(%edx)
  1007d5:	85 c0                	test   %eax,%eax
  1007d7:	74 08                	je     1007e1 <console_get_stats+0x31>
  1007d9:	8b 15 04 d0 10 00    	mov    0x10d004,%edx
  1007df:	89 10                	mov    %edx,(%eax)
  1007e1:	5b                   	pop    %ebx
  1007e2:	c3                   	ret
  1007e3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  1007e8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1007ef:	00 

001007f0 <console_flush>:
  1007f0:	b8 40 00 00 00       	mov    $0x40,%eax
  1007f5:	e9 46 ff ff ff       	jmp    100740 <uart_wait>
  1007fa:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi

00100800 <console_init>:
  100800:	31 c0                	xor    %eax,%eax
  100802:	ba f9 03 00 00       	mov    $0x3f9,%edx
  100807:	ee                   	out    %al,(%dx)
  100808:	b8 80 ff ff ff       	mov    $0xffffff80,%eax
  10080d:	ba fb 03 00 00       	mov    $0x3fb,%edx
  100812:	ee                   	out    %al,(%dx)
  100813:	b8 01 00 00 00       	mov    $0x1,%eax
  100818:	ba f8 03 00 00       	mov    $0x3f8,%edx
  10081d:	ee                   	out    %al,(%dx)
  10081e:	31 c0                	xor    %eax,%eax
  100820:	ba f9 03 00 00       	mov    $0x3f9,%edx
  100825:	ee                   	out    %al,(%dx)
  100826:	b8 03 00 00 00       	mov    $0x3,%eax
  10082b:	ba fb 03 00 00       	mov    $0x3fb,%edx
  100830:	ee                   	out    %al,(%dx)
  100831:	b8 c7 ff ff ff       	mov    $0xffffffc7,%eax
  100836:	ba fa 03 00 00       	mov    $0x3fa,%edx
  10083b:	ee                   	out    %al,(%dx)
  10083c:	b8 0b 00 00 00       	mov    $0xb,%eax
  100841:	ba fc 03 00 00       	mov    $0x3fc,%edx
  100846:	ee                   	out    %al,(%dx)
  100847:	c3                   	ret
  100848:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10084f:	00 

00100850 <console_putc>:
  100850:	57                   	push   %edi
  100851:	56                   	push   %esi
  100852:	8b 35 0c d0 10 00    	mov    0x10d00c,%esi
  100858:	53                   	push   %ebx
  100859:	8b 5c 24 10          	mov    0x10(%esp),%ebx
  10085d:	89 df                	mov    %ebx,%edi
  10085f:	80 fb 0a             	cmp    $0xa,%bl
  100862:	74 2c                	je     100890 <console_putc+0x40>
  100864:	b8 20 00 00 00       	mov    $0x20,%eax
  100869:	0f be db             	movsbl %bl,%ebx
  10086c:	e8 cf fe ff ff       	call   100740 <uart_wait>
  100871:	ba f8 03 00 00       	mov    $0x3f8,%edx
  100876:	89 f8                	mov    %edi,%eax
  100878:	ee                   	out    %al,(%dx)
  100879:	83 c6 01             	add    $0x1,%esi
  10087c:	89 5c 24 10          	mov    %ebx,0x10(%esp)
  100880:	5b                   	pop    %ebx
  100881:	89 35 0c d0 10 00    	mov    %esi,0x10d00c
  100887:	5e                   	pop    %esi
  100888:	5f                   	pop    %edi
  100889:	e9 b2 0a 00 00       	jmp    101340 <gfx_putc>
  10088e:	66 90                	xchg   %ax,%ax
  100890:	b8 20 00 00 00       	mov    $0x20,%eax
  100895:	e8 a6 fe ff ff       	call   100740 <uart_wait>
  10089a:	b8 0d 00 00 00       	mov    $0xd,%eax
  10089f:	ba f8 03 00 00       	mov    $0x3f8,%edx
  1008a4:	ee                   	out    %al,(%dx)
  1008a5:	b8 20 00 00 00       	mov    $0x20,%eax
  1008aa:	e8 91 fe ff ff       	call   100740 <uart_wait>
  1008af:	89 d8                	mov    %ebx,%eax
  1008b1:	ba f8 03 00 00       	mov    $0x3f8,%edx
  1008b6:	ee                   	out    %al,(%dx)
  1008b7:	83 ec 0c             	sub    $0xc,%esp
  1008ba:	83 c6 02             	add    $0x2,%esi
  1008bd:	bb 0a 00 00 00       	mov    $0xa,%ebx
  1008c2:	6a 0a                	push   $0xa
  1008c4:	89 35 0c d0 10 00    	mov    %esi,0x10d00c
  1008ca:	e8 71 0a 00 00       	call   101340 <gfx_putc>
  1008cf:	83 c4 10             	add    $0x10,%esp
  1008d2:	89 5c 24 10          	mov    %ebx,0x10(%esp)
  1008d6:	5b                   	pop    %ebx
  1008d7:	5e                   	pop    %esi
  1008d8:	5f                   	pop    %edi
  1008d9:	e9 62 0a 00 00       	jmp    101340 <gfx_putc>
  1008de:	66 90                	xchg   %ax,%ax

001008e0 <console_clear>:
  1008e0:	53                   	push   %ebx
  1008e1:	bb 92 60 10 00       	mov    $0x106092,%ebx
  1008e6:	83 ec 08             	sub    $0x8,%esp
  1008e9:	e8 e2 0b 00 00       	call   1014d0 <gfx_clear>
  1008ee:	b8 1b 00 00 00       	mov    $0x1b,%eax
  1008f3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  1008f8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1008ff:	00 
  100900:	83 ec 0c             	sub    $0xc,%esp
  100903:	83 c3 01             	add    $0x1,%ebx
  100906:	50                   	push   %eax
  100907:	e8 44 ff ff ff       	call   100850 <console_putc>
  10090c:	0f be 03             	movsbl (%ebx),%eax
  10090f:	83 c4 10             	add    $0x10,%esp
  100912:	81 fb 9d 60 10 00    	cmp    $0x10609d,%ebx
  100918:	75 e6                	jne    100900 <console_clear+0x20>
  10091a:	83 c4 08             	add    $0x8,%esp
  10091d:	5b                   	pop    %ebx
  10091e:	c3                   	ret
  10091f:	90                   	nop

00100920 <console_puts>:
  100920:	53                   	push   %ebx
  100921:	83 ec 08             	sub    $0x8,%esp
  100924:	8b 5c 24 10          	mov    0x10(%esp),%ebx
  100928:	0f be 03             	movsbl (%ebx),%eax
  10092b:	84 c0                	test   %al,%al
  10092d:	74 17                	je     100946 <console_puts+0x26>
  10092f:	90                   	nop
  100930:	83 ec 0c             	sub    $0xc,%esp
  100933:	83 c3 01             	add    $0x1,%ebx
  100936:	50                   	push   %eax
  100937:	e8 14 ff ff ff       	call   100850 <console_putc>
  10093c:	0f be 03             	movsbl (%ebx),%eax
  10093f:	83 c4 10             	add    $0x10,%esp
  100942:	84 c0                	test   %al,%al
  100944:	75 ea                	jne    100930 <console_puts+0x10>
  100946:	83 c4 08             	add    $0x8,%esp
  100949:	5b                   	pop    %ebx
  10094a:	c3                   	ret
  10094b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi

00100950 <console_puthex32>:
  100950:	56                   	push   %esi
  100951:	53                   	push   %ebx
  100952:	bb 1c 00 00 00       	mov    $0x1c,%ebx
  100957:	83 ec 10             	sub    $0x10,%esp
  10095a:	8b 74 24 1c          	mov    0x1c(%esp),%esi
  10095e:	6a 30                	push   $0x30
  100960:	e8 eb fe ff ff       	call   100850 <console_putc>
  100965:	c7 04 24 78 00 00 00 	movl   $0x78,(%esp)
  10096c:	e8 df fe ff ff       	call   100850 <console_putc>
  100971:	83 c4 10             	add    $0x10,%esp
  100974:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  100978:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10097f:	00 
  100980:	89 d9                	mov    %ebx,%ecx
  100982:	89 f0                	mov    %esi,%eax
  100984:	83 ec 0c             	sub    $0xc,%esp
  100987:	83 eb 04             	sub    $0x4,%ebx
  10098a:	d3 e8                	shr    %cl,%eax
  10098c:	83 e0 0f             	and    $0xf,%eax
  10098f:	0f be 80 9e 60 10 00 	movsbl 0x10609e(%eax),%eax
  100996:	50                   	push   %eax
  100997:	e8 b4 fe ff ff       	call   100850 <console_putc>
  10099c:	83 c4 10             	add    $0x10,%esp
  10099f:	83 fb fc             	cmp    $0xfffffffc,%ebx
  1009a2:	75 dc                	jne    100980 <console_puthex32+0x30>
  1009a4:	83 c4 04             	add    $0x4,%esp
  1009a7:	5b                   	pop    %ebx
  1009a8:	5e                   	pop    %esi
  1009a9:	c3                   	ret
  1009aa:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi

001009b0 <console_put_dec>:
  1009b0:	57                   	push   %edi
  1009b1:	56                   	push   %esi
  1009b2:	be cd cc cc cc       	mov    $0xcccccccd,%esi
  1009b7:	53                   	push   %ebx
  1009b8:	31 db                	xor    %ebx,%ebx
  1009ba:	83 ec 10             	sub    $0x10,%esp
  1009bd:	8b 4c 24 20          	mov    0x20(%esp),%ecx
  1009c1:	85 c9                	test   %ecx,%ecx
  1009c3:	0f 84 87 00 00 00    	je     100a50 <console_put_dec+0xa0>
  1009c9:	eb 35                	jmp    100a00 <console_put_dec+0x50>
  1009cb:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  1009d0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1009d7:	00 
  1009d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1009df:	00 
  1009e0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1009e7:	00 
  1009e8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1009ef:	00 
  1009f0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1009f7:	00 
  1009f8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1009ff:	00 
  100a00:	89 c8                	mov    %ecx,%eax
  100a02:	83 c3 01             	add    $0x1,%ebx
  100a05:	f7 e6                	mul    %esi
  100a07:	89 c8                	mov    %ecx,%eax
  100a09:	c1 ea 03             	shr    $0x3,%edx
  100a0c:	8d 3c 92             	lea    (%edx,%edx,4),%edi
  100a0f:	01 ff                	add    %edi,%edi
  100a11:	29 f8                	sub    %edi,%eax
  100a13:	83 c0 30             	add    $0x30,%eax
  100a16:	83 f9 09             	cmp    $0x9,%ecx
  100a19:	89 d1                	mov    %edx,%ecx
  100a1b:	88 44 1c 05          	mov    %al,0x5(%esp,%ebx,1)
  100a1f:	76 05                	jbe    100a26 <console_put_dec+0x76>
  100a21:	83 fb 0a             	cmp    $0xa,%ebx
  100a24:	75 da                	jne    100a00 <console_put_dec+0x50>
  100a26:	8d 5c 1c 05          	lea    0x5(%esp,%ebx,1),%ebx
  100a2a:	8d 74 24 05          	lea    0x5(%esp),%esi
  100a2e:	66 90                	xchg   %ax,%ax
  100a30:	0f be 03             	movsbl (%ebx),%eax
  100a33:	83 ec 0c             	sub    $0xc,%esp
  100a36:	83 eb 01             	sub    $0x1,%ebx
  100a39:	50                   	push   %eax
  100a3a:	e8 11 fe ff ff       	call   100850 <console_putc>
  100a3f:	83 c4 10             	add    $0x10,%esp
  100a42:	39 f3                	cmp    %esi,%ebx
  100a44:	75 ea                	jne    100a30 <console_put_dec+0x80>
  100a46:	83 c4 10             	add    $0x10,%esp
  100a49:	5b                   	pop    %ebx
  100a4a:	5e                   	pop    %esi
  100a4b:	5f                   	pop    %edi
  100a4c:	c3                   	ret
  100a4d:	8d 76 00             	lea    0x0(%esi),%esi
  100a50:	b8 20 00 00 00       	mov    $0x20,%eax
  100a55:	e8 e6 fc ff ff       	call   100740 <uart_wait>
  100a5a:	b8 30 00 00 00       	mov    $0x30,%eax
  100a5f:	ba f8 03 00 00       	mov    $0x3f8,%edx
  100a64:	ee                   	out    %al,(%dx)
  100a65:	83 05 0c d0 10 00 01 	addl   $0x1,0x10d00c
  100a6c:	c7 44 24 20 30 00 00 	movl   $0x30,0x20(%esp)
  100a73:	00 
  100a74:	83 c4 10             	add    $0x10,%esp
  100a77:	5b                   	pop    %ebx
  100a78:	5e                   	pop    %esi
  100a79:	5f                   	pop    %edi
  100a7a:	e9 c1 08 00 00       	jmp    101340 <gfx_putc>
  100a7f:	90                   	nop

00100a80 <console_getchar>:
  100a80:	ba fd 03 00 00       	mov    $0x3fd,%edx
  100a85:	ec                   	in     (%dx),%al
  100a86:	83 e0 01             	and    $0x1,%eax
  100a89:	75 05                	jne    100a90 <console_getchar+0x10>
  100a8b:	c3                   	ret
  100a8c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  100a90:	ba f8 03 00 00       	mov    $0x3f8,%edx
  100a95:	ec                   	in     (%dx),%al
  100a96:	c3                   	ret
  100a97:	90                   	nop
  100a98:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  100a9f:	00 

00100aa0 <console_poll_input>:
  100aa0:	53                   	push   %ebx
  100aa1:	83 ec 14             	sub    $0x14,%esp
  100aa4:	6a 01                	push   $0x1
  100aa6:	e8 95 18 00 00       	call   102340 <input_source_active>
  100aab:	83 c4 10             	add    $0x10,%esp
  100aae:	ba fd 03 00 00       	mov    $0x3fd,%edx
  100ab3:	85 c0                	test   %eax,%eax
  100ab5:	74 31                	je     100ae8 <console_poll_input+0x48>
  100ab7:	ec                   	in     (%dx),%al
  100ab8:	a8 01                	test   $0x1,%al
  100aba:	75 0c                	jne    100ac8 <console_poll_input+0x28>
  100abc:	83 c4 08             	add    $0x8,%esp
  100abf:	5b                   	pop    %ebx
  100ac0:	c3                   	ret
  100ac1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  100ac8:	ba f8 03 00 00       	mov    $0x3f8,%edx
  100acd:	ec                   	in     (%dx),%al
  100ace:	84 c0                	test   %al,%al
  100ad0:	74 ea                	je     100abc <console_poll_input+0x1c>
  100ad2:	83 ec 0c             	sub    $0xc,%esp
  100ad5:	0f be c0             	movsbl %al,%eax
  100ad8:	50                   	push   %eax
  100ad9:	e8 82 18 00 00       	call   102360 <input_push>
  100ade:	83 c4 10             	add    $0x10,%esp
  100ae1:	eb d9                	jmp    100abc <console_poll_input+0x1c>
  100ae3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  100ae8:	ec                   	in     (%dx),%al
  100ae9:	a8 01                	test   $0x1,%al
  100aeb:	74 cf                	je     100abc <console_poll_input+0x1c>
  100aed:	ba f8 03 00 00       	mov    $0x3f8,%edx
  100af2:	ec                   	in     (%dx),%al
  100af3:	3c 0d                	cmp    $0xd,%al
  100af5:	74 04                	je     100afb <console_poll_input+0x5b>
  100af7:	3c 0a                	cmp    $0xa,%al
  100af9:	75 c1                	jne    100abc <console_poll_input+0x1c>
  100afb:	83 ec 0c             	sub    $0xc,%esp
  100afe:	bb 7c 69 10 00       	mov    $0x10697c,%ebx
  100b03:	6a 03                	push   $0x3
  100b05:	e8 16 18 00 00       	call   102320 <input_set_source>
  100b0a:	83 c4 10             	add    $0x10,%esp
  100b0d:	b8 0a 00 00 00       	mov    $0xa,%eax
  100b12:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  100b18:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  100b1f:	00 
  100b20:	83 ec 0c             	sub    $0xc,%esp
  100b23:	83 c3 01             	add    $0x1,%ebx
  100b26:	50                   	push   %eax
  100b27:	e8 24 fd ff ff       	call   100850 <console_putc>
  100b2c:	0f be 03             	movsbl (%ebx),%eax
  100b2f:	83 c4 10             	add    $0x10,%esp
  100b32:	81 fb c0 69 10 00    	cmp    $0x1069c0,%ebx
  100b38:	75 e6                	jne    100b20 <console_poll_input+0x80>
  100b3a:	83 ec 0c             	sub    $0xc,%esp
  100b3d:	6a 0a                	push   $0xa
  100b3f:	e8 1c 18 00 00       	call   102360 <input_push>
  100b44:	83 c4 10             	add    $0x10,%esp
  100b47:	83 c4 08             	add    $0x8,%esp
  100b4a:	5b                   	pop    %ebx
  100b4b:	c3                   	ret
  100b4c:	66 90                	xchg   %ax,%ax
  100b4e:	66 90                	xchg   %ax,%ax

00100b50 <gdt_init>:
  100b50:	b8 2f 00 00 00       	mov    $0x2f,%eax
  100b55:	83 ec 18             	sub    $0x18,%esp
  100b58:	b9 89 00 00 00       	mov    $0x89,%ecx
  100b5d:	c7 05 22 d0 10 00 40 	movl   $0x10d040,0x10d022
  100b64:	d0 10 00 
  100b67:	66 a3 20 d0 10 00    	mov    %ax,0x10d020
  100b6d:	b8 a0 e1 12 00       	mov    $0x12e1a0,%eax
  100b72:	68 20 d0 10 00       	push   $0x10d020
  100b77:	89 c2                	mov    %eax,%edx
  100b79:	c1 ea 10             	shr    $0x10,%edx
  100b7c:	66 a3 6a d0 10 00    	mov    %ax,0x10d06a
  100b82:	c1 e8 18             	shr    $0x18,%eax
  100b85:	88 15 6c d0 10 00    	mov    %dl,0x10d06c
  100b8b:	ba 67 00 00 00       	mov    $0x67,%edx
  100b90:	c7 05 40 d0 10 00 00 	movl   $0x0,0x10d040
  100b97:	00 00 00 
  100b9a:	c7 05 44 d0 10 00 00 	movl   $0x0,0x10d044
  100ba1:	00 00 00 
  100ba4:	c7 05 48 d0 10 00 ff 	movl   $0xffff,0x10d048
  100bab:	ff 00 00 
  100bae:	c7 05 4c d0 10 00 00 	movl   $0xcf9a00,0x10d04c
  100bb5:	9a cf 00 
  100bb8:	c7 05 50 d0 10 00 ff 	movl   $0xffff,0x10d050
  100bbf:	ff 00 00 
  100bc2:	c7 05 54 d0 10 00 00 	movl   $0xcf9200,0x10d054
  100bc9:	92 cf 00 
  100bcc:	c7 05 58 d0 10 00 ff 	movl   $0xffff,0x10d058
  100bd3:	ff 00 00 
  100bd6:	c7 05 5c d0 10 00 00 	movl   $0xcffa00,0x10d05c
  100bdd:	fa cf 00 
  100be0:	c7 05 60 d0 10 00 ff 	movl   $0xffff,0x10d060
  100be7:	ff 00 00 
  100bea:	c7 05 64 d0 10 00 00 	movl   $0xcff200,0x10d064
  100bf1:	f2 cf 00 
  100bf4:	a2 6f d0 10 00       	mov    %al,0x10d06f
  100bf9:	66 89 15 68 d0 10 00 	mov    %dx,0x10d068
  100c00:	66 89 0d 6d d0 10 00 	mov    %cx,0x10d06d
  100c07:	e8 44 f4 ff ff       	call   100050 <gdt_flush>
  100c0c:	83 c4 1c             	add    $0x1c,%esp
  100c0f:	e9 cb f5 ff ff       	jmp    1001df <tss_flush>
  100c14:	66 90                	xchg   %ax,%ax
  100c16:	66 90                	xchg   %ax,%ax
  100c18:	66 90                	xchg   %ax,%ax
  100c1a:	66 90                	xchg   %ax,%ax
  100c1c:	66 90                	xchg   %ax,%ax
  100c1e:	66 90                	xchg   %ax,%ax

00100c20 <draw_char>:
  100c20:	55                   	push   %ebp
  100c21:	57                   	push   %edi
  100c22:	56                   	push   %esi
  100c23:	53                   	push   %ebx
  100c24:	89 c3                	mov    %eax,%ebx
  100c26:	83 ec 0c             	sub    $0xc,%esp
  100c29:	80 f9 7e             	cmp    $0x7e,%cl
  100c2c:	0f 87 a5 00 00 00    	ja     100cd7 <draw_char+0xb7>
  100c32:	0f be c1             	movsbl %cl,%eax
  100c35:	83 e8 20             	sub    $0x20,%eax
  100c38:	c1 e0 04             	shl    $0x4,%eax
  100c3b:	8d 88 00 76 10 00    	lea    0x107600(%eax),%ecx
  100c41:	0f b6 80 00 76 10 00 	movzbl 0x107600(%eax),%eax
  100c48:	8b 35 9c d0 10 00    	mov    0x10d09c,%esi
  100c4e:	8b 2d 78 d0 10 00    	mov    0x10d078,%ebp
  100c54:	8b 3d 74 d0 10 00    	mov    0x10d074,%edi
  100c5a:	0f af d6             	imul   %esi,%edx
  100c5d:	89 2c 24             	mov    %ebp,(%esp)
  100c60:	8d 69 01             	lea    0x1(%ecx),%ebp
  100c63:	89 74 24 08          	mov    %esi,0x8(%esp)
  100c67:	8b 34 24             	mov    (%esp),%esi
  100c6a:	8d 14 5a             	lea    (%edx,%ebx,2),%edx
  100c6d:	8d 59 10             	lea    0x10(%ecx),%ebx
  100c70:	89 5c 24 04          	mov    %ebx,0x4(%esp)
  100c74:	c1 e2 04             	shl    $0x4,%edx
  100c77:	03 15 a0 d0 10 00    	add    0x10d0a0,%edx
  100c7d:	8d 76 00             	lea    0x0(%esi),%esi
  100c80:	89 2c 24             	mov    %ebp,(%esp)
  100c83:	31 c9                	xor    %ecx,%ecx
  100c85:	eb 19                	jmp    100ca0 <draw_char+0x80>
  100c87:	90                   	nop
  100c88:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  100c8f:	00 
  100c90:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  100c97:	00 
  100c98:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  100c9f:	00 
  100ca0:	bd 80 00 00 00       	mov    $0x80,%ebp
  100ca5:	d3 ed                	shr    %cl,%ebp
  100ca7:	85 c5                	test   %eax,%ebp
  100ca9:	89 fd                	mov    %edi,%ebp
  100cab:	0f 45 ee             	cmovne %esi,%ebp
  100cae:	89 2c 8a             	mov    %ebp,(%edx,%ecx,4)
  100cb1:	83 c1 01             	add    $0x1,%ecx
  100cb4:	83 f9 08             	cmp    $0x8,%ecx
  100cb7:	75 e7                	jne    100ca0 <draw_char+0x80>
  100cb9:	8b 2c 24             	mov    (%esp),%ebp
  100cbc:	3b 6c 24 04          	cmp    0x4(%esp),%ebp
  100cc0:	74 0d                	je     100ccf <draw_char+0xaf>
  100cc2:	0f b6 45 00          	movzbl 0x0(%ebp),%eax
  100cc6:	03 54 24 08          	add    0x8(%esp),%edx
  100cca:	83 c5 01             	add    $0x1,%ebp
  100ccd:	eb b1                	jmp    100c80 <draw_char+0x60>
  100ccf:	83 c4 0c             	add    $0xc,%esp
  100cd2:	5b                   	pop    %ebx
  100cd3:	5e                   	pop    %esi
  100cd4:	5f                   	pop    %edi
  100cd5:	5d                   	pop    %ebp
  100cd6:	c3                   	ret
  100cd7:	31 c0                	xor    %eax,%eax
  100cd9:	b9 00 76 10 00       	mov    $0x107600,%ecx
  100cde:	e9 65 ff ff ff       	jmp    100c48 <draw_char+0x28>
  100ce3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  100ce8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  100cef:	00 

00100cf0 <gfx_clear.part.0>:
  100cf0:	55                   	push   %ebp
  100cf1:	57                   	push   %edi
  100cf2:	56                   	push   %esi
  100cf3:	53                   	push   %ebx
  100cf4:	83 ec 04             	sub    $0x4,%esp
  100cf7:	8b 3d 88 d0 10 00    	mov    0x10d088,%edi
  100cfd:	85 ff                	test   %edi,%edi
  100cff:	74 53                	je     100d54 <gfx_clear.part.0+0x64>
  100d01:	a1 98 d0 10 00       	mov    0x10d098,%eax
  100d06:	85 c0                	test   %eax,%eax
  100d08:	74 66                	je     100d70 <gfx_clear.part.0+0x80>
  100d0a:	83 e8 01             	sub    $0x1,%eax
  100d0d:	8b 0d 74 d0 10 00    	mov    0x10d074,%ecx
  100d13:	8b 2d 9c d0 10 00    	mov    0x10d09c,%ebp
  100d19:	31 f6                	xor    %esi,%esi
  100d1b:	89 04 24             	mov    %eax,(%esp)
  100d1e:	8b 1d a0 d0 10 00    	mov    0x10d0a0,%ebx
  100d24:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  100d28:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  100d2f:	00 
  100d30:	8b 04 24             	mov    (%esp),%eax
  100d33:	89 da                	mov    %ebx,%edx
  100d35:	8d 76 00             	lea    0x0(%esi),%esi
  100d38:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  100d3f:	00 
  100d40:	83 c2 04             	add    $0x4,%edx
  100d43:	89 4a fc             	mov    %ecx,-0x4(%edx)
  100d46:	83 e8 01             	sub    $0x1,%eax
  100d49:	73 f5                	jae    100d40 <gfx_clear.part.0+0x50>
  100d4b:	83 c6 01             	add    $0x1,%esi
  100d4e:	01 eb                	add    %ebp,%ebx
  100d50:	39 f7                	cmp    %esi,%edi
  100d52:	75 dc                	jne    100d30 <gfx_clear.part.0+0x40>
  100d54:	c7 05 84 d0 10 00 00 	movl   $0x0,0x10d084
  100d5b:	00 00 00 
  100d5e:	c7 05 80 d0 10 00 00 	movl   $0x0,0x10d080
  100d65:	00 00 00 
  100d68:	83 c4 04             	add    $0x4,%esp
  100d6b:	5b                   	pop    %ebx
  100d6c:	5e                   	pop    %esi
  100d6d:	5f                   	pop    %edi
  100d6e:	5d                   	pop    %ebp
  100d6f:	c3                   	ret
  100d70:	8d 50 01             	lea    0x1(%eax),%edx
  100d73:	39 d7                	cmp    %edx,%edi
  100d75:	74 dd                	je     100d54 <gfx_clear.part.0+0x64>
  100d77:	83 c0 02             	add    $0x2,%eax
  100d7a:	39 c7                	cmp    %eax,%edi
  100d7c:	75 f2                	jne    100d70 <gfx_clear.part.0+0x80>
  100d7e:	eb d4                	jmp    100d54 <gfx_clear.part.0+0x64>

00100d80 <gfx_activate>:
  100d80:	55                   	push   %ebp
  100d81:	57                   	push   %edi
  100d82:	56                   	push   %esi
  100d83:	53                   	push   %ebx
  100d84:	83 ec 1c             	sub    $0x1c,%esp
  100d87:	8b 5c 24 30          	mov    0x30(%esp),%ebx
  100d8b:	8b 6c 24 3c          	mov    0x3c(%esp),%ebp
  100d8f:	89 04 24             	mov    %eax,(%esp)
  100d92:	89 54 24 04          	mov    %edx,0x4(%esp)
  100d96:	8b 74 24 40          	mov    0x40(%esp),%esi
  100d9a:	89 4c 24 08          	mov    %ecx,0x8(%esp)
  100d9e:	83 7c 24 04 00       	cmpl   $0x0,0x4(%esp)
  100da3:	0f 87 29 05 00 00    	ja     1012d2 <gfx_activate+0x552>
  100da9:	8b 44 24 34          	mov    0x34(%esp),%eax
  100dad:	f7 e3                	mul    %ebx
  100daf:	03 04 24             	add    (%esp),%eax
  100db2:	13 54 24 04          	adc    0x4(%esp),%edx
  100db6:	89 d1                	mov    %edx,%ecx
  100db8:	89 c2                	mov    %eax,%edx
  100dba:	31 c0                	xor    %eax,%eax
  100dbc:	39 d0                	cmp    %edx,%eax
  100dbe:	b8 01 00 00 00       	mov    $0x1,%eax
  100dc3:	19 c8                	sbb    %ecx,%eax
  100dc5:	0f 82 07 05 00 00    	jb     1012d2 <gfx_activate+0x552>
  100dcb:	8b 44 24 34          	mov    0x34(%esp),%eax
  100dcf:	89 1d 94 d0 10 00    	mov    %ebx,0x10d094
  100dd5:	a3 9c d0 10 00       	mov    %eax,0x10d09c
  100dda:	8b 44 24 08          	mov    0x8(%esp),%eax
  100dde:	a3 98 d0 10 00       	mov    %eax,0x10d098
  100de3:	8d 45 ff             	lea    -0x1(%ebp),%eax
  100de6:	3c 01                	cmp    $0x1,%al
  100de8:	0f 87 17 05 00 00    	ja     101305 <gfx_activate+0x585>
  100dee:	83 7c 24 38 20       	cmpl   $0x20,0x38(%esp)
  100df3:	0f 85 f7 04 00 00    	jne    1012f0 <gfx_activate+0x570>
  100df9:	0f b6 06             	movzbl (%esi),%eax
  100dfc:	0f b6 56 02          	movzbl 0x2(%esi),%edx
  100e00:	0f b6 4e 04          	movzbl 0x4(%esi),%ecx
  100e04:	8b 3c 24             	mov    (%esp),%edi
  100e07:	a2 08 c0 10 00       	mov    %al,0x10c008
  100e0c:	0f b6 46 01          	movzbl 0x1(%esi),%eax
  100e10:	88 15 07 c0 10 00    	mov    %dl,0x10c007
  100e16:	0f b6 56 03          	movzbl 0x3(%esi),%edx
  100e1a:	84 c0                	test   %al,%al
  100e1c:	a2 06 c0 10 00       	mov    %al,0x10c006
  100e21:	0f b6 76 05          	movzbl 0x5(%esi),%esi
  100e25:	0f 94 c0             	sete   %al
  100e28:	84 d2                	test   %dl,%dl
  100e2a:	88 15 05 c0 10 00    	mov    %dl,0x10c005
  100e30:	0f 94 c2             	sete   %dl
  100e33:	88 0d 7c d0 10 00    	mov    %cl,0x10d07c
  100e39:	89 f1                	mov    %esi,%ecx
  100e3b:	08 d0                	or     %dl,%al
  100e3d:	88 0d 04 c0 10 00    	mov    %cl,0x10c004
  100e43:	75 04                	jne    100e49 <gfx_activate+0xc9>
  100e45:	84 c9                	test   %cl,%cl
  100e47:	75 49                	jne    100e92 <gfx_activate+0x112>
  100e49:	83 ec 0c             	sub    $0xc,%esp
  100e4c:	68 6c 6a 10 00       	push   $0x106a6c
  100e51:	e8 ca fa ff ff       	call   100920 <console_puts>
  100e56:	a1 9c d0 10 00       	mov    0x10d09c,%eax
  100e5b:	c6 05 08 c0 10 00 10 	movb   $0x10,0x10c008
  100e62:	c6 05 06 c0 10 00 08 	movb   $0x8,0x10c006
  100e69:	8b 1d 94 d0 10 00    	mov    0x10d094,%ebx
  100e6f:	c6 05 07 c0 10 00 08 	movb   $0x8,0x10c007
  100e76:	c6 05 05 c0 10 00 08 	movb   $0x8,0x10c005
  100e7d:	c6 05 7c d0 10 00 00 	movb   $0x0,0x10d07c
  100e84:	c6 05 04 c0 10 00 08 	movb   $0x8,0x10c004
  100e8b:	89 44 24 44          	mov    %eax,0x44(%esp)
  100e8f:	83 c4 10             	add    $0x10,%esp
  100e92:	8b 44 24 34          	mov    0x34(%esp),%eax
  100e96:	85 c0                	test   %eax,%eax
  100e98:	0f 84 1f 04 00 00    	je     1012bd <gfx_activate+0x53d>
  100e9e:	85 ff                	test   %edi,%edi
  100ea0:	0f 84 17 04 00 00    	je     1012bd <gfx_activate+0x53d>
  100ea6:	8b 4c 24 34          	mov    0x34(%esp),%ecx
  100eaa:	8b 15 98 d0 10 00    	mov    0x10d098,%edx
  100eb0:	0f af cb             	imul   %ebx,%ecx
  100eb3:	85 d2                	test   %edx,%edx
  100eb5:	0f 94 c0             	sete   %al
  100eb8:	85 db                	test   %ebx,%ebx
  100eba:	89 cd                	mov    %ecx,%ebp
  100ebc:	0f 94 c1             	sete   %cl
  100ebf:	08 c8                	or     %cl,%al
  100ec1:	0f 85 f6 03 00 00    	jne    1012bd <gfx_activate+0x53d>
  100ec7:	81 fd 00 00 00 01    	cmp    $0x1000000,%ebp
  100ecd:	0f 87 ea 03 00 00    	ja     1012bd <gfx_activate+0x53d>
  100ed3:	8b 44 24 34          	mov    0x34(%esp),%eax
  100ed7:	c1 e8 02             	shr    $0x2,%eax
  100eda:	39 c2                	cmp    %eax,%edx
  100edc:	0f 82 b6 01 00 00    	jb     101098 <gfx_activate+0x318>
  100ee2:	8b 74 24 34          	mov    0x34(%esp),%esi
  100ee6:	8d 83 00 02 00 00    	lea    0x200(%ebx),%eax
  100eec:	0f af f0             	imul   %eax,%esi
  100eef:	81 fe 00 00 00 01    	cmp    $0x1000000,%esi
  100ef5:	77 61                	ja     100f58 <gfx_activate+0x1d8>
  100ef7:	a3 88 d0 10 00       	mov    %eax,0x10d088
  100efc:	bb 00 00 00 e0       	mov    $0xe0000000,%ebx
  100f01:	81 c7 00 00 00 20    	add    $0x20000000,%edi
  100f07:	85 f6                	test   %esi,%esi
  100f09:	75 15                	jne    100f20 <gfx_activate+0x1a0>
  100f0b:	eb 6b                	jmp    100f78 <gfx_activate+0x1f8>
  100f0d:	8d 76 00             	lea    0x0(%esi),%esi
  100f10:	8d 83 00 10 00 20    	lea    0x20001000(%ebx),%eax
  100f16:	39 f0                	cmp    %esi,%eax
  100f18:	73 5e                	jae    100f78 <gfx_activate+0x1f8>
  100f1a:	81 c3 00 10 00 00    	add    $0x1000,%ebx
  100f20:	83 ec 04             	sub    $0x4,%esp
  100f23:	8d 04 1f             	lea    (%edi,%ebx,1),%eax
  100f26:	6a 00                	push   $0x0
  100f28:	50                   	push   %eax
  100f29:	53                   	push   %ebx
  100f2a:	e8 d1 4d 00 00       	call   105d00 <vmm_map_page>
  100f2f:	83 c4 10             	add    $0x10,%esp
  100f32:	85 c0                	test   %eax,%eax
  100f34:	74 da                	je     100f10 <gfx_activate+0x190>
  100f36:	83 ec 0c             	sub    $0xc,%esp
  100f39:	68 74 6b 10 00       	push   $0x106b74
  100f3e:	e8 dd f9 ff ff       	call   100920 <console_puts>
  100f43:	83 c4 10             	add    $0x10,%esp
  100f46:	83 c4 1c             	add    $0x1c,%esp
  100f49:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  100f4e:	5b                   	pop    %ebx
  100f4f:	5e                   	pop    %esi
  100f50:	5f                   	pop    %edi
  100f51:	5d                   	pop    %ebp
  100f52:	c3                   	ret
  100f53:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  100f58:	b8 00 00 00 01       	mov    $0x1000000,%eax
  100f5d:	31 d2                	xor    %edx,%edx
  100f5f:	8b 74 24 34          	mov    0x34(%esp),%esi
  100f63:	29 e8                	sub    %ebp,%eax
  100f65:	f7 74 24 34          	divl   0x34(%esp)
  100f69:	83 e0 f0             	and    $0xfffffff0,%eax
  100f6c:	01 d8                	add    %ebx,%eax
  100f6e:	0f af f0             	imul   %eax,%esi
  100f71:	eb 84                	jmp    100ef7 <gfx_activate+0x177>
  100f73:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  100f78:	83 ec 0c             	sub    $0xc,%esp
  100f7b:	68 38 6b 10 00       	push   $0x106b38
  100f80:	e8 9b f9 ff ff       	call   100920 <console_puts>
  100f85:	a1 98 d0 10 00       	mov    0x10d098,%eax
  100f8a:	b9 08 00 00 00       	mov    $0x8,%ecx
  100f8f:	83 c4 10             	add    $0x10,%esp
  100f92:	8b 15 10 c0 10 00    	mov    0x10c010,%edx
  100f98:	c7 05 a0 d0 10 00 00 	movl   $0xe0000000,0x10d0a0
  100f9f:	00 00 e0 
  100fa2:	c7 05 84 d0 10 00 00 	movl   $0x0,0x10d084
  100fa9:	00 00 00 
  100fac:	c1 e8 03             	shr    $0x3,%eax
  100faf:	a3 90 d0 10 00       	mov    %eax,0x10d090
  100fb4:	0f b6 fe             	movzbl %dh,%edi
  100fb7:	a1 94 d0 10 00       	mov    0x10d094,%eax
  100fbc:	0f b6 ea             	movzbl %dl,%ebp
  100fbf:	c7 05 80 d0 10 00 00 	movl   $0x0,0x10d080
  100fc6:	00 00 00 
  100fc9:	c1 e8 04             	shr    $0x4,%eax
  100fcc:	a3 8c d0 10 00       	mov    %eax,0x10d08c
  100fd1:	89 d0                	mov    %edx,%eax
  100fd3:	0f b6 15 06 c0 10 00 	movzbl 0x10c006,%edx
  100fda:	c1 e8 10             	shr    $0x10,%eax
  100fdd:	0f b6 c0             	movzbl %al,%eax
  100fe0:	29 d1                	sub    %edx,%ecx
  100fe2:	89 c3                	mov    %eax,%ebx
  100fe4:	d3 eb                	shr    %cl,%ebx
  100fe6:	89 d9                	mov    %ebx,%ecx
  100fe8:	89 d3                	mov    %edx,%ebx
  100fea:	81 e3 f7 00 00 00    	and    $0xf7,%ebx
  100ff0:	88 5c 24 0e          	mov    %bl,0xe(%esp)
  100ff4:	0f b6 1d 05 c0 10 00 	movzbl 0x10c005,%ebx
  100ffb:	0f 45 c1             	cmovne %ecx,%eax
  100ffe:	89 d9                	mov    %ebx,%ecx
  101000:	81 e1 f7 00 00 00    	and    $0xf7,%ecx
  101006:	88 4c 24 0f          	mov    %cl,0xf(%esp)
  10100a:	74 3c                	je     101048 <gfx_activate+0x2c8>
  10100c:	b9 08 00 00 00       	mov    $0x8,%ecx
  101011:	29 d9                	sub    %ebx,%ecx
  101013:	d3 ef                	shr    %cl,%edi
  101015:	0f b6 0d 04 c0 10 00 	movzbl 0x10c004,%ecx
  10101c:	88 0c 24             	mov    %cl,(%esp)
  10101f:	81 e1 f7 00 00 00    	and    $0xf7,%ecx
  101025:	88 4c 24 08          	mov    %cl,0x8(%esp)
  101029:	75 37                	jne    101062 <gfx_activate+0x2e2>
  10102b:	31 f6                	xor    %esi,%esi
  10102d:	84 d2                	test   %dl,%dl
  10102f:	0f 85 b1 00 00 00    	jne    1010e6 <gfx_activate+0x366>
  101035:	0f b6 0d 07 c0 10 00 	movzbl 0x10c007,%ecx
  10103c:	d3 e7                	shl    %cl,%edi
  10103e:	09 fe                	or     %edi,%esi
  101040:	e9 b4 00 00 00       	jmp    1010f9 <gfx_activate+0x379>
  101045:	8d 76 00             	lea    0x0(%esi),%esi
  101048:	0f b6 0d 04 c0 10 00 	movzbl 0x10c004,%ecx
  10104f:	88 0c 24             	mov    %cl,(%esp)
  101052:	81 e1 f7 00 00 00    	and    $0xf7,%ecx
  101058:	88 4c 24 08          	mov    %cl,0x8(%esp)
  10105c:	0f 84 7e 00 00 00    	je     1010e0 <gfx_activate+0x360>
  101062:	b9 08 00 00 00       	mov    $0x8,%ecx
  101067:	2a 0c 24             	sub    (%esp),%cl
  10106a:	d3 ed                	shr    %cl,%ebp
  10106c:	84 d2                	test   %dl,%dl
  10106e:	0f 85 24 01 00 00    	jne    101198 <gfx_activate+0x418>
  101074:	31 f6                	xor    %esi,%esi
  101076:	84 db                	test   %bl,%bl
  101078:	74 0b                	je     101085 <gfx_activate+0x305>
  10107a:	0f b6 0d 07 c0 10 00 	movzbl 0x10c007,%ecx
  101081:	d3 e7                	shl    %cl,%edi
  101083:	89 fe                	mov    %edi,%esi
  101085:	0f b6 0d 7c d0 10 00 	movzbl 0x10d07c,%ecx
  10108c:	d3 e5                	shl    %cl,%ebp
  10108e:	09 ee                	or     %ebp,%esi
  101090:	eb 76                	jmp    101108 <gfx_activate+0x388>
  101092:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  101098:	83 ec 0c             	sub    $0xc,%esp
  10109b:	68 e4 6a 10 00       	push   $0x106ae4
  1010a0:	e8 7b f8 ff ff       	call   100920 <console_puts>
  1010a5:	a1 9c d0 10 00       	mov    0x10d09c,%eax
  1010aa:	c1 e8 02             	shr    $0x2,%eax
  1010ad:	89 04 24             	mov    %eax,(%esp)
  1010b0:	e8 fb f8 ff ff       	call   1009b0 <console_put_dec>
  1010b5:	c7 04 24 4f 60 10 00 	movl   $0x10604f,(%esp)
  1010bc:	e8 5f f8 ff ff       	call   100920 <console_puts>
  1010c1:	a1 9c d0 10 00       	mov    0x10d09c,%eax
  1010c6:	8b 1d 94 d0 10 00    	mov    0x10d094,%ebx
  1010cc:	89 44 24 44          	mov    %eax,0x44(%esp)
  1010d0:	c1 e8 02             	shr    $0x2,%eax
  1010d3:	83 c4 10             	add    $0x10,%esp
  1010d6:	a3 98 d0 10 00       	mov    %eax,0x10d098
  1010db:	e9 02 fe ff ff       	jmp    100ee2 <gfx_activate+0x162>
  1010e0:	31 f6                	xor    %esi,%esi
  1010e2:	84 d2                	test   %dl,%dl
  1010e4:	74 0b                	je     1010f1 <gfx_activate+0x371>
  1010e6:	0f b6 0d 08 c0 10 00 	movzbl 0x10c008,%ecx
  1010ed:	d3 e0                	shl    %cl,%eax
  1010ef:	89 c6                	mov    %eax,%esi
  1010f1:	84 db                	test   %bl,%bl
  1010f3:	0f 85 3c ff ff ff    	jne    101035 <gfx_activate+0x2b5>
  1010f9:	c6 44 24 08 00       	movb   $0x0,0x8(%esp)
  1010fe:	80 3c 24 00          	cmpb   $0x0,(%esp)
  101102:	0f 85 df 01 00 00    	jne    1012e7 <gfx_activate+0x567>
  101108:	a1 0c c0 10 00       	mov    0x10c00c,%eax
  10110d:	89 35 78 d0 10 00    	mov    %esi,0x10d078
  101113:	89 c1                	mov    %eax,%ecx
  101115:	0f b6 fc             	movzbl %ah,%edi
  101118:	0f b6 c0             	movzbl %al,%eax
  10111b:	c1 e9 10             	shr    $0x10,%ecx
  10111e:	0f b6 f1             	movzbl %cl,%esi
  101121:	80 7c 24 0e 00       	cmpb   $0x0,0xe(%esp)
  101126:	0f 84 94 00 00 00    	je     1011c0 <gfx_activate+0x440>
  10112c:	bd 08 00 00 00       	mov    $0x8,%ebp
  101131:	89 e9                	mov    %ebp,%ecx
  101133:	29 d1                	sub    %edx,%ecx
  101135:	d3 ee                	shr    %cl,%esi
  101137:	80 7c 24 0f 00       	cmpb   $0x0,0xf(%esp)
  10113c:	0f 85 c6 00 00 00    	jne    101208 <gfx_activate+0x488>
  101142:	80 7c 24 08 00       	cmpb   $0x0,0x8(%esp)
  101147:	0f 84 53 01 00 00    	je     1012a0 <gfx_activate+0x520>
  10114d:	89 e9                	mov    %ebp,%ecx
  10114f:	2a 0c 24             	sub    (%esp),%cl
  101152:	d3 e8                	shr    %cl,%eax
  101154:	0f b6 0d 08 c0 10 00 	movzbl 0x10c008,%ecx
  10115b:	89 f2                	mov    %esi,%edx
  10115d:	d3 e2                	shl    %cl,%edx
  10115f:	84 db                	test   %bl,%bl
  101161:	0f 85 c4 00 00 00    	jne    10122b <gfx_activate+0x4ab>
  101167:	0f b6 0d 7c d0 10 00 	movzbl 0x10d07c,%ecx
  10116e:	d3 e0                	shl    %cl,%eax
  101170:	09 c2                	or     %eax,%edx
  101172:	89 15 74 d0 10 00    	mov    %edx,0x10d074
  101178:	c7 05 70 d0 10 00 01 	movl   $0x1,0x10d070
  10117f:	00 00 00 
  101182:	e8 69 fb ff ff       	call   100cf0 <gfx_clear.part.0>
  101187:	83 c4 1c             	add    $0x1c,%esp
  10118a:	31 c0                	xor    %eax,%eax
  10118c:	5b                   	pop    %ebx
  10118d:	5e                   	pop    %esi
  10118e:	5f                   	pop    %edi
  10118f:	5d                   	pop    %ebp
  101190:	c3                   	ret
  101191:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  101198:	0f b6 0d 08 c0 10 00 	movzbl 0x10c008,%ecx
  10119f:	d3 e0                	shl    %cl,%eax
  1011a1:	89 c6                	mov    %eax,%esi
  1011a3:	84 db                	test   %bl,%bl
  1011a5:	0f 84 da fe ff ff    	je     101085 <gfx_activate+0x305>
  1011ab:	0f b6 0d 07 c0 10 00 	movzbl 0x10c007,%ecx
  1011b2:	89 f8                	mov    %edi,%eax
  1011b4:	d3 e0                	shl    %cl,%eax
  1011b6:	09 c6                	or     %eax,%esi
  1011b8:	e9 c8 fe ff ff       	jmp    101085 <gfx_activate+0x305>
  1011bd:	8d 76 00             	lea    0x0(%esi),%esi
  1011c0:	80 7c 24 0f 00       	cmpb   $0x0,0xf(%esp)
  1011c5:	74 79                	je     101240 <gfx_activate+0x4c0>
  1011c7:	bd 08 00 00 00       	mov    $0x8,%ebp
  1011cc:	89 e9                	mov    %ebp,%ecx
  1011ce:	29 d9                	sub    %ebx,%ecx
  1011d0:	d3 ef                	shr    %cl,%edi
  1011d2:	80 7c 24 08 00       	cmpb   $0x0,0x8(%esp)
  1011d7:	0f 85 87 00 00 00    	jne    101264 <gfx_activate+0x4e4>
  1011dd:	84 d2                	test   %dl,%dl
  1011df:	0f 85 c8 00 00 00    	jne    1012ad <gfx_activate+0x52d>
  1011e5:	31 d2                	xor    %edx,%edx
  1011e7:	0f b6 0d 07 c0 10 00 	movzbl 0x10c007,%ecx
  1011ee:	d3 e7                	shl    %cl,%edi
  1011f0:	09 fa                	or     %edi,%edx
  1011f2:	80 3c 24 00          	cmpb   $0x0,(%esp)
  1011f6:	0f 84 76 ff ff ff    	je     101172 <gfx_activate+0x3f2>
  1011fc:	e9 66 ff ff ff       	jmp    101167 <gfx_activate+0x3e7>
  101201:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  101208:	89 e9                	mov    %ebp,%ecx
  10120a:	29 d9                	sub    %ebx,%ecx
  10120c:	d3 ef                	shr    %cl,%edi
  10120e:	80 7c 24 08 00       	cmpb   $0x0,0x8(%esp)
  101213:	0f 84 94 00 00 00    	je     1012ad <gfx_activate+0x52d>
  101219:	89 e9                	mov    %ebp,%ecx
  10121b:	2a 0c 24             	sub    (%esp),%cl
  10121e:	89 f2                	mov    %esi,%edx
  101220:	d3 e8                	shr    %cl,%eax
  101222:	0f b6 0d 08 c0 10 00 	movzbl 0x10c008,%ecx
  101229:	d3 e2                	shl    %cl,%edx
  10122b:	0f b6 0d 07 c0 10 00 	movzbl 0x10c007,%ecx
  101232:	d3 e7                	shl    %cl,%edi
  101234:	09 fa                	or     %edi,%edx
  101236:	e9 2c ff ff ff       	jmp    101167 <gfx_activate+0x3e7>
  10123b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  101240:	80 7c 24 08 00       	cmpb   $0x0,0x8(%esp)
  101245:	74 3c                	je     101283 <gfx_activate+0x503>
  101247:	b9 08 00 00 00       	mov    $0x8,%ecx
  10124c:	2a 0c 24             	sub    (%esp),%cl
  10124f:	d3 e8                	shr    %cl,%eax
  101251:	84 d2                	test   %dl,%dl
  101253:	0f 85 fb fe ff ff    	jne    101154 <gfx_activate+0x3d4>
  101259:	84 db                	test   %bl,%bl
  10125b:	75 16                	jne    101273 <gfx_activate+0x4f3>
  10125d:	31 d2                	xor    %edx,%edx
  10125f:	e9 03 ff ff ff       	jmp    101167 <gfx_activate+0x3e7>
  101264:	89 e9                	mov    %ebp,%ecx
  101266:	2a 0c 24             	sub    (%esp),%cl
  101269:	d3 e8                	shr    %cl,%eax
  10126b:	84 d2                	test   %dl,%dl
  10126d:	0f 85 a7 00 00 00    	jne    10131a <gfx_activate+0x59a>
  101273:	0f b6 0d 07 c0 10 00 	movzbl 0x10c007,%ecx
  10127a:	d3 e7                	shl    %cl,%edi
  10127c:	89 fa                	mov    %edi,%edx
  10127e:	e9 e4 fe ff ff       	jmp    101167 <gfx_activate+0x3e7>
  101283:	84 d2                	test   %dl,%dl
  101285:	75 19                	jne    1012a0 <gfx_activate+0x520>
  101287:	31 d2                	xor    %edx,%edx
  101289:	84 db                	test   %bl,%bl
  10128b:	0f 84 61 ff ff ff    	je     1011f2 <gfx_activate+0x472>
  101291:	e9 51 ff ff ff       	jmp    1011e7 <gfx_activate+0x467>
  101296:	66 90                	xchg   %ax,%ax
  101298:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10129f:	00 
  1012a0:	0f b6 0d 08 c0 10 00 	movzbl 0x10c008,%ecx
  1012a7:	89 f2                	mov    %esi,%edx
  1012a9:	d3 e2                	shl    %cl,%edx
  1012ab:	eb dc                	jmp    101289 <gfx_activate+0x509>
  1012ad:	0f b6 0d 08 c0 10 00 	movzbl 0x10c008,%ecx
  1012b4:	89 f2                	mov    %esi,%edx
  1012b6:	d3 e2                	shl    %cl,%edx
  1012b8:	e9 2a ff ff ff       	jmp    1011e7 <gfx_activate+0x467>
  1012bd:	83 ec 0c             	sub    $0xc,%esp
  1012c0:	68 b0 6a 10 00       	push   $0x106ab0
  1012c5:	e8 56 f6 ff ff       	call   100920 <console_puts>
  1012ca:	83 c4 10             	add    $0x10,%esp
  1012cd:	e9 74 fc ff ff       	jmp    100f46 <gfx_activate+0x1c6>
  1012d2:	83 ec 0c             	sub    $0xc,%esp
  1012d5:	68 c4 69 10 00       	push   $0x1069c4
  1012da:	e8 41 f6 ff ff       	call   100920 <console_puts>
  1012df:	83 c4 10             	add    $0x10,%esp
  1012e2:	e9 5f fc ff ff       	jmp    100f46 <gfx_activate+0x1c6>
  1012e7:	c6 04 24 08          	movb   $0x8,(%esp)
  1012eb:	e9 95 fd ff ff       	jmp    101085 <gfx_activate+0x305>
  1012f0:	83 ec 0c             	sub    $0xc,%esp
  1012f3:	68 40 6a 10 00       	push   $0x106a40
  1012f8:	e8 23 f6 ff ff       	call   100920 <console_puts>
  1012fd:	83 c4 10             	add    $0x10,%esp
  101300:	e9 41 fc ff ff       	jmp    100f46 <gfx_activate+0x1c6>
  101305:	83 ec 0c             	sub    $0xc,%esp
  101308:	68 0c 6a 10 00       	push   $0x106a0c
  10130d:	e8 0e f6 ff ff       	call   100920 <console_puts>
  101312:	83 c4 10             	add    $0x10,%esp
  101315:	e9 2c fc ff ff       	jmp    100f46 <gfx_activate+0x1c6>
  10131a:	0f b6 0d 07 c0 10 00 	movzbl 0x10c007,%ecx
  101321:	d3 e7                	shl    %cl,%edi
  101323:	0f b6 0d 08 c0 10 00 	movzbl 0x10c008,%ecx
  10132a:	89 fa                	mov    %edi,%edx
  10132c:	d3 e6                	shl    %cl,%esi
  10132e:	09 f2                	or     %esi,%edx
  101330:	e9 32 fe ff ff       	jmp    101167 <gfx_activate+0x3e7>
  101335:	8d 76 00             	lea    0x0(%esi),%esi
  101338:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10133f:	00 

00101340 <gfx_putc>:
  101340:	55                   	push   %ebp
  101341:	57                   	push   %edi
  101342:	56                   	push   %esi
  101343:	53                   	push   %ebx
  101344:	83 ec 08             	sub    $0x8,%esp
  101347:	8b 15 70 d0 10 00    	mov    0x10d070,%edx
  10134d:	8b 44 24 1c          	mov    0x1c(%esp),%eax
  101351:	85 d2                	test   %edx,%edx
  101353:	0f 84 11 01 00 00    	je     10146a <gfx_putc+0x12a>
  101359:	8b 1d 80 d0 10 00    	mov    0x10d080,%ebx
  10135f:	3c 0d                	cmp    $0xd,%al
  101361:	7f 15                	jg     101378 <gfx_putc+0x38>
  101363:	3c 06                	cmp    $0x6,%al
  101365:	7e 22                	jle    101389 <gfx_putc+0x49>
  101367:	83 e8 07             	sub    $0x7,%eax
  10136a:	3c 06                	cmp    $0x6,%al
  10136c:	77 1b                	ja     101389 <gfx_putc+0x49>
  10136e:	0f b6 c0             	movzbl %al,%eax
  101371:	ff 24 85 e0 75 10 00 	jmp    *0x1075e0(,%eax,4)
  101378:	8d 50 e0             	lea    -0x20(%eax),%edx
  10137b:	8b 35 84 d0 10 00    	mov    0x10d084,%esi
  101381:	0f be c8             	movsbl %al,%ecx
  101384:	80 fa 5e             	cmp    $0x5e,%dl
  101387:	76 0b                	jbe    101394 <gfx_putc+0x54>
  101389:	8b 35 84 d0 10 00    	mov    0x10d084,%esi
  10138f:	b9 2e 00 00 00       	mov    $0x2e,%ecx
  101394:	89 f0                	mov    %esi,%eax
  101396:	89 da                	mov    %ebx,%edx
  101398:	83 c6 01             	add    $0x1,%esi
  10139b:	e8 80 f8 ff ff       	call   100c20 <draw_char>
  1013a0:	89 35 84 d0 10 00    	mov    %esi,0x10d084
  1013a6:	3b 35 90 d0 10 00    	cmp    0x10d090,%esi
  1013ac:	72 13                	jb     1013c1 <gfx_putc+0x81>
  1013ae:	c7 05 84 d0 10 00 00 	movl   $0x0,0x10d084
  1013b5:	00 00 00 
  1013b8:	83 c3 01             	add    $0x1,%ebx
  1013bb:	89 1d 80 d0 10 00    	mov    %ebx,0x10d080
  1013c1:	8b 0d 8c d0 10 00    	mov    0x10d08c,%ecx
  1013c7:	39 cb                	cmp    %ecx,%ebx
  1013c9:	0f 82 9b 00 00 00    	jb     10146a <gfx_putc+0x12a>
  1013cf:	8b 35 9c d0 10 00    	mov    0x10d09c,%esi
  1013d5:	8d 41 ff             	lea    -0x1(%ecx),%eax
  1013d8:	8b 1d a0 d0 10 00    	mov    0x10d0a0,%ebx
  1013de:	89 c5                	mov    %eax,%ebp
  1013e0:	89 04 24             	mov    %eax,(%esp)
  1013e3:	89 f2                	mov    %esi,%edx
  1013e5:	89 d8                	mov    %ebx,%eax
  1013e7:	c1 e2 04             	shl    $0x4,%edx
  1013ea:	0f af ea             	imul   %edx,%ebp
  1013ed:	8d 3c 2b             	lea    (%ebx,%ebp,1),%edi
  1013f0:	85 ed                	test   %ebp,%ebp
  1013f2:	74 1d                	je     101411 <gfx_putc+0xd1>
  1013f4:	89 4c 24 04          	mov    %ecx,0x4(%esp)
  1013f8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1013ff:	00 
  101400:	8b 0c 10             	mov    (%eax,%edx,1),%ecx
  101403:	83 c0 04             	add    $0x4,%eax
  101406:	89 48 fc             	mov    %ecx,-0x4(%eax)
  101409:	39 f8                	cmp    %edi,%eax
  10140b:	75 f3                	jne    101400 <gfx_putc+0xc0>
  10140d:	8b 4c 24 04          	mov    0x4(%esp),%ecx
  101411:	8b 04 24             	mov    (%esp),%eax
  101414:	c1 e1 04             	shl    $0x4,%ecx
  101417:	c1 e0 04             	shl    $0x4,%eax
  10141a:	39 c8                	cmp    %ecx,%eax
  10141c:	73 44                	jae    101462 <gfx_putc+0x122>
  10141e:	8b 3d 98 d0 10 00    	mov    0x10d098,%edi
  101424:	85 ff                	test   %edi,%edi
  101426:	74 3a                	je     101462 <gfx_putc+0x122>
  101428:	8b 0d 74 d0 10 00    	mov    0x10d074,%ecx
  10142e:	01 eb                	add    %ebp,%ebx
  101430:	bd 10 00 00 00       	mov    $0x10,%ebp
  101435:	8d 76 00             	lea    0x0(%esi),%esi
  101438:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10143f:	00 
  101440:	89 da                	mov    %ebx,%edx
  101442:	8d 47 ff             	lea    -0x1(%edi),%eax
  101445:	8d 76 00             	lea    0x0(%esi),%esi
  101448:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10144f:	00 
  101450:	83 c2 04             	add    $0x4,%edx
  101453:	89 4a fc             	mov    %ecx,-0x4(%edx)
  101456:	83 e8 01             	sub    $0x1,%eax
  101459:	73 f5                	jae    101450 <gfx_putc+0x110>
  10145b:	01 f3                	add    %esi,%ebx
  10145d:	83 ed 01             	sub    $0x1,%ebp
  101460:	75 de                	jne    101440 <gfx_putc+0x100>
  101462:	8b 04 24             	mov    (%esp),%eax
  101465:	a3 80 d0 10 00       	mov    %eax,0x10d080
  10146a:	83 c4 08             	add    $0x8,%esp
  10146d:	5b                   	pop    %ebx
  10146e:	5e                   	pop    %esi
  10146f:	5f                   	pop    %edi
  101470:	5d                   	pop    %ebp
  101471:	c3                   	ret
  101472:	c7 05 84 d0 10 00 00 	movl   $0x0,0x10d084
  101479:	00 00 00 
  10147c:	e9 40 ff ff ff       	jmp    1013c1 <gfx_putc+0x81>
  101481:	a1 84 d0 10 00       	mov    0x10d084,%eax
  101486:	83 c0 08             	add    $0x8,%eax
  101489:	83 e0 f8             	and    $0xfffffff8,%eax
  10148c:	a3 84 d0 10 00       	mov    %eax,0x10d084
  101491:	3b 05 90 d0 10 00    	cmp    0x10d090,%eax
  101497:	0f 82 24 ff ff ff    	jb     1013c1 <gfx_putc+0x81>
  10149d:	e9 0c ff ff ff       	jmp    1013ae <gfx_putc+0x6e>
  1014a2:	a1 84 d0 10 00       	mov    0x10d084,%eax
  1014a7:	85 c0                	test   %eax,%eax
  1014a9:	0f 84 12 ff ff ff    	je     1013c1 <gfx_putc+0x81>
  1014af:	83 e8 01             	sub    $0x1,%eax
  1014b2:	b9 20 00 00 00       	mov    $0x20,%ecx
  1014b7:	89 da                	mov    %ebx,%edx
  1014b9:	a3 84 d0 10 00       	mov    %eax,0x10d084
  1014be:	e8 5d f7 ff ff       	call   100c20 <draw_char>
  1014c3:	e9 f9 fe ff ff       	jmp    1013c1 <gfx_putc+0x81>
  1014c8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1014cf:	00 

001014d0 <gfx_clear>:
  1014d0:	a1 70 d0 10 00       	mov    0x10d070,%eax
  1014d5:	85 c0                	test   %eax,%eax
  1014d7:	74 07                	je     1014e0 <gfx_clear+0x10>
  1014d9:	e9 12 f8 ff ff       	jmp    100cf0 <gfx_clear.part.0>
  1014de:	66 90                	xchg   %ax,%ax
  1014e0:	c3                   	ret
  1014e1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  1014e8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1014ef:	00 

001014f0 <gfx_set_color>:
  1014f0:	55                   	push   %ebp
  1014f1:	57                   	push   %edi
  1014f2:	56                   	push   %esi
  1014f3:	53                   	push   %ebx
  1014f4:	83 ec 0c             	sub    $0xc,%esp
  1014f7:	8b 54 24 20          	mov    0x20(%esp),%edx
  1014fb:	8b 44 24 24          	mov    0x24(%esp),%eax
  1014ff:	83 fa ff             	cmp    $0xffffffff,%edx
  101502:	0f 84 30 02 00 00    	je     101738 <gfx_set_color+0x248>
  101508:	81 e2 ff ff ff 00    	and    $0xffffff,%edx
  10150e:	89 15 10 c0 10 00    	mov    %edx,0x10c010
  101514:	83 f8 ff             	cmp    $0xffffffff,%eax
  101517:	0f 84 0b 02 00 00    	je     101728 <gfx_set_color+0x238>
  10151d:	25 ff ff ff 00       	and    $0xffffff,%eax
  101522:	a3 0c c0 10 00       	mov    %eax,0x10c00c
  101527:	89 d1                	mov    %edx,%ecx
  101529:	0f b6 ee             	movzbl %dh,%ebp
  10152c:	0f b6 fa             	movzbl %dl,%edi
  10152f:	0f b6 15 06 c0 10 00 	movzbl 0x10c006,%edx
  101536:	c1 e9 10             	shr    $0x10,%ecx
  101539:	89 2c 24             	mov    %ebp,(%esp)
  10153c:	0f b6 f1             	movzbl %cl,%esi
  10153f:	b9 08 00 00 00       	mov    $0x8,%ecx
  101544:	89 7c 24 04          	mov    %edi,0x4(%esp)
  101548:	29 d1                	sub    %edx,%ecx
  10154a:	89 f3                	mov    %esi,%ebx
  10154c:	d3 eb                	shr    %cl,%ebx
  10154e:	89 d9                	mov    %ebx,%ecx
  101550:	89 d3                	mov    %edx,%ebx
  101552:	81 e3 f7 00 00 00    	and    $0xf7,%ebx
  101558:	88 5c 24 0a          	mov    %bl,0xa(%esp)
  10155c:	0f b6 1d 05 c0 10 00 	movzbl 0x10c005,%ebx
  101563:	0f 45 f1             	cmovne %ecx,%esi
  101566:	89 d9                	mov    %ebx,%ecx
  101568:	88 5c 24 08          	mov    %bl,0x8(%esp)
  10156c:	81 e1 f7 00 00 00    	and    $0xf7,%ecx
  101572:	88 4c 24 0b          	mov    %cl,0xb(%esp)
  101576:	0f 84 d4 00 00 00    	je     101650 <gfx_set_color+0x160>
  10157c:	b9 08 00 00 00       	mov    $0x8,%ecx
  101581:	29 d9                	sub    %ebx,%ecx
  101583:	d3 ed                	shr    %cl,%ebp
  101585:	89 2c 24             	mov    %ebp,(%esp)
  101588:	0f b6 2d 04 c0 10 00 	movzbl 0x10c004,%ebp
  10158f:	89 e9                	mov    %ebp,%ecx
  101591:	81 e1 f7 00 00 00    	and    $0xf7,%ecx
  101597:	88 4c 24 09          	mov    %cl,0x9(%esp)
  10159b:	0f 84 0f 01 00 00    	je     1016b0 <gfx_set_color+0x1c0>
  1015a1:	b9 08 00 00 00       	mov    $0x8,%ecx
  1015a6:	89 eb                	mov    %ebp,%ebx
  1015a8:	29 d9                	sub    %ebx,%ecx
  1015aa:	d3 6c 24 04          	shrl   %cl,0x4(%esp)
  1015ae:	84 d2                	test   %dl,%dl
  1015b0:	0f 84 da 00 00 00    	je     101690 <gfx_set_color+0x1a0>
  1015b6:	0f b6 0d 08 c0 10 00 	movzbl 0x10c008,%ecx
  1015bd:	d3 e6                	shl    %cl,%esi
  1015bf:	89 f7                	mov    %esi,%edi
  1015c1:	80 7c 24 08 00       	cmpb   $0x0,0x8(%esp)
  1015c6:	0f 85 64 02 00 00    	jne    101830 <gfx_set_color+0x340>
  1015cc:	0f b6 0d 7c d0 10 00 	movzbl 0x10d07c,%ecx
  1015d3:	8b 74 24 04          	mov    0x4(%esp),%esi
  1015d7:	d3 e6                	shl    %cl,%esi
  1015d9:	09 f7                	or     %esi,%edi
  1015db:	89 c1                	mov    %eax,%ecx
  1015dd:	89 3d 78 d0 10 00    	mov    %edi,0x10d078
  1015e3:	0f b6 fc             	movzbl %ah,%edi
  1015e6:	0f b6 c0             	movzbl %al,%eax
  1015e9:	c1 e9 10             	shr    $0x10,%ecx
  1015ec:	0f b6 f1             	movzbl %cl,%esi
  1015ef:	80 7c 24 0a 00       	cmpb   $0x0,0xa(%esp)
  1015f4:	0f 84 e6 00 00 00    	je     1016e0 <gfx_set_color+0x1f0>
  1015fa:	b9 08 00 00 00       	mov    $0x8,%ecx
  1015ff:	29 d1                	sub    %edx,%ecx
  101601:	d3 ee                	shr    %cl,%esi
  101603:	80 7c 24 0b 00       	cmpb   $0x0,0xb(%esp)
  101608:	0f 85 3a 01 00 00    	jne    101748 <gfx_set_color+0x258>
  10160e:	80 7c 24 09 00       	cmpb   $0x0,0x9(%esp)
  101613:	0f 84 07 02 00 00    	je     101820 <gfx_set_color+0x330>
  101619:	b9 08 00 00 00       	mov    $0x8,%ecx
  10161e:	89 eb                	mov    %ebp,%ebx
  101620:	29 d9                	sub    %ebx,%ecx
  101622:	d3 e8                	shr    %cl,%eax
  101624:	0f b6 0d 08 c0 10 00 	movzbl 0x10c008,%ecx
  10162b:	d3 e6                	shl    %cl,%esi
  10162d:	80 7c 24 08 00       	cmpb   $0x0,0x8(%esp)
  101632:	0f 84 90 01 00 00    	je     1017c8 <gfx_set_color+0x2d8>
  101638:	0f b6 0d 07 c0 10 00 	movzbl 0x10c007,%ecx
  10163f:	d3 e7                	shl    %cl,%edi
  101641:	09 fe                	or     %edi,%esi
  101643:	e9 80 01 00 00       	jmp    1017c8 <gfx_set_color+0x2d8>
  101648:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10164f:	00 
  101650:	0f b6 2d 04 c0 10 00 	movzbl 0x10c004,%ebp
  101657:	89 e9                	mov    %ebp,%ecx
  101659:	81 e1 f7 00 00 00    	and    $0xf7,%ecx
  10165f:	88 4c 24 09          	mov    %cl,0x9(%esp)
  101663:	0f 85 38 ff ff ff    	jne    1015a1 <gfx_set_color+0xb1>
  101669:	31 ff                	xor    %edi,%edi
  10166b:	84 d2                	test   %dl,%dl
  10166d:	75 61                	jne    1016d0 <gfx_set_color+0x1e0>
  10166f:	80 7c 24 08 00       	cmpb   $0x0,0x8(%esp)
  101674:	75 40                	jne    1016b6 <gfx_set_color+0x1c6>
  101676:	89 eb                	mov    %ebp,%ebx
  101678:	c6 44 24 09 00       	movb   $0x0,0x9(%esp)
  10167d:	84 db                	test   %bl,%bl
  10167f:	0f 84 56 ff ff ff    	je     1015db <gfx_set_color+0xeb>
  101685:	bd 08 00 00 00       	mov    $0x8,%ebp
  10168a:	e9 3d ff ff ff       	jmp    1015cc <gfx_set_color+0xdc>
  10168f:	90                   	nop
  101690:	31 ff                	xor    %edi,%edi
  101692:	80 7c 24 08 00       	cmpb   $0x0,0x8(%esp)
  101697:	0f 84 2f ff ff ff    	je     1015cc <gfx_set_color+0xdc>
  10169d:	0f b6 0d 07 c0 10 00 	movzbl 0x10c007,%ecx
  1016a4:	8b 3c 24             	mov    (%esp),%edi
  1016a7:	d3 e7                	shl    %cl,%edi
  1016a9:	e9 1e ff ff ff       	jmp    1015cc <gfx_set_color+0xdc>
  1016ae:	66 90                	xchg   %ax,%ax
  1016b0:	31 ff                	xor    %edi,%edi
  1016b2:	84 d2                	test   %dl,%dl
  1016b4:	75 1a                	jne    1016d0 <gfx_set_color+0x1e0>
  1016b6:	0f b6 0d 07 c0 10 00 	movzbl 0x10c007,%ecx
  1016bd:	8b 34 24             	mov    (%esp),%esi
  1016c0:	d3 e6                	shl    %cl,%esi
  1016c2:	09 f7                	or     %esi,%edi
  1016c4:	eb b0                	jmp    101676 <gfx_set_color+0x186>
  1016c6:	66 90                	xchg   %ax,%ax
  1016c8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1016cf:	00 
  1016d0:	0f b6 0d 08 c0 10 00 	movzbl 0x10c008,%ecx
  1016d7:	d3 e6                	shl    %cl,%esi
  1016d9:	89 f7                	mov    %esi,%edi
  1016db:	eb 92                	jmp    10166f <gfx_set_color+0x17f>
  1016dd:	8d 76 00             	lea    0x0(%esi),%esi
  1016e0:	80 7c 24 0b 00       	cmpb   $0x0,0xb(%esp)
  1016e5:	0f 84 8d 00 00 00    	je     101778 <gfx_set_color+0x288>
  1016eb:	b9 08 00 00 00       	mov    $0x8,%ecx
  1016f0:	2a 4c 24 08          	sub    0x8(%esp),%cl
  1016f4:	d3 ef                	shr    %cl,%edi
  1016f6:	80 7c 24 09 00       	cmpb   $0x0,0x9(%esp)
  1016fb:	0f 84 0f 01 00 00    	je     101810 <gfx_set_color+0x320>
  101701:	b9 08 00 00 00       	mov    $0x8,%ecx
  101706:	89 eb                	mov    %ebp,%ebx
  101708:	29 d9                	sub    %ebx,%ecx
  10170a:	d3 e8                	shr    %cl,%eax
  10170c:	84 d2                	test   %dl,%dl
  10170e:	0f 85 2f 01 00 00    	jne    101843 <gfx_set_color+0x353>
  101714:	0f b6 0d 07 c0 10 00 	movzbl 0x10c007,%ecx
  10171b:	d3 e7                	shl    %cl,%edi
  10171d:	89 fe                	mov    %edi,%esi
  10171f:	e9 a4 00 00 00       	jmp    1017c8 <gfx_set_color+0x2d8>
  101724:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  101728:	a1 0c c0 10 00       	mov    0x10c00c,%eax
  10172d:	e9 f5 fd ff ff       	jmp    101527 <gfx_set_color+0x37>
  101732:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  101738:	8b 15 10 c0 10 00    	mov    0x10c010,%edx
  10173e:	e9 d1 fd ff ff       	jmp    101514 <gfx_set_color+0x24>
  101743:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  101748:	b9 08 00 00 00       	mov    $0x8,%ecx
  10174d:	2a 4c 24 08          	sub    0x8(%esp),%cl
  101751:	d3 ef                	shr    %cl,%edi
  101753:	80 7c 24 09 00       	cmpb   $0x0,0x9(%esp)
  101758:	0f 85 8a 00 00 00    	jne    1017e8 <gfx_set_color+0x2f8>
  10175e:	0f b6 0d 08 c0 10 00 	movzbl 0x10c008,%ecx
  101765:	d3 e6                	shl    %cl,%esi
  101767:	0f b6 0d 07 c0 10 00 	movzbl 0x10c007,%ecx
  10176e:	d3 e7                	shl    %cl,%edi
  101770:	09 fe                	or     %edi,%esi
  101772:	eb 1c                	jmp    101790 <gfx_set_color+0x2a0>
  101774:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  101778:	80 7c 24 09 00       	cmpb   $0x0,0x9(%esp)
  10177d:	75 29                	jne    1017a8 <gfx_set_color+0x2b8>
  10177f:	84 d2                	test   %dl,%dl
  101781:	0f 85 99 00 00 00    	jne    101820 <gfx_set_color+0x330>
  101787:	31 f6                	xor    %esi,%esi
  101789:	80 7c 24 08 00       	cmpb   $0x0,0x8(%esp)
  10178e:	75 d7                	jne    101767 <gfx_set_color+0x277>
  101790:	89 eb                	mov    %ebp,%ebx
  101792:	84 db                	test   %bl,%bl
  101794:	75 32                	jne    1017c8 <gfx_set_color+0x2d8>
  101796:	89 35 74 d0 10 00    	mov    %esi,0x10d074
  10179c:	83 c4 0c             	add    $0xc,%esp
  10179f:	5b                   	pop    %ebx
  1017a0:	5e                   	pop    %esi
  1017a1:	5f                   	pop    %edi
  1017a2:	5d                   	pop    %ebp
  1017a3:	c3                   	ret
  1017a4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  1017a8:	b9 08 00 00 00       	mov    $0x8,%ecx
  1017ad:	89 eb                	mov    %ebp,%ebx
  1017af:	29 d9                	sub    %ebx,%ecx
  1017b1:	d3 e8                	shr    %cl,%eax
  1017b3:	84 d2                	test   %dl,%dl
  1017b5:	0f 85 69 fe ff ff    	jne    101624 <gfx_set_color+0x134>
  1017bb:	80 7c 24 08 00       	cmpb   $0x0,0x8(%esp)
  1017c0:	0f 85 4e ff ff ff    	jne    101714 <gfx_set_color+0x224>
  1017c6:	31 f6                	xor    %esi,%esi
  1017c8:	0f b6 0d 7c d0 10 00 	movzbl 0x10d07c,%ecx
  1017cf:	d3 e0                	shl    %cl,%eax
  1017d1:	09 c6                	or     %eax,%esi
  1017d3:	89 35 74 d0 10 00    	mov    %esi,0x10d074
  1017d9:	83 c4 0c             	add    $0xc,%esp
  1017dc:	5b                   	pop    %ebx
  1017dd:	5e                   	pop    %esi
  1017de:	5f                   	pop    %edi
  1017df:	5d                   	pop    %ebp
  1017e0:	c3                   	ret
  1017e1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  1017e8:	b9 08 00 00 00       	mov    $0x8,%ecx
  1017ed:	89 eb                	mov    %ebp,%ebx
  1017ef:	29 d9                	sub    %ebx,%ecx
  1017f1:	d3 e8                	shr    %cl,%eax
  1017f3:	0f b6 0d 07 c0 10 00 	movzbl 0x10c007,%ecx
  1017fa:	d3 e7                	shl    %cl,%edi
  1017fc:	0f b6 0d 08 c0 10 00 	movzbl 0x10c008,%ecx
  101803:	d3 e6                	shl    %cl,%esi
  101805:	89 f2                	mov    %esi,%edx
  101807:	89 fe                	mov    %edi,%esi
  101809:	09 d6                	or     %edx,%esi
  10180b:	eb bb                	jmp    1017c8 <gfx_set_color+0x2d8>
  10180d:	8d 76 00             	lea    0x0(%esi),%esi
  101810:	84 d2                	test   %dl,%dl
  101812:	0f 85 46 ff ff ff    	jne    10175e <gfx_set_color+0x26e>
  101818:	31 f6                	xor    %esi,%esi
  10181a:	e9 48 ff ff ff       	jmp    101767 <gfx_set_color+0x277>
  10181f:	90                   	nop
  101820:	0f b6 0d 08 c0 10 00 	movzbl 0x10c008,%ecx
  101827:	d3 e6                	shl    %cl,%esi
  101829:	e9 5b ff ff ff       	jmp    101789 <gfx_set_color+0x299>
  10182e:	66 90                	xchg   %ax,%ax
  101830:	0f b6 0d 07 c0 10 00 	movzbl 0x10c007,%ecx
  101837:	8b 34 24             	mov    (%esp),%esi
  10183a:	d3 e6                	shl    %cl,%esi
  10183c:	09 f7                	or     %esi,%edi
  10183e:	e9 89 fd ff ff       	jmp    1015cc <gfx_set_color+0xdc>
  101843:	0f b6 0d 07 c0 10 00 	movzbl 0x10c007,%ecx
  10184a:	89 f2                	mov    %esi,%edx
  10184c:	d3 e7                	shl    %cl,%edi
  10184e:	0f b6 0d 08 c0 10 00 	movzbl 0x10c008,%ecx
  101855:	89 fe                	mov    %edi,%esi
  101857:	d3 e2                	shl    %cl,%edx
  101859:	09 d6                	or     %edx,%esi
  10185b:	e9 68 ff ff ff       	jmp    1017c8 <gfx_set_color+0x2d8>

00101860 <gfx_ready>:
  101860:	a1 70 d0 10 00       	mov    0x10d070,%eax
  101865:	c3                   	ret
  101866:	66 90                	xchg   %ax,%ax
  101868:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10186f:	00 

00101870 <gfx_width>:
  101870:	a1 98 d0 10 00       	mov    0x10d098,%eax
  101875:	c3                   	ret
  101876:	66 90                	xchg   %ax,%ax
  101878:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10187f:	00 

00101880 <gfx_height>:
  101880:	a1 94 d0 10 00       	mov    0x10d094,%eax
  101885:	c3                   	ret
  101886:	66 90                	xchg   %ax,%ax
  101888:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10188f:	00 

00101890 <gfx_init>:
  101890:	55                   	push   %ebp
  101891:	57                   	push   %edi
  101892:	56                   	push   %esi
  101893:	53                   	push   %ebx
  101894:	83 ec 1c             	sub    $0x1c,%esp
  101897:	c7 05 70 d0 10 00 00 	movl   $0x0,0x10d070
  10189e:	00 00 00 
  1018a1:	8b 5c 24 30          	mov    0x30(%esp),%ebx
  1018a5:	8b 43 08             	mov    0x8(%ebx),%eax
  1018a8:	85 c0                	test   %eax,%eax
  1018aa:	74 36                	je     1018e2 <gfx_init+0x52>
  1018ac:	83 c3 08             	add    $0x8,%ebx
  1018af:	eb 20                	jmp    1018d1 <gfx_init+0x41>
  1018b1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  1018b8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1018bf:	00 
  1018c0:	8b 43 04             	mov    0x4(%ebx),%eax
  1018c3:	83 c0 07             	add    $0x7,%eax
  1018c6:	83 e0 f8             	and    $0xfffffff8,%eax
  1018c9:	01 c3                	add    %eax,%ebx
  1018cb:	8b 03                	mov    (%ebx),%eax
  1018cd:	85 c0                	test   %eax,%eax
  1018cf:	74 11                	je     1018e2 <gfx_init+0x52>
  1018d1:	83 f8 08             	cmp    $0x8,%eax
  1018d4:	75 ea                	jne    1018c0 <gfx_init+0x30>
  1018d6:	8b 43 08             	mov    0x8(%ebx),%eax
  1018d9:	0b 43 0c             	or     0xc(%ebx),%eax
  1018dc:	0f 85 fd 01 00 00    	jne    101adf <gfx_init+0x24f>
  1018e2:	83 ec 0c             	sub    $0xc,%esp
  1018e5:	68 c0 6b 10 00       	push   $0x106bc0
  1018ea:	e8 31 f0 ff ff       	call   100920 <console_puts>
  1018ef:	83 c4 10             	add    $0x10,%esp
  1018f2:	83 ec 0c             	sub    $0xc,%esp
  1018f5:	68 f4 6b 10 00       	push   $0x106bf4
  1018fa:	e8 21 f0 ff ff       	call   100920 <console_puts>
  1018ff:	31 c0                	xor    %eax,%eax
  101901:	ba ce 01 00 00       	mov    $0x1ce,%edx
  101906:	66 ef                	out    %ax,(%dx)
  101908:	ba cf 01 00 00       	mov    $0x1cf,%edx
  10190d:	66 ed                	in     (%dx),%ax
  10190f:	31 f6                	xor    %esi,%esi
  101911:	83 c4 10             	add    $0x10,%esp
  101914:	66 3d c5 b0          	cmp    $0xb0c5,%ax
  101918:	0f 85 6e 02 00 00    	jne    101b8c <gfx_init+0x2fc>
  10191e:	66 90                	xchg   %ax,%ax
  101920:	31 ff                	xor    %edi,%edi
  101922:	89 f5                	mov    %esi,%ebp
  101924:	31 db                	xor    %ebx,%ebx
  101926:	09 fd                	or     %edi,%ebp
  101928:	89 d9                	mov    %ebx,%ecx
  10192a:	ba f8 0c 00 00       	mov    $0xcf8,%edx
  10192f:	c1 e1 08             	shl    $0x8,%ecx
  101932:	09 e9                	or     %ebp,%ecx
  101934:	89 c8                	mov    %ecx,%eax
  101936:	0d 00 00 00 80       	or     $0x80000000,%eax
  10193b:	ef                   	out    %eax,(%dx)
  10193c:	ba fc 0c 00 00       	mov    $0xcfc,%edx
  101941:	ed                   	in     (%dx),%eax
  101942:	0f b7 d0             	movzwl %ax,%edx
  101945:	81 fa ff ff 00 00    	cmp    $0xffff,%edx
  10194b:	74 43                	je     101990 <gfx_init+0x100>
  10194d:	3d 34 12 11 11       	cmp    $0x11111234,%eax
  101952:	74 4c                	je     1019a0 <gfx_init+0x110>
  101954:	83 c3 01             	add    $0x1,%ebx
  101957:	83 fb 08             	cmp    $0x8,%ebx
  10195a:	75 cc                	jne    101928 <gfx_init+0x98>
  10195c:	81 c7 00 08 00 00    	add    $0x800,%edi
  101962:	81 ff 00 00 01 00    	cmp    $0x10000,%edi
  101968:	75 b8                	jne    101922 <gfx_init+0x92>
  10196a:	81 c6 00 00 01 00    	add    $0x10000,%esi
  101970:	81 fe 00 00 00 01    	cmp    $0x1000000,%esi
  101976:	75 a8                	jne    101920 <gfx_init+0x90>
  101978:	bf 00 00 00 fd       	mov    $0xfd000000,%edi
  10197d:	31 ed                	xor    %ebp,%ebp
  10197f:	bb 00 00 00 fd       	mov    $0xfd000000,%ebx
  101984:	eb 38                	jmp    1019be <gfx_init+0x12e>
  101986:	66 90                	xchg   %ax,%ax
  101988:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10198f:	00 
  101990:	85 db                	test   %ebx,%ebx
  101992:	74 c8                	je     10195c <gfx_init+0xcc>
  101994:	eb be                	jmp    101954 <gfx_init+0xc4>
  101996:	66 90                	xchg   %ax,%ax
  101998:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10199f:	00 
  1019a0:	89 c8                	mov    %ecx,%eax
  1019a2:	ba f8 0c 00 00       	mov    $0xcf8,%edx
  1019a7:	0d 10 00 00 80       	or     $0x80000010,%eax
  1019ac:	ef                   	out    %eax,(%dx)
  1019ad:	ba fc 0c 00 00       	mov    $0xcfc,%edx
  1019b2:	ed                   	in     (%dx),%eax
  1019b3:	83 e0 f0             	and    $0xfffffff0,%eax
  1019b6:	89 c3                	mov    %eax,%ebx
  1019b8:	74 be                	je     101978 <gfx_init+0xe8>
  1019ba:	89 c7                	mov    %eax,%edi
  1019bc:	31 ed                	xor    %ebp,%ebp
  1019be:	b8 04 00 00 00       	mov    $0x4,%eax
  1019c3:	ba ce 01 00 00       	mov    $0x1ce,%edx
  1019c8:	66 ef                	out    %ax,(%dx)
  1019ca:	31 c0                	xor    %eax,%eax
  1019cc:	ba cf 01 00 00       	mov    $0x1cf,%edx
  1019d1:	66 ef                	out    %ax,(%dx)
  1019d3:	b8 01 00 00 00       	mov    $0x1,%eax
  1019d8:	ba ce 01 00 00       	mov    $0x1ce,%edx
  1019dd:	66 ef                	out    %ax,(%dx)
  1019df:	b8 00 04 00 00       	mov    $0x400,%eax
  1019e4:	ba cf 01 00 00       	mov    $0x1cf,%edx
  1019e9:	66 ef                	out    %ax,(%dx)
  1019eb:	b8 02 00 00 00       	mov    $0x2,%eax
  1019f0:	ba ce 01 00 00       	mov    $0x1ce,%edx
  1019f5:	66 ef                	out    %ax,(%dx)
  1019f7:	b8 00 03 00 00       	mov    $0x300,%eax
  1019fc:	ba cf 01 00 00       	mov    $0x1cf,%edx
  101a01:	66 ef                	out    %ax,(%dx)
  101a03:	b8 03 00 00 00       	mov    $0x3,%eax
  101a08:	ba ce 01 00 00       	mov    $0x1ce,%edx
  101a0d:	66 ef                	out    %ax,(%dx)
  101a0f:	b8 20 00 00 00       	mov    $0x20,%eax
  101a14:	ba cf 01 00 00       	mov    $0x1cf,%edx
  101a19:	66 ef                	out    %ax,(%dx)
  101a1b:	b8 07 00 00 00       	mov    $0x7,%eax
  101a20:	ba ce 01 00 00       	mov    $0x1ce,%edx
  101a25:	66 ef                	out    %ax,(%dx)
  101a27:	b8 00 04 00 00       	mov    $0x400,%eax
  101a2c:	ba cf 01 00 00       	mov    $0x1cf,%edx
  101a31:	66 ef                	out    %ax,(%dx)
  101a33:	b8 09 00 00 00       	mov    $0x9,%eax
  101a38:	ba ce 01 00 00       	mov    $0x1ce,%edx
  101a3d:	66 ef                	out    %ax,(%dx)
  101a3f:	31 c0                	xor    %eax,%eax
  101a41:	ba cf 01 00 00       	mov    $0x1cf,%edx
  101a46:	66 ef                	out    %ax,(%dx)
  101a48:	b8 0a 00 00 00       	mov    $0xa,%eax
  101a4d:	ba ce 01 00 00       	mov    $0x1ce,%edx
  101a52:	66 ef                	out    %ax,(%dx)
  101a54:	31 c0                	xor    %eax,%eax
  101a56:	ba cf 01 00 00       	mov    $0x1cf,%edx
  101a5b:	66 ef                	out    %ax,(%dx)
  101a5d:	b8 04 00 00 00       	mov    $0x4,%eax
  101a62:	ba ce 01 00 00       	mov    $0x1ce,%edx
  101a67:	66 ef                	out    %ax,(%dx)
  101a69:	b8 c1 00 00 00       	mov    $0xc1,%eax
  101a6e:	ba cf 01 00 00       	mov    $0x1cf,%edx
  101a73:	66 ef                	out    %ax,(%dx)
  101a75:	83 ec 0c             	sub    $0xc,%esp
  101a78:	68 b7 60 10 00       	push   $0x1060b7
  101a7d:	e8 9e ee ff ff       	call   100920 <console_puts>
  101a82:	89 1c 24             	mov    %ebx,(%esp)
  101a85:	e8 c6 ee ff ff       	call   100950 <console_puthex32>
  101a8a:	c7 04 24 4f 60 10 00 	movl   $0x10604f,(%esp)
  101a91:	e8 8a ee ff ff       	call   100920 <console_puts>
  101a96:	b8 00 08 00 00       	mov    $0x800,%eax
  101a9b:	b9 00 04 00 00       	mov    $0x400,%ecx
  101aa0:	c7 44 24 1a 10 08 08 	movl   $0x8080810,0x1a(%esp)
  101aa7:	08 
  101aa8:	66 89 44 24 1e       	mov    %ax,0x1e(%esp)
  101aad:	5a                   	pop    %edx
  101aae:	89 ea                	mov    %ebp,%edx
  101ab0:	8d 44 24 16          	lea    0x16(%esp),%eax
  101ab4:	50                   	push   %eax
  101ab5:	89 f8                	mov    %edi,%eax
  101ab7:	6a 01                	push   $0x1
  101ab9:	6a 20                	push   $0x20
  101abb:	68 00 10 00 00       	push   $0x1000
  101ac0:	68 00 03 00 00       	push   $0x300
  101ac5:	e8 b6 f2 ff ff       	call   100d80 <gfx_activate>
  101aca:	83 c4 20             	add    $0x20,%esp
  101acd:	85 c0                	test   %eax,%eax
  101acf:	0f 85 c7 00 00 00    	jne    101b9c <gfx_init+0x30c>
  101ad5:	31 c0                	xor    %eax,%eax
  101ad7:	83 c4 1c             	add    $0x1c,%esp
  101ada:	5b                   	pop    %ebx
  101adb:	5e                   	pop    %esi
  101adc:	5f                   	pop    %edi
  101add:	5d                   	pop    %ebp
  101ade:	c3                   	ret
  101adf:	83 ec 0c             	sub    $0xc,%esp
  101ae2:	68 9c 6b 10 00       	push   $0x106b9c
  101ae7:	e8 34 ee ff ff       	call   100920 <console_puts>
  101aec:	59                   	pop    %ecx
  101aed:	ff 73 08             	push   0x8(%ebx)
  101af0:	e8 5b ee ff ff       	call   100950 <console_puthex32>
  101af5:	c7 04 24 39 61 10 00 	movl   $0x106139,(%esp)
  101afc:	e8 1f ee ff ff       	call   100920 <console_puts>
  101b01:	5e                   	pop    %esi
  101b02:	ff 73 14             	push   0x14(%ebx)
  101b05:	8d 73 1e             	lea    0x1e(%ebx),%esi
  101b08:	e8 a3 ee ff ff       	call   1009b0 <console_put_dec>
  101b0d:	c7 04 24 cc 60 10 00 	movl   $0x1060cc,(%esp)
  101b14:	e8 07 ee ff ff       	call   100920 <console_puts>
  101b19:	5f                   	pop    %edi
  101b1a:	ff 73 18             	push   0x18(%ebx)
  101b1d:	e8 8e ee ff ff       	call   1009b0 <console_put_dec>
  101b22:	c7 04 24 cc 60 10 00 	movl   $0x1060cc,(%esp)
  101b29:	e8 f2 ed ff ff       	call   100920 <console_puts>
  101b2e:	0f b6 43 1c          	movzbl 0x1c(%ebx),%eax
  101b32:	89 04 24             	mov    %eax,(%esp)
  101b35:	e8 76 ee ff ff       	call   1009b0 <console_put_dec>
  101b3a:	c7 04 24 af 60 10 00 	movl   $0x1060af,(%esp)
  101b41:	e8 da ed ff ff       	call   100920 <console_puts>
  101b46:	5d                   	pop    %ebp
  101b47:	ff 73 10             	push   0x10(%ebx)
  101b4a:	e8 61 ee ff ff       	call   1009b0 <console_put_dec>
  101b4f:	c7 04 24 4f 60 10 00 	movl   $0x10604f,(%esp)
  101b56:	e8 c5 ed ff ff       	call   100920 <console_puts>
  101b5b:	8b 4b 14             	mov    0x14(%ebx),%ecx
  101b5e:	8b 43 08             	mov    0x8(%ebx),%eax
  101b61:	8b 53 0c             	mov    0xc(%ebx),%edx
  101b64:	89 34 24             	mov    %esi,(%esp)
  101b67:	0f b6 73 1d          	movzbl 0x1d(%ebx),%esi
  101b6b:	56                   	push   %esi
  101b6c:	0f b6 73 1c          	movzbl 0x1c(%ebx),%esi
  101b70:	56                   	push   %esi
  101b71:	ff 73 10             	push   0x10(%ebx)
  101b74:	ff 73 18             	push   0x18(%ebx)
  101b77:	e8 04 f2 ff ff       	call   100d80 <gfx_activate>
  101b7c:	83 c4 20             	add    $0x20,%esp
  101b7f:	85 c0                	test   %eax,%eax
  101b81:	0f 85 6b fd ff ff    	jne    1018f2 <gfx_init+0x62>
  101b87:	e9 49 ff ff ff       	jmp    101ad5 <gfx_init+0x245>
  101b8c:	83 ec 0c             	sub    $0xc,%esp
  101b8f:	68 20 6c 10 00       	push   $0x106c20
  101b94:	e8 87 ed ff ff       	call   100920 <console_puts>
  101b99:	83 c4 10             	add    $0x10,%esp
  101b9c:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  101ba1:	e9 31 ff ff ff       	jmp    101ad7 <gfx_init+0x247>
  101ba6:	66 90                	xchg   %ax,%ax
  101ba8:	66 90                	xchg   %ax,%ax
  101baa:	66 90                	xchg   %ax,%ax
  101bac:	66 90                	xchg   %ax,%ax
  101bae:	66 90                	xchg   %ax,%ax
  101bb0:	66 90                	xchg   %ax,%ax
  101bb2:	66 90                	xchg   %ax,%ax
  101bb4:	66 90                	xchg   %ax,%ax
  101bb6:	66 90                	xchg   %ax,%ax
  101bb8:	66 90                	xchg   %ax,%ax
  101bba:	66 90                	xchg   %ax,%ax
  101bbc:	66 90                	xchg   %ax,%ax
  101bbe:	66 90                	xchg   %ax,%ax

00101bc0 <heap_grow>:
  101bc0:	83 ec 1c             	sub    $0x1c,%esp
  101bc3:	e8 08 13 00 00       	call   102ed0 <pmm_alloc_page>
  101bc8:	85 c0                	test   %eax,%eax
  101bca:	74 6b                	je     101c37 <heap_grow+0x77>
  101bcc:	89 c2                	mov    %eax,%edx
  101bce:	3d ff ff ff 3f       	cmp    $0x3fffffff,%eax
  101bd3:	77 56                	ja     101c2b <heap_grow+0x6b>
  101bd5:	3d ff ff ff 07       	cmp    $0x7ffffff,%eax
  101bda:	77 34                	ja     101c10 <heap_grow+0x50>
  101bdc:	a1 a8 d0 10 00       	mov    0x10d0a8,%eax
  101be1:	c7 02 f4 0f 00 00    	movl   $0xff4,(%edx)
  101be7:	c7 42 04 01 00 00 00 	movl   $0x1,0x4(%edx)
  101bee:	c7 42 08 00 00 00 00 	movl   $0x0,0x8(%edx)
  101bf5:	85 c0                	test   %eax,%eax
  101bf7:	74 47                	je     101c40 <heap_grow+0x80>
  101bf9:	89 50 08             	mov    %edx,0x8(%eax)
  101bfc:	83 05 a4 d0 10 00 01 	addl   $0x1,0x10d0a4
  101c03:	31 c0                	xor    %eax,%eax
  101c05:	89 15 a8 d0 10 00    	mov    %edx,0x10d0a8
  101c0b:	83 c4 1c             	add    $0x1c,%esp
  101c0e:	c3                   	ret
  101c0f:	90                   	nop
  101c10:	83 ec 04             	sub    $0x4,%esp
  101c13:	6a 00                	push   $0x0
  101c15:	50                   	push   %eax
  101c16:	50                   	push   %eax
  101c17:	89 44 24 1c          	mov    %eax,0x1c(%esp)
  101c1b:	e8 e0 40 00 00       	call   105d00 <vmm_map_page>
  101c20:	83 c4 10             	add    $0x10,%esp
  101c23:	8b 54 24 0c          	mov    0xc(%esp),%edx
  101c27:	85 c0                	test   %eax,%eax
  101c29:	74 b1                	je     101bdc <heap_grow+0x1c>
  101c2b:	83 ec 0c             	sub    $0xc,%esp
  101c2e:	52                   	push   %edx
  101c2f:	e8 1c 13 00 00       	call   102f50 <pmm_free_page>
  101c34:	83 c4 10             	add    $0x10,%esp
  101c37:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  101c3c:	eb cd                	jmp    101c0b <heap_grow+0x4b>
  101c3e:	66 90                	xchg   %ax,%ax
  101c40:	89 15 ac d0 10 00    	mov    %edx,0x10d0ac
  101c46:	eb b4                	jmp    101bfc <heap_grow+0x3c>
  101c48:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  101c4f:	00 

00101c50 <heap_init>:
  101c50:	83 ec 0c             	sub    $0xc,%esp
  101c53:	e8 68 ff ff ff       	call   101bc0 <heap_grow>
  101c58:	85 c0                	test   %eax,%eax
  101c5a:	75 34                	jne    101c90 <heap_init+0x40>
  101c5c:	83 ec 0c             	sub    $0xc,%esp
  101c5f:	68 80 6c 10 00       	push   $0x106c80
  101c64:	e8 b7 ec ff ff       	call   100920 <console_puts>
  101c69:	58                   	pop    %eax
  101c6a:	ff 35 a4 d0 10 00    	push   0x10d0a4
  101c70:	e8 3b ed ff ff       	call   1009b0 <console_put_dec>
  101c75:	c7 04 24 ce 60 10 00 	movl   $0x1060ce,(%esp)
  101c7c:	e8 9f ec ff ff       	call   100920 <console_puts>
  101c81:	83 c4 10             	add    $0x10,%esp
  101c84:	83 c4 0c             	add    $0xc,%esp
  101c87:	c3                   	ret
  101c88:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  101c8f:	00 
  101c90:	83 ec 0c             	sub    $0xc,%esp
  101c93:	68 54 6c 10 00       	push   $0x106c54
  101c98:	e8 83 ec ff ff       	call   100920 <console_puts>
  101c9d:	83 c4 10             	add    $0x10,%esp
  101ca0:	83 c4 0c             	add    $0xc,%esp
  101ca3:	c3                   	ret
  101ca4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  101ca8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  101caf:	00 

00101cb0 <kmalloc>:
  101cb0:	56                   	push   %esi
  101cb1:	53                   	push   %ebx
  101cb2:	83 ec 04             	sub    $0x4,%esp
  101cb5:	8b 5c 24 10          	mov    0x10(%esp),%ebx
  101cb9:	85 db                	test   %ebx,%ebx
  101cbb:	74 45                	je     101d02 <kmalloc+0x52>
  101cbd:	83 c3 03             	add    $0x3,%ebx
  101cc0:	be 02 00 00 00       	mov    $0x2,%esi
  101cc5:	83 e3 fc             	and    $0xfffffffc,%ebx
  101cc8:	a1 ac d0 10 00       	mov    0x10d0ac,%eax
  101ccd:	85 c0                	test   %eax,%eax
  101ccf:	74 23                	je     101cf4 <kmalloc+0x44>
  101cd1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  101cd8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  101cdf:	00 
  101ce0:	8b 50 04             	mov    0x4(%eax),%edx
  101ce3:	85 d2                	test   %edx,%edx
  101ce5:	74 06                	je     101ced <kmalloc+0x3d>
  101ce7:	8b 10                	mov    (%eax),%edx
  101ce9:	39 da                	cmp    %ebx,%edx
  101ceb:	73 23                	jae    101d10 <kmalloc+0x60>
  101ced:	8b 40 08             	mov    0x8(%eax),%eax
  101cf0:	85 c0                	test   %eax,%eax
  101cf2:	75 ec                	jne    101ce0 <kmalloc+0x30>
  101cf4:	e8 c7 fe ff ff       	call   101bc0 <heap_grow>
  101cf9:	85 c0                	test   %eax,%eax
  101cfb:	75 05                	jne    101d02 <kmalloc+0x52>
  101cfd:	83 fe 01             	cmp    $0x1,%esi
  101d00:	75 4e                	jne    101d50 <kmalloc+0xa0>
  101d02:	83 c4 04             	add    $0x4,%esp
  101d05:	31 c0                	xor    %eax,%eax
  101d07:	5b                   	pop    %ebx
  101d08:	5e                   	pop    %esi
  101d09:	c3                   	ret
  101d0a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  101d10:	8d 4b 0c             	lea    0xc(%ebx),%ecx
  101d13:	39 d1                	cmp    %edx,%ecx
  101d15:	73 23                	jae    101d3a <kmalloc+0x8a>
  101d17:	29 da                	sub    %ebx,%edx
  101d19:	01 c1                	add    %eax,%ecx
  101d1b:	83 ea 0c             	sub    $0xc,%edx
  101d1e:	c7 41 04 01 00 00 00 	movl   $0x1,0x4(%ecx)
  101d25:	89 11                	mov    %edx,(%ecx)
  101d27:	8b 50 08             	mov    0x8(%eax),%edx
  101d2a:	89 51 08             	mov    %edx,0x8(%ecx)
  101d2d:	39 05 a8 d0 10 00    	cmp    %eax,0x10d0a8
  101d33:	74 25                	je     101d5a <kmalloc+0xaa>
  101d35:	89 18                	mov    %ebx,(%eax)
  101d37:	89 48 08             	mov    %ecx,0x8(%eax)
  101d3a:	c7 40 04 00 00 00 00 	movl   $0x0,0x4(%eax)
  101d41:	83 c4 04             	add    $0x4,%esp
  101d44:	83 c0 0c             	add    $0xc,%eax
  101d47:	5b                   	pop    %ebx
  101d48:	5e                   	pop    %esi
  101d49:	c3                   	ret
  101d4a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  101d50:	be 01 00 00 00       	mov    $0x1,%esi
  101d55:	e9 6e ff ff ff       	jmp    101cc8 <kmalloc+0x18>
  101d5a:	89 0d a8 d0 10 00    	mov    %ecx,0x10d0a8
  101d60:	eb d3                	jmp    101d35 <kmalloc+0x85>
  101d62:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  101d68:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  101d6f:	00 

00101d70 <kfree>:
  101d70:	55                   	push   %ebp
  101d71:	57                   	push   %edi
  101d72:	56                   	push   %esi
  101d73:	53                   	push   %ebx
  101d74:	8b 44 24 14          	mov    0x14(%esp),%eax
  101d78:	85 c0                	test   %eax,%eax
  101d7a:	74 6d                	je     101de9 <kfree+0x79>
  101d7c:	8b 15 ac d0 10 00    	mov    0x10d0ac,%edx
  101d82:	c7 40 f8 01 00 00 00 	movl   $0x1,-0x8(%eax)
  101d89:	85 d2                	test   %edx,%edx
  101d8b:	74 5c                	je     101de9 <kfree+0x79>
  101d8d:	8b 42 08             	mov    0x8(%edx),%eax
  101d90:	85 c0                	test   %eax,%eax
  101d92:	74 55                	je     101de9 <kfree+0x79>
  101d94:	8b 1d a8 d0 10 00    	mov    0x10d0a8,%ebx
  101d9a:	31 f6                	xor    %esi,%esi
  101d9c:	bd 01 00 00 00       	mov    $0x1,%ebp
  101da1:	eb 2a                	jmp    101dcd <kfree+0x5d>
  101da3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  101da8:	8b 48 04             	mov    0x4(%eax),%ecx
  101dab:	85 c9                	test   %ecx,%ecx
  101dad:	74 25                	je     101dd4 <kfree+0x64>
  101daf:	8b 78 08             	mov    0x8(%eax),%edi
  101db2:	8b 08                	mov    (%eax),%ecx
  101db4:	03 0a                	add    (%edx),%ecx
  101db6:	83 c1 0c             	add    $0xc,%ecx
  101db9:	89 7a 08             	mov    %edi,0x8(%edx)
  101dbc:	39 d8                	cmp    %ebx,%eax
  101dbe:	8b 42 08             	mov    0x8(%edx),%eax
  101dc1:	89 0a                	mov    %ecx,(%edx)
  101dc3:	0f 44 da             	cmove  %edx,%ebx
  101dc6:	0f 44 f5             	cmove  %ebp,%esi
  101dc9:	85 c0                	test   %eax,%eax
  101dcb:	74 10                	je     101ddd <kfree+0x6d>
  101dcd:	8b 7a 04             	mov    0x4(%edx),%edi
  101dd0:	85 ff                	test   %edi,%edi
  101dd2:	75 d4                	jne    101da8 <kfree+0x38>
  101dd4:	89 c2                	mov    %eax,%edx
  101dd6:	8b 42 08             	mov    0x8(%edx),%eax
  101dd9:	85 c0                	test   %eax,%eax
  101ddb:	75 f0                	jne    101dcd <kfree+0x5d>
  101ddd:	89 f0                	mov    %esi,%eax
  101ddf:	84 c0                	test   %al,%al
  101de1:	74 06                	je     101de9 <kfree+0x79>
  101de3:	89 1d a8 d0 10 00    	mov    %ebx,0x10d0a8
  101de9:	5b                   	pop    %ebx
  101dea:	5e                   	pop    %esi
  101deb:	5f                   	pop    %edi
  101dec:	5d                   	pop    %ebp
  101ded:	c3                   	ret
  101dee:	66 90                	xchg   %ax,%ax

00101df0 <heap_pages_used>:
  101df0:	a1 a4 d0 10 00       	mov    0x10d0a4,%eax
  101df5:	c3                   	ret
  101df6:	66 90                	xchg   %ax,%ax
  101df8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  101dff:	00 

00101e00 <heap_stats>:
  101e00:	a1 ac d0 10 00       	mov    0x10d0ac,%eax
  101e05:	56                   	push   %esi
  101e06:	31 c9                	xor    %ecx,%ecx
  101e08:	31 f6                	xor    %esi,%esi
  101e0a:	53                   	push   %ebx
  101e0b:	31 db                	xor    %ebx,%ebx
  101e0d:	85 c0                	test   %eax,%eax
  101e0f:	75 1e                	jne    101e2f <heap_stats+0x2f>
  101e11:	eb 2d                	jmp    101e40 <heap_stats+0x40>
  101e13:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  101e18:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  101e1f:	00 
  101e20:	8b 40 08             	mov    0x8(%eax),%eax
  101e23:	83 c6 01             	add    $0x1,%esi
  101e26:	39 d1                	cmp    %edx,%ecx
  101e28:	0f 42 ca             	cmovb  %edx,%ecx
  101e2b:	85 c0                	test   %eax,%eax
  101e2d:	74 11                	je     101e40 <heap_stats+0x40>
  101e2f:	8b 10                	mov    (%eax),%edx
  101e31:	83 78 04 00          	cmpl   $0x0,0x4(%eax)
  101e35:	75 e9                	jne    101e20 <heap_stats+0x20>
  101e37:	8b 40 08             	mov    0x8(%eax),%eax
  101e3a:	01 d3                	add    %edx,%ebx
  101e3c:	85 c0                	test   %eax,%eax
  101e3e:	75 ef                	jne    101e2f <heap_stats+0x2f>
  101e40:	8b 44 24 0c          	mov    0xc(%esp),%eax
  101e44:	85 c0                	test   %eax,%eax
  101e46:	74 06                	je     101e4e <heap_stats+0x4e>
  101e48:	8b 44 24 0c          	mov    0xc(%esp),%eax
  101e4c:	89 30                	mov    %esi,(%eax)
  101e4e:	8b 54 24 10          	mov    0x10(%esp),%edx
  101e52:	85 d2                	test   %edx,%edx
  101e54:	74 06                	je     101e5c <heap_stats+0x5c>
  101e56:	8b 44 24 10          	mov    0x10(%esp),%eax
  101e5a:	89 08                	mov    %ecx,(%eax)
  101e5c:	8b 44 24 14          	mov    0x14(%esp),%eax
  101e60:	85 c0                	test   %eax,%eax
  101e62:	74 06                	je     101e6a <heap_stats+0x6a>
  101e64:	8b 44 24 14          	mov    0x14(%esp),%eax
  101e68:	89 18                	mov    %ebx,(%eax)
  101e6a:	5b                   	pop    %ebx
  101e6b:	5e                   	pop    %esi
  101e6c:	c3                   	ret
  101e6d:	66 90                	xchg   %ax,%ax
  101e6f:	66 90                	xchg   %ax,%ax
  101e71:	66 90                	xchg   %ax,%ax
  101e73:	66 90                	xchg   %ax,%ax
  101e75:	66 90                	xchg   %ax,%ax
  101e77:	66 90                	xchg   %ax,%ax
  101e79:	66 90                	xchg   %ax,%ax
  101e7b:	66 90                	xchg   %ax,%ax
  101e7d:	66 90                	xchg   %ax,%ax
  101e7f:	90                   	nop

00101e80 <timer_get_ticks>:
  101e80:	a1 c0 d0 10 00       	mov    0x10d0c0,%eax
  101e85:	c3                   	ret
  101e86:	66 90                	xchg   %ax,%ax
  101e88:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  101e8f:	00 

00101e90 <timer_get_seconds>:
  101e90:	8b 15 c0 d0 10 00    	mov    0x10d0c0,%edx
  101e96:	b8 1f 85 eb 51       	mov    $0x51eb851f,%eax
  101e9b:	f7 e2                	mul    %edx
  101e9d:	89 d0                	mov    %edx,%eax
  101e9f:	c1 e8 05             	shr    $0x5,%eax
  101ea2:	c3                   	ret
  101ea3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  101ea8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  101eaf:	00 

00101eb0 <idt_set_gate>:
  101eb0:	53                   	push   %ebx
  101eb1:	0f b6 44 24 08       	movzbl 0x8(%esp),%eax
  101eb6:	8b 54 24 0c          	mov    0xc(%esp),%edx
  101eba:	8b 4c 24 14          	mov    0x14(%esp),%ecx
  101ebe:	8b 5c 24 10          	mov    0x10(%esp),%ebx
  101ec2:	66 89 14 c5 e0 d0 10 	mov    %dx,0x10d0e0(,%eax,8)
  101ec9:	00 
  101eca:	c1 ea 10             	shr    $0x10,%edx
  101ecd:	66 89 14 c5 e6 d0 10 	mov    %dx,0x10d0e6(,%eax,8)
  101ed4:	00 
  101ed5:	0f b7 15 d0 7c 10 00 	movzwl 0x107cd0,%edx
  101edc:	66 89 1c c5 e2 d0 10 	mov    %bx,0x10d0e2(,%eax,8)
  101ee3:	00 
  101ee4:	88 ce                	mov    %cl,%dh
  101ee6:	66 89 14 c5 e4 d0 10 	mov    %dx,0x10d0e4(,%eax,8)
  101eed:	00 
  101eee:	5b                   	pop    %ebx
  101eef:	c3                   	ret

00101ef0 <pic_init>:
  101ef0:	b8 11 00 00 00       	mov    $0x11,%eax
  101ef5:	e6 20                	out    %al,$0x20
  101ef7:	31 c0                	xor    %eax,%eax
  101ef9:	e6 80                	out    %al,$0x80
  101efb:	b8 11 00 00 00       	mov    $0x11,%eax
  101f00:	e6 a0                	out    %al,$0xa0
  101f02:	31 c0                	xor    %eax,%eax
  101f04:	e6 80                	out    %al,$0x80
  101f06:	b8 20 00 00 00       	mov    $0x20,%eax
  101f0b:	e6 21                	out    %al,$0x21
  101f0d:	31 c0                	xor    %eax,%eax
  101f0f:	e6 80                	out    %al,$0x80
  101f11:	b8 28 00 00 00       	mov    $0x28,%eax
  101f16:	e6 a1                	out    %al,$0xa1
  101f18:	31 c0                	xor    %eax,%eax
  101f1a:	e6 80                	out    %al,$0x80
  101f1c:	b8 04 00 00 00       	mov    $0x4,%eax
  101f21:	e6 21                	out    %al,$0x21
  101f23:	31 c0                	xor    %eax,%eax
  101f25:	e6 80                	out    %al,$0x80
  101f27:	b8 02 00 00 00       	mov    $0x2,%eax
  101f2c:	e6 a1                	out    %al,$0xa1
  101f2e:	31 c0                	xor    %eax,%eax
  101f30:	e6 80                	out    %al,$0x80
  101f32:	b8 01 00 00 00       	mov    $0x1,%eax
  101f37:	e6 21                	out    %al,$0x21
  101f39:	31 c0                	xor    %eax,%eax
  101f3b:	e6 80                	out    %al,$0x80
  101f3d:	b8 01 00 00 00       	mov    $0x1,%eax
  101f42:	e6 a1                	out    %al,$0xa1
  101f44:	31 c0                	xor    %eax,%eax
  101f46:	e6 80                	out    %al,$0x80
  101f48:	e6 21                	out    %al,$0x21
  101f4a:	e6 80                	out    %al,$0x80
  101f4c:	e6 a1                	out    %al,$0xa1
  101f4e:	e6 80                	out    %al,$0x80
  101f50:	c3                   	ret
  101f51:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  101f58:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  101f5f:	00 

00101f60 <pit_init>:
  101f60:	b8 36 00 00 00       	mov    $0x36,%eax
  101f65:	e6 43                	out    %al,$0x43
  101f67:	b8 9b ff ff ff       	mov    $0xffffff9b,%eax
  101f6c:	e6 40                	out    %al,$0x40
  101f6e:	b8 2e 00 00 00       	mov    $0x2e,%eax
  101f73:	e6 40                	out    %al,$0x40
  101f75:	c3                   	ret
  101f76:	66 90                	xchg   %ax,%ax
  101f78:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  101f7f:	00 

00101f80 <idt_handler>:
  101f80:	55                   	push   %ebp
  101f81:	57                   	push   %edi
  101f82:	56                   	push   %esi
  101f83:	53                   	push   %ebx
  101f84:	83 ec 1c             	sub    $0x1c,%esp
  101f87:	8b 5c 24 30          	mov    0x30(%esp),%ebx
  101f8b:	8b 43 24             	mov    0x24(%ebx),%eax
  101f8e:	83 f8 1f             	cmp    $0x1f,%eax
  101f91:	0f 87 cb 01 00 00    	ja     102162 <idt_handler+0x1e2>
  101f97:	31 c9                	xor    %ecx,%ecx
  101f99:	83 f8 0e             	cmp    $0xe,%eax
  101f9c:	0f 94 c1             	sete   %cl
  101f9f:	31 d2                	xor    %edx,%edx
  101fa1:	8d 4c 09 01          	lea    0x1(%ecx,%ecx,1),%ecx
  101fa5:	8d 76 00             	lea    0x0(%esi),%esi
  101fa8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  101faf:	00 
  101fb0:	b8 b6 ff ff ff       	mov    $0xffffffb6,%eax
  101fb5:	e6 43                	out    %al,$0x43
  101fb7:	b8 4b 00 00 00       	mov    $0x4b,%eax
  101fbc:	e6 42                	out    %al,$0x42
  101fbe:	b8 05 00 00 00       	mov    $0x5,%eax
  101fc3:	e6 42                	out    %al,$0x42
  101fc5:	e4 61                	in     $0x61,%al
  101fc7:	89 c5                	mov    %eax,%ebp
  101fc9:	83 c8 03             	or     $0x3,%eax
  101fcc:	e6 61                	out    %al,$0x61
  101fce:	c7 44 24 08 00 00 00 	movl   $0x0,0x8(%esp)
  101fd5:	00 
  101fd6:	8b 44 24 08          	mov    0x8(%esp),%eax
  101fda:	3d ff 08 3d 00       	cmp    $0x3d08ff,%eax
  101fdf:	77 26                	ja     102007 <idt_handler+0x87>
  101fe1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  101fe8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  101fef:	00 
  101ff0:	90                   	nop
  101ff1:	8b 44 24 08          	mov    0x8(%esp),%eax
  101ff5:	83 c0 01             	add    $0x1,%eax
  101ff8:	89 44 24 08          	mov    %eax,0x8(%esp)
  101ffc:	8b 44 24 08          	mov    0x8(%esp),%eax
  102000:	3d ff 08 3d 00       	cmp    $0x3d08ff,%eax
  102005:	76 e9                	jbe    101ff0 <idt_handler+0x70>
  102007:	89 e8                	mov    %ebp,%eax
  102009:	83 e0 fc             	and    $0xfffffffc,%eax
  10200c:	e6 61                	out    %al,$0x61
  10200e:	c7 44 24 0c 00 00 00 	movl   $0x0,0xc(%esp)
  102015:	00 
  102016:	8b 44 24 0c          	mov    0xc(%esp),%eax
  10201a:	3d 1f a1 07 00       	cmp    $0x7a11f,%eax
  10201f:	77 26                	ja     102047 <idt_handler+0xc7>
  102021:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  102028:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10202f:	00 
  102030:	90                   	nop
  102031:	8b 44 24 0c          	mov    0xc(%esp),%eax
  102035:	83 c0 01             	add    $0x1,%eax
  102038:	89 44 24 0c          	mov    %eax,0xc(%esp)
  10203c:	8b 44 24 0c          	mov    0xc(%esp),%eax
  102040:	3d 1f a1 07 00       	cmp    $0x7a11f,%eax
  102045:	76 e9                	jbe    102030 <idt_handler+0xb0>
  102047:	83 c2 01             	add    $0x1,%edx
  10204a:	39 d1                	cmp    %edx,%ecx
  10204c:	0f 85 5e ff ff ff    	jne    101fb0 <idt_handler+0x30>
  102052:	83 ec 0c             	sub    $0xc,%esp
  102055:	68 d7 60 10 00       	push   $0x1060d7
  10205a:	e8 c1 e8 ff ff       	call   100920 <console_puts>
  10205f:	8b 43 24             	mov    0x24(%ebx),%eax
  102062:	5f                   	pop    %edi
  102063:	ff 34 85 80 7c 10 00 	push   0x107c80(,%eax,4)
  10206a:	e8 b1 e8 ff ff       	call   100920 <console_puts>
  10206f:	c7 04 24 f0 60 10 00 	movl   $0x1060f0,(%esp)
  102076:	e8 a5 e8 ff ff       	call   100920 <console_puts>
  10207b:	5d                   	pop    %ebp
  10207c:	ff 73 28             	push   0x28(%ebx)
  10207f:	e8 cc e8 ff ff       	call   100950 <console_puthex32>
  102084:	83 c4 10             	add    $0x10,%esp
  102087:	83 7b 24 0e          	cmpl   $0xe,0x24(%ebx)
  10208b:	0f 84 24 01 00 00    	je     1021b5 <idt_handler+0x235>
  102091:	83 ec 0c             	sub    $0xc,%esp
  102094:	68 12 61 10 00       	push   $0x106112
  102099:	e8 82 e8 ff ff       	call   100920 <console_puts>
  10209e:	5a                   	pop    %edx
  10209f:	ff 73 2c             	push   0x2c(%ebx)
  1020a2:	e8 a9 e8 ff ff       	call   100950 <console_puthex32>
  1020a7:	c7 04 24 19 61 10 00 	movl   $0x106119,(%esp)
  1020ae:	e8 6d e8 ff ff       	call   100920 <console_puts>
  1020b3:	59                   	pop    %ecx
  1020b4:	ff 73 30             	push   0x30(%ebx)
  1020b7:	e8 94 e8 ff ff       	call   100950 <console_puthex32>
  1020bc:	c7 04 24 1f 61 10 00 	movl   $0x10611f,(%esp)
  1020c3:	e8 58 e8 ff ff       	call   100920 <console_puts>
  1020c8:	5e                   	pop    %esi
  1020c9:	ff 73 34             	push   0x34(%ebx)
  1020cc:	31 f6                	xor    %esi,%esi
  1020ce:	e8 7d e8 ff ff       	call   100950 <console_puthex32>
  1020d3:	c7 04 24 2a 61 10 00 	movl   $0x10612a,(%esp)
  1020da:	e8 41 e8 ff ff       	call   100920 <console_puts>
  1020df:	83 c4 10             	add    $0x10,%esp
  1020e2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  1020e8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1020ef:	00 
  1020f0:	f7 c6 03 00 00 00    	test   $0x3,%esi
  1020f6:	74 40                	je     102138 <idt_handler+0x1b8>
  1020f8:	83 ec 0c             	sub    $0xc,%esp
  1020fb:	ff 34 b3             	push   (%ebx,%esi,4)
  1020fe:	83 c6 01             	add    $0x1,%esi
  102101:	e8 4a e8 ff ff       	call   100950 <console_puthex32>
  102106:	c7 04 24 39 61 10 00 	movl   $0x106139,(%esp)
  10210d:	e8 0e e8 ff ff       	call   100920 <console_puts>
  102112:	83 c4 10             	add    $0x10,%esp
  102115:	83 fe 10             	cmp    $0x10,%esi
  102118:	75 d6                	jne    1020f0 <idt_handler+0x170>
  10211a:	83 ec 0c             	sub    $0xc,%esp
  10211d:	68 3b 61 10 00       	push   $0x10613b
  102122:	e8 f9 e7 ff ff       	call   100920 <console_puts>
  102127:	e8 c4 e6 ff ff       	call   1007f0 <console_flush>
  10212c:	83 c4 10             	add    $0x10,%esp
  10212f:	90                   	nop
  102130:	fa                   	cli
  102131:	f4                   	hlt
  102132:	eb fc                	jmp    102130 <idt_handler+0x1b0>
  102134:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  102138:	83 ec 0c             	sub    $0xc,%esp
  10213b:	68 37 61 10 00       	push   $0x106137
  102140:	e8 db e7 ff ff       	call   100920 <console_puts>
  102145:	58                   	pop    %eax
  102146:	ff 34 b3             	push   (%ebx,%esi,4)
  102149:	83 c6 01             	add    $0x1,%esi
  10214c:	e8 ff e7 ff ff       	call   100950 <console_puthex32>
  102151:	c7 04 24 39 61 10 00 	movl   $0x106139,(%esp)
  102158:	e8 c3 e7 ff ff       	call   100920 <console_puts>
  10215d:	83 c4 10             	add    $0x10,%esp
  102160:	eb 8e                	jmp    1020f0 <idt_handler+0x170>
  102162:	83 f8 20             	cmp    $0x20,%eax
  102165:	74 27                	je     10218e <idt_handler+0x20e>
  102167:	83 f8 21             	cmp    $0x21,%eax
  10216a:	74 69                	je     1021d5 <idt_handler+0x255>
  10216c:	3d 80 00 00 00       	cmp    $0x80,%eax
  102171:	74 69                	je     1021dc <idt_handler+0x25c>
  102173:	83 f8 27             	cmp    $0x27,%eax
  102176:	76 07                	jbe    10217f <idt_handler+0x1ff>
  102178:	b8 20 00 00 00       	mov    $0x20,%eax
  10217d:	e6 a0                	out    %al,$0xa0
  10217f:	b8 20 00 00 00       	mov    $0x20,%eax
  102184:	e6 20                	out    %al,$0x20
  102186:	83 c4 1c             	add    $0x1c,%esp
  102189:	5b                   	pop    %ebx
  10218a:	5e                   	pop    %esi
  10218b:	5f                   	pop    %edi
  10218c:	5d                   	pop    %ebp
  10218d:	c3                   	ret
  10218e:	a1 c0 d0 10 00       	mov    0x10d0c0,%eax
  102193:	83 c0 01             	add    $0x1,%eax
  102196:	a3 c0 d0 10 00       	mov    %eax,0x10d0c0
  10219b:	e8 d0 10 00 00       	call   103270 <proc_schedule_tick>
  1021a0:	8b 43 24             	mov    0x24(%ebx),%eax
  1021a3:	83 f8 27             	cmp    $0x27,%eax
  1021a6:	77 d0                	ja     102178 <idt_handler+0x1f8>
  1021a8:	83 f8 1f             	cmp    $0x1f,%eax
  1021ab:	77 d2                	ja     10217f <idt_handler+0x1ff>
  1021ad:	83 c4 1c             	add    $0x1c,%esp
  1021b0:	5b                   	pop    %ebx
  1021b1:	5e                   	pop    %esi
  1021b2:	5f                   	pop    %edi
  1021b3:	5d                   	pop    %ebp
  1021b4:	c3                   	ret
  1021b5:	0f 20 d6             	mov    %cr2,%esi
  1021b8:	83 ec 0c             	sub    $0xc,%esp
  1021bb:	68 fe 60 10 00       	push   $0x1060fe
  1021c0:	e8 5b e7 ff ff       	call   100920 <console_puts>
  1021c5:	89 34 24             	mov    %esi,(%esp)
  1021c8:	e8 83 e7 ff ff       	call   100950 <console_puthex32>
  1021cd:	83 c4 10             	add    $0x10,%esp
  1021d0:	e9 bc fe ff ff       	jmp    102091 <idt_handler+0x111>
  1021d5:	e8 16 02 00 00       	call   1023f0 <keyboard_interrupt_handler>
  1021da:	eb c4                	jmp    1021a0 <idt_handler+0x220>
  1021dc:	83 ec 0c             	sub    $0xc,%esp
  1021df:	53                   	push   %ebx
  1021e0:	e8 cb 27 00 00       	call   1049b0 <syscall_handler>
  1021e5:	83 c4 10             	add    $0x10,%esp
  1021e8:	eb b6                	jmp    1021a0 <idt_handler+0x220>
  1021ea:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi

001021f0 <idt_init>:
  1021f0:	57                   	push   %edi
  1021f1:	31 c0                	xor    %eax,%eax
  1021f3:	56                   	push   %esi
  1021f4:	53                   	push   %ebx
  1021f5:	bb ff 07 00 00       	mov    $0x7ff,%ebx
  1021fa:	83 c4 80             	add    $0xffffff80,%esp
  1021fd:	66 89 1d c4 d0 10 00 	mov    %bx,0x10d0c4
  102204:	0f b7 15 d0 7c 10 00 	movzwl 0x107cd0,%edx
  10220b:	c7 05 c6 d0 10 00 e0 	movl   $0x10d0e0,0x10d0c6
  102212:	d0 10 00 
  102215:	eb 29                	jmp    102240 <idt_init+0x50>
  102217:	90                   	nop
  102218:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10221f:	00 
  102220:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102227:	00 
  102228:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10222f:	00 
  102230:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102237:	00 
  102238:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10223f:	00 
  102240:	31 c9                	xor    %ecx,%ecx
  102242:	66 89 14 c5 e4 d0 10 	mov    %dx,0x10d0e4(,%eax,8)
  102249:	00 
  10224a:	66 89 0c c5 e6 d0 10 	mov    %cx,0x10d0e6(,%eax,8)
  102251:	00 
  102252:	c7 04 c5 e0 d0 10 00 	movl   $0x0,0x10d0e0(,%eax,8)
  102259:	00 00 00 00 
  10225d:	83 c0 01             	add    $0x1,%eax
  102260:	3d 00 01 00 00       	cmp    $0x100,%eax
  102265:	75 d9                	jne    102240 <idt_init+0x50>
  102267:	b9 20 00 00 00       	mov    $0x20,%ecx
  10226c:	89 e7                	mov    %esp,%edi
  10226e:	be 00 7c 10 00       	mov    $0x107c00,%esi
  102273:	31 c0                	xor    %eax,%eax
  102275:	f3 a5                	rep movsl %ds:(%esi),%es:(%edi)
  102277:	0f b7 0d d2 7c 10 00 	movzwl 0x107cd2,%ecx
  10227e:	66 90                	xchg   %ax,%ax
  102280:	8b 14 84             	mov    (%esp,%eax,4),%edx
  102283:	66 89 0c c5 e4 d0 10 	mov    %cx,0x10d0e4(,%eax,8)
  10228a:	00 
  10228b:	66 89 14 c5 e0 d0 10 	mov    %dx,0x10d0e0(,%eax,8)
  102292:	00 
  102293:	c1 ea 10             	shr    $0x10,%edx
  102296:	66 89 14 c5 e6 d0 10 	mov    %dx,0x10d0e6(,%eax,8)
  10229d:	00 
  10229e:	ba 08 00 00 00       	mov    $0x8,%edx
  1022a3:	66 89 14 c5 e2 d0 10 	mov    %dx,0x10d0e2(,%eax,8)
  1022aa:	00 
  1022ab:	83 c0 01             	add    $0x1,%eax
  1022ae:	83 f8 20             	cmp    $0x20,%eax
  1022b1:	75 cd                	jne    102280 <idt_init+0x90>
  1022b3:	c7 05 e2 d1 10 00 08 	movl   $0x8e000008,0x10d1e2
  1022ba:	00 00 8e 
  1022bd:	b8 70 01 10 00       	mov    $0x100170,%eax
  1022c2:	66 a3 e0 d1 10 00    	mov    %ax,0x10d1e0
  1022c8:	c1 e8 10             	shr    $0x10,%eax
  1022cb:	66 a3 e6 d1 10 00    	mov    %ax,0x10d1e6
  1022d1:	b8 77 01 10 00       	mov    $0x100177,%eax
  1022d6:	66 a3 e8 d1 10 00    	mov    %ax,0x10d1e8
  1022dc:	c1 e8 10             	shr    $0x10,%eax
  1022df:	66 a3 ee d1 10 00    	mov    %ax,0x10d1ee
  1022e5:	b8 7e 01 10 00       	mov    $0x10017e,%eax
  1022ea:	66 a3 e0 d4 10 00    	mov    %ax,0x10d4e0
  1022f0:	c1 e8 10             	shr    $0x10,%eax
  1022f3:	66 a3 e6 d4 10 00    	mov    %ax,0x10d4e6
  1022f9:	b8 c4 d0 10 00       	mov    $0x10d0c4,%eax
  1022fe:	c7 05 ea d1 10 00 08 	movl   $0x8e000008,0x10d1ea
  102305:	00 00 8e 
  102308:	c7 05 e2 d4 10 00 08 	movl   $0xee000008,0x10d4e2
  10230f:	00 00 ee 
  102312:	0f 01 18             	lidtl  (%eax)
  102315:	fb                   	sti
  102316:	83 ec 80             	sub    $0xffffff80,%esp
  102319:	5b                   	pop    %ebx
  10231a:	5e                   	pop    %esi
  10231b:	5f                   	pop    %edi
  10231c:	c3                   	ret
  10231d:	66 90                	xchg   %ax,%ax
  10231f:	90                   	nop

00102320 <input_set_source>:
  102320:	8b 44 24 04          	mov    0x4(%esp),%eax
  102324:	83 f8 03             	cmp    $0x3,%eax
  102327:	77 05                	ja     10232e <input_set_source+0xe>
  102329:	a3 14 c0 10 00       	mov    %eax,0x10c014
  10232e:	c3                   	ret
  10232f:	90                   	nop

00102330 <input_get_source>:
  102330:	a1 14 c0 10 00       	mov    0x10c014,%eax
  102335:	c3                   	ret
  102336:	66 90                	xchg   %ax,%ax
  102338:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10233f:	00 

00102340 <input_source_active>:
  102340:	8b 44 24 04          	mov    0x4(%esp),%eax
  102344:	23 05 14 c0 10 00    	and    0x10c014,%eax
  10234a:	0f 95 c0             	setne  %al
  10234d:	0f b6 c0             	movzbl %al,%eax
  102350:	c3                   	ret
  102351:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  102358:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10235f:	00 

00102360 <input_push>:
  102360:	a1 e8 d8 10 00       	mov    0x10d8e8,%eax
  102365:	8b 4c 24 04          	mov    0x4(%esp),%ecx
  102369:	83 c0 01             	add    $0x1,%eax
  10236c:	99                   	cltd
  10236d:	c1 ea 18             	shr    $0x18,%edx
  102370:	01 d0                	add    %edx,%eax
  102372:	0f b6 c0             	movzbl %al,%eax
  102375:	29 d0                	sub    %edx,%eax
  102377:	8b 15 e4 d8 10 00    	mov    0x10d8e4,%edx
  10237d:	39 c2                	cmp    %eax,%edx
  10237f:	74 17                	je     102398 <input_push+0x38>
  102381:	8b 15 e8 d8 10 00    	mov    0x10d8e8,%edx
  102387:	a3 e8 d8 10 00       	mov    %eax,0x10d8e8
  10238c:	88 8a 00 d9 10 00    	mov    %cl,0x10d900(%edx)
  102392:	c3                   	ret
  102393:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  102398:	83 05 e0 d8 10 00 01 	addl   $0x1,0x10d8e0
  10239f:	c3                   	ret

001023a0 <input_get_drops>:
  1023a0:	a1 e0 d8 10 00       	mov    0x10d8e0,%eax
  1023a5:	c3                   	ret
  1023a6:	66 90                	xchg   %ax,%ax
  1023a8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1023af:	00 

001023b0 <input_getchar>:
  1023b0:	8b 15 e8 d8 10 00    	mov    0x10d8e8,%edx
  1023b6:	a1 e4 d8 10 00       	mov    0x10d8e4,%eax
  1023bb:	31 c9                	xor    %ecx,%ecx
  1023bd:	39 c2                	cmp    %eax,%edx
  1023bf:	74 24                	je     1023e5 <input_getchar+0x35>
  1023c1:	a1 e4 d8 10 00       	mov    0x10d8e4,%eax
  1023c6:	0f b6 88 00 d9 10 00 	movzbl 0x10d900(%eax),%ecx
  1023cd:	a1 e4 d8 10 00       	mov    0x10d8e4,%eax
  1023d2:	83 c0 01             	add    $0x1,%eax
  1023d5:	99                   	cltd
  1023d6:	c1 ea 18             	shr    $0x18,%edx
  1023d9:	01 d0                	add    %edx,%eax
  1023db:	0f b6 c0             	movzbl %al,%eax
  1023de:	29 d0                	sub    %edx,%eax
  1023e0:	a3 e4 d8 10 00       	mov    %eax,0x10d8e4
  1023e5:	89 c8                	mov    %ecx,%eax
  1023e7:	c3                   	ret
  1023e8:	66 90                	xchg   %ax,%ax
  1023ea:	66 90                	xchg   %ax,%ax
  1023ec:	66 90                	xchg   %ax,%ax
  1023ee:	66 90                	xchg   %ax,%ax

001023f0 <keyboard_interrupt_handler>:
  1023f0:	83 ec 18             	sub    $0x18,%esp
  1023f3:	6a 02                	push   $0x2
  1023f5:	e8 46 ff ff ff       	call   102340 <input_source_active>
  1023fa:	83 c4 10             	add    $0x10,%esp
  1023fd:	85 c0                	test   %eax,%eax
  1023ff:	74 16                	je     102417 <keyboard_interrupt_handler+0x27>
  102401:	e4 60                	in     $0x60,%al
  102403:	3c 2a                	cmp    $0x2a,%al
  102405:	74 19                	je     102420 <keyboard_interrupt_handler+0x30>
  102407:	3c 36                	cmp    $0x36,%al
  102409:	74 15                	je     102420 <keyboard_interrupt_handler+0x30>
  10240b:	3c aa                	cmp    $0xaa,%al
  10240d:	74 51                	je     102460 <keyboard_interrupt_handler+0x70>
  10240f:	3c b6                	cmp    $0xb6,%al
  102411:	74 4d                	je     102460 <keyboard_interrupt_handler+0x70>
  102413:	3c 39                	cmp    $0x39,%al
  102415:	76 19                	jbe    102430 <keyboard_interrupt_handler+0x40>
  102417:	83 c4 0c             	add    $0xc,%esp
  10241a:	c3                   	ret
  10241b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  102420:	c7 05 00 da 10 00 01 	movl   $0x1,0x10da00
  102427:	00 00 00 
  10242a:	83 c4 0c             	add    $0xc,%esp
  10242d:	c3                   	ret
  10242e:	66 90                	xchg   %ax,%ax
  102430:	8b 15 00 da 10 00    	mov    0x10da00,%edx
  102436:	0f b6 c0             	movzbl %al,%eax
  102439:	85 d2                	test   %edx,%edx
  10243b:	74 33                	je     102470 <keyboard_interrupt_handler+0x80>
  10243d:	0f be 80 e0 7c 10 00 	movsbl 0x107ce0(%eax),%eax
  102444:	84 c0                	test   %al,%al
  102446:	74 cf                	je     102417 <keyboard_interrupt_handler+0x27>
  102448:	83 ec 0c             	sub    $0xc,%esp
  10244b:	50                   	push   %eax
  10244c:	e8 0f ff ff ff       	call   102360 <input_push>
  102451:	83 c4 10             	add    $0x10,%esp
  102454:	eb c1                	jmp    102417 <keyboard_interrupt_handler+0x27>
  102456:	66 90                	xchg   %ax,%ax
  102458:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10245f:	00 
  102460:	c7 05 00 da 10 00 00 	movl   $0x0,0x10da00
  102467:	00 00 00 
  10246a:	83 c4 0c             	add    $0xc,%esp
  10246d:	c3                   	ret
  10246e:	66 90                	xchg   %ax,%ax
  102470:	0f be 80 20 7d 10 00 	movsbl 0x107d20(%eax),%eax
  102477:	eb cb                	jmp    102444 <keyboard_interrupt_handler+0x54>
  102479:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi

00102480 <keyboard_getchar>:
  102480:	e9 2b ff ff ff       	jmp    1023b0 <input_getchar>
  102485:	66 90                	xchg   %ax,%ax
  102487:	66 90                	xchg   %ax,%ax
  102489:	66 90                	xchg   %ax,%ax
  10248b:	66 90                	xchg   %ax,%ax
  10248d:	66 90                	xchg   %ax,%ax
  10248f:	90                   	nop

00102490 <kernel_main>:
  102490:	56                   	push   %esi
  102491:	b8 32 00 00 00       	mov    $0x32,%eax
  102496:	53                   	push   %ebx
  102497:	83 ec 04             	sub    $0x4,%esp
  10249a:	8b 74 24 10          	mov    0x10(%esp),%esi
  10249e:	8b 5c 24 14          	mov    0x14(%esp),%ebx
  1024a2:	e6 f8                	out    %al,$0xf8
  1024a4:	b8 01 00 00 00       	mov    $0x1,%eax
  1024a9:	e6 80                	out    %al,$0x80
  1024ab:	e8 50 e3 ff ff       	call   100800 <console_init>
  1024b0:	83 ec 0c             	sub    $0xc,%esp
  1024b3:	68 88 62 10 00       	push   $0x106288
  1024b8:	e8 63 e4 ff ff       	call   100920 <console_puts>
  1024bd:	c7 04 24 9f 62 10 00 	movl   $0x10629f,(%esp)
  1024c4:	e8 57 e4 ff ff       	call   100920 <console_puts>
  1024c9:	c7 04 24 a4 6c 10 00 	movl   $0x106ca4,(%esp)
  1024d0:	e8 4b e4 ff ff       	call   100920 <console_puts>
  1024d5:	83 c4 10             	add    $0x10,%esp
  1024d8:	81 fe 89 62 d7 36    	cmp    $0x36d76289,%esi
  1024de:	74 10                	je     1024f0 <kernel_main+0x60>
  1024e0:	83 ec 0c             	sub    $0xc,%esp
  1024e3:	68 c8 6c 10 00       	push   $0x106cc8
  1024e8:	e8 33 e4 ff ff       	call   100920 <console_puts>
  1024ed:	83 c4 10             	add    $0x10,%esp
  1024f0:	e8 5b e6 ff ff       	call   100b50 <gdt_init>
  1024f5:	b8 10 00 00 00       	mov    $0x10,%eax
  1024fa:	e6 80                	out    %al,$0x80
  1024fc:	e8 9f 25 00 00       	call   104aa0 <tss_init>
  102501:	b8 14 00 00 00       	mov    $0x14,%eax
  102506:	e6 80                	out    %al,$0x80
  102508:	83 ec 0c             	sub    $0xc,%esp
  10250b:	53                   	push   %ebx
  10250c:	e8 3f 07 00 00       	call   102c50 <pmm_init>
  102511:	b8 20 00 00 00       	mov    $0x20,%eax
  102516:	e6 80                	out    %al,$0x80
  102518:	e8 03 37 00 00       	call   105c20 <vmm_init>
  10251d:	b8 30 00 00 00       	mov    $0x30,%eax
  102522:	e6 80                	out    %al,$0x80
  102524:	e8 27 f7 ff ff       	call   101c50 <heap_init>
  102529:	b8 40 00 00 00       	mov    $0x40,%eax
  10252e:	e6 80                	out    %al,$0x80
  102530:	e8 ab 29 00 00       	call   104ee0 <vfs_init>
  102535:	b8 50 00 00 00       	mov    $0x50,%eax
  10253a:	e6 80                	out    %al,$0x80
  10253c:	b8 60 00 00 00       	mov    $0x60,%eax
  102541:	e6 80                	out    %al,$0x80
  102543:	89 1c 24             	mov    %ebx,(%esp)
  102546:	e8 45 f3 ff ff       	call   101890 <gfx_init>
  10254b:	83 c4 10             	add    $0x10,%esp
  10254e:	85 c0                	test   %eax,%eax
  102550:	74 3e                	je     102590 <kernel_main+0x100>
  102552:	b8 70 00 00 00       	mov    $0x70,%eax
  102557:	e6 80                	out    %al,$0x80
  102559:	e8 92 f9 ff ff       	call   101ef0 <pic_init>
  10255e:	e8 8d fc ff ff       	call   1021f0 <idt_init>
  102563:	e8 f8 f9 ff ff       	call   101f60 <pit_init>
  102568:	b8 80 ff ff ff       	mov    $0xffffff80,%eax
  10256d:	e6 80                	out    %al,$0x80
  10256f:	83 ec 0c             	sub    $0xc,%esp
  102572:	68 64 6d 10 00       	push   $0x106d64
  102577:	e8 a4 e3 ff ff       	call   100920 <console_puts>
  10257c:	b8 90 ff ff ff       	mov    $0xffffff90,%eax
  102581:	e6 80                	out    %al,$0x80
  102583:	83 c4 14             	add    $0x14,%esp
  102586:	5b                   	pop    %ebx
  102587:	5e                   	pop    %esi
  102588:	e9 03 10 00 00       	jmp    103590 <shell_run>
  10258d:	8d 76 00             	lea    0x0(%esi),%esi
  102590:	83 ec 0c             	sub    $0xc,%esp
  102593:	68 00 6d 10 00       	push   $0x106d00
  102598:	e8 83 e3 ff ff       	call   100920 <console_puts>
  10259d:	c7 04 24 30 6d 10 00 	movl   $0x106d30,(%esp)
  1025a4:	e8 77 e3 ff ff       	call   100920 <console_puts>
  1025a9:	83 c4 10             	add    $0x10,%esp
  1025ac:	eb a4                	jmp    102552 <kernel_main+0xc2>
  1025ae:	66 90                	xchg   %ax,%ax
  1025b0:	66 90                	xchg   %ax,%ax
  1025b2:	66 90                	xchg   %ax,%ax
  1025b4:	66 90                	xchg   %ax,%ax
  1025b6:	66 90                	xchg   %ax,%ax
  1025b8:	66 90                	xchg   %ax,%ax
  1025ba:	66 90                	xchg   %ax,%ax
  1025bc:	66 90                	xchg   %ax,%ax
  1025be:	66 90                	xchg   %ax,%ax

001025c0 <perm_level_name>:
  1025c0:	8b 54 24 04          	mov    0x4(%esp),%edx
  1025c4:	b8 b4 62 10 00       	mov    $0x1062b4,%eax
  1025c9:	83 fa 04             	cmp    $0x4,%edx
  1025cc:	77 07                	ja     1025d5 <perm_level_name+0x15>
  1025ce:	8b 04 95 6c 7d 10 00 	mov    0x107d6c(,%edx,4),%eax
  1025d5:	c3                   	ret
  1025d6:	66 90                	xchg   %ax,%ax
  1025d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1025df:	00 

001025e0 <perm_level_has_gui_entry>:
  1025e0:	8b 44 24 04          	mov    0x4(%esp),%eax
  1025e4:	83 e8 01             	sub    $0x1,%eax
  1025e7:	83 f8 02             	cmp    $0x2,%eax
  1025ea:	0f 96 c0             	setbe  %al
  1025ed:	0f b6 c0             	movzbl %al,%eax
  1025f0:	c3                   	ret
  1025f1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  1025f8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1025ff:	00 

00102600 <perm_level_can_attempt_kernel_hotswap>:
  102600:	31 c0                	xor    %eax,%eax
  102602:	83 7c 24 04 04       	cmpl   $0x4,0x4(%esp)
  102607:	0f 94 c0             	sete   %al
  10260a:	c3                   	ret
  10260b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi

00102610 <perm_command_is_hidden_from_help>:
  102610:	57                   	push   %edi
  102611:	31 c0                	xor    %eax,%eax
  102613:	56                   	push   %esi
  102614:	53                   	push   %ebx
  102615:	8b 74 24 10          	mov    0x10(%esp),%esi
  102619:	85 f6                	test   %esi,%esi
  10261b:	74 48                	je     102665 <perm_command_is_hidden_from_help+0x55>
  10261d:	0f b6 3e             	movzbl (%esi),%edi
  102620:	89 f9                	mov    %edi,%ecx
  102622:	84 c9                	test   %cl,%cl
  102624:	74 3f                	je     102665 <perm_command_is_hidden_from_help+0x55>
  102626:	89 fa                	mov    %edi,%edx
  102628:	89 f1                	mov    %esi,%ecx
  10262a:	bb 75 00 00 00       	mov    $0x75,%ebx
  10262f:	b8 bc 62 10 00       	mov    $0x1062bc,%eax
  102634:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  102638:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10263f:	00 
  102640:	38 da                	cmp    %bl,%dl
  102642:	75 2c                	jne    102670 <perm_command_is_hidden_from_help+0x60>
  102644:	0f b6 51 01          	movzbl 0x1(%ecx),%edx
  102648:	83 c1 01             	add    $0x1,%ecx
  10264b:	84 d2                	test   %dl,%dl
  10264d:	74 61                	je     1026b0 <perm_command_is_hidden_from_help+0xa0>
  10264f:	83 c0 01             	add    $0x1,%eax
  102652:	0f b6 18             	movzbl (%eax),%ebx
  102655:	3d cc 62 10 00       	cmp    $0x1062cc,%eax
  10265a:	75 e4                	jne    102640 <perm_command_is_hidden_from_help+0x30>
  10265c:	b8 01 00 00 00       	mov    $0x1,%eax
  102661:	38 da                	cmp    %bl,%dl
  102663:	75 0b                	jne    102670 <perm_command_is_hidden_from_help+0x60>
  102665:	5b                   	pop    %ebx
  102666:	5e                   	pop    %esi
  102667:	5f                   	pop    %edi
  102668:	c3                   	ret
  102669:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  102670:	b8 cd 62 10 00       	mov    $0x1062cd,%eax
  102675:	ba 65 00 00 00       	mov    $0x65,%edx
  10267a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  102680:	89 f9                	mov    %edi,%ecx
  102682:	38 ca                	cmp    %cl,%dl
  102684:	75 3a                	jne    1026c0 <perm_command_is_hidden_from_help+0xb0>
  102686:	0f b6 7e 01          	movzbl 0x1(%esi),%edi
  10268a:	83 c6 01             	add    $0x1,%esi
  10268d:	89 fb                	mov    %edi,%ebx
  10268f:	84 db                	test   %bl,%bl
  102691:	74 35                	je     1026c8 <perm_command_is_hidden_from_help+0xb8>
  102693:	83 c0 01             	add    $0x1,%eax
  102696:	0f b6 10             	movzbl (%eax),%edx
  102699:	3d dd 62 10 00       	cmp    $0x1062dd,%eax
  10269e:	75 e0                	jne    102680 <perm_command_is_hidden_from_help+0x70>
  1026a0:	38 da                	cmp    %bl,%dl
  1026a2:	0f 94 c0             	sete   %al
  1026a5:	0f b6 c0             	movzbl %al,%eax
  1026a8:	eb bb                	jmp    102665 <perm_command_is_hidden_from_help+0x55>
  1026aa:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  1026b0:	0f b6 58 01          	movzbl 0x1(%eax),%ebx
  1026b4:	b8 01 00 00 00       	mov    $0x1,%eax
  1026b9:	38 da                	cmp    %bl,%dl
  1026bb:	74 a8                	je     102665 <perm_command_is_hidden_from_help+0x55>
  1026bd:	eb b1                	jmp    102670 <perm_command_is_hidden_from_help+0x60>
  1026bf:	90                   	nop
  1026c0:	31 c0                	xor    %eax,%eax
  1026c2:	eb a1                	jmp    102665 <perm_command_is_hidden_from_help+0x55>
  1026c4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  1026c8:	80 78 01 00          	cmpb   $0x0,0x1(%eax)
  1026cc:	0f 94 c0             	sete   %al
  1026cf:	0f b6 c0             	movzbl %al,%eax
  1026d2:	eb 91                	jmp    102665 <perm_command_is_hidden_from_help+0x55>
  1026d4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  1026d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1026df:	00 

001026e0 <perm_command_allowed>:
  1026e0:	57                   	push   %edi
  1026e1:	31 c0                	xor    %eax,%eax
  1026e3:	56                   	push   %esi
  1026e4:	53                   	push   %ebx
  1026e5:	8b 74 24 14          	mov    0x14(%esp),%esi
  1026e9:	85 f6                	test   %esi,%esi
  1026eb:	74 4c                	je     102739 <perm_command_allowed+0x59>
  1026ed:	0f b6 3e             	movzbl (%esi),%edi
  1026f0:	89 f9                	mov    %edi,%ecx
  1026f2:	84 c9                	test   %cl,%cl
  1026f4:	74 43                	je     102739 <perm_command_allowed+0x59>
  1026f6:	89 fa                	mov    %edi,%edx
  1026f8:	89 f1                	mov    %esi,%ecx
  1026fa:	bb 68 00 00 00       	mov    $0x68,%ebx
  1026ff:	b8 de 62 10 00       	mov    $0x1062de,%eax
  102704:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  102708:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10270f:	00 
  102710:	38 d3                	cmp    %dl,%bl
  102712:	75 2c                	jne    102740 <perm_command_allowed+0x60>
  102714:	0f b6 51 01          	movzbl 0x1(%ecx),%edx
  102718:	83 c1 01             	add    $0x1,%ecx
  10271b:	84 d2                	test   %dl,%dl
  10271d:	0f 84 95 00 00 00    	je     1027b8 <perm_command_allowed+0xd8>
  102723:	83 c0 01             	add    $0x1,%eax
  102726:	0f b6 18             	movzbl (%eax),%ebx
  102729:	3d e2 62 10 00       	cmp    $0x1062e2,%eax
  10272e:	75 e0                	jne    102710 <perm_command_allowed+0x30>
  102730:	b8 01 00 00 00       	mov    $0x1,%eax
  102735:	38 da                	cmp    %bl,%dl
  102737:	75 07                	jne    102740 <perm_command_allowed+0x60>
  102739:	5b                   	pop    %ebx
  10273a:	5e                   	pop    %esi
  10273b:	5f                   	pop    %edi
  10273c:	c3                   	ret
  10273d:	8d 76 00             	lea    0x0(%esi),%esi
  102740:	89 f1                	mov    %esi,%ecx
  102742:	89 fa                	mov    %edi,%edx
  102744:	bb 75 00 00 00       	mov    $0x75,%ebx
  102749:	b8 bc 62 10 00       	mov    $0x1062bc,%eax
  10274e:	66 90                	xchg   %ax,%ax
  102750:	38 da                	cmp    %bl,%dl
  102752:	75 21                	jne    102775 <perm_command_allowed+0x95>
  102754:	0f b6 51 01          	movzbl 0x1(%ecx),%edx
  102758:	83 c1 01             	add    $0x1,%ecx
  10275b:	84 d2                	test   %dl,%dl
  10275d:	74 71                	je     1027d0 <perm_command_allowed+0xf0>
  10275f:	83 c0 01             	add    $0x1,%eax
  102762:	0f b6 18             	movzbl (%eax),%ebx
  102765:	3d cc 62 10 00       	cmp    $0x1062cc,%eax
  10276a:	75 e4                	jne    102750 <perm_command_allowed+0x70>
  10276c:	b8 01 00 00 00       	mov    $0x1,%eax
  102771:	38 d3                	cmp    %dl,%bl
  102773:	74 c4                	je     102739 <perm_command_allowed+0x59>
  102775:	ba 65 00 00 00       	mov    $0x65,%edx
  10277a:	b8 cd 62 10 00       	mov    $0x1062cd,%eax
  10277f:	eb 21                	jmp    1027a2 <perm_command_allowed+0xc2>
  102781:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  102788:	89 f9                	mov    %edi,%ecx
  10278a:	38 d1                	cmp    %dl,%cl
  10278c:	75 48                	jne    1027d6 <perm_command_allowed+0xf6>
  10278e:	0f b6 7e 01          	movzbl 0x1(%esi),%edi
  102792:	83 c6 01             	add    $0x1,%esi
  102795:	89 fb                	mov    %edi,%ebx
  102797:	84 db                	test   %bl,%bl
  102799:	74 42                	je     1027dd <perm_command_allowed+0xfd>
  10279b:	0f b6 50 01          	movzbl 0x1(%eax),%edx
  10279f:	83 c0 01             	add    $0x1,%eax
  1027a2:	3d dd 62 10 00       	cmp    $0x1062dd,%eax
  1027a7:	75 df                	jne    102788 <perm_command_allowed+0xa8>
  1027a9:	89 f8                	mov    %edi,%eax
  1027ab:	38 d0                	cmp    %dl,%al
  1027ad:	0f 94 c0             	sete   %al
  1027b0:	0f b6 c0             	movzbl %al,%eax
  1027b3:	eb 84                	jmp    102739 <perm_command_allowed+0x59>
  1027b5:	8d 76 00             	lea    0x0(%esi),%esi
  1027b8:	0f b6 58 01          	movzbl 0x1(%eax),%ebx
  1027bc:	b8 01 00 00 00       	mov    $0x1,%eax
  1027c1:	38 da                	cmp    %bl,%dl
  1027c3:	0f 84 70 ff ff ff    	je     102739 <perm_command_allowed+0x59>
  1027c9:	e9 72 ff ff ff       	jmp    102740 <perm_command_allowed+0x60>
  1027ce:	66 90                	xchg   %ax,%ax
  1027d0:	0f b6 58 01          	movzbl 0x1(%eax),%ebx
  1027d4:	eb 96                	jmp    10276c <perm_command_allowed+0x8c>
  1027d6:	31 c0                	xor    %eax,%eax
  1027d8:	e9 5c ff ff ff       	jmp    102739 <perm_command_allowed+0x59>
  1027dd:	80 78 01 00          	cmpb   $0x0,0x1(%eax)
  1027e1:	0f 94 c0             	sete   %al
  1027e4:	0f b6 c0             	movzbl %al,%eax
  1027e7:	e9 4d ff ff ff       	jmp    102739 <perm_command_allowed+0x59>
  1027ec:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi

001027f0 <perm_default_capabilities>:
  1027f0:	8b 44 24 04          	mov    0x4(%esp),%eax
  1027f4:	31 d2                	xor    %edx,%edx
  1027f6:	83 e8 01             	sub    $0x1,%eax
  1027f9:	83 f8 03             	cmp    $0x3,%eax
  1027fc:	77 07                	ja     102805 <perm_default_capabilities+0x15>
  1027fe:	8b 14 85 5c 7d 10 00 	mov    0x107d5c(,%eax,4),%edx
  102805:	89 d0                	mov    %edx,%eax
  102807:	c3                   	ret
  102808:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10280f:	00 

00102810 <perm_hotswap_policy_text>:
  102810:	b8 9c 6d 10 00       	mov    $0x106d9c,%eax
  102815:	c3                   	ret
  102816:	66 90                	xchg   %ax,%ax
  102818:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10281f:	00 

00102820 <perm_get_level>:
  102820:	a1 18 c0 10 00       	mov    0x10c018,%eax
  102825:	c3                   	ret
  102826:	66 90                	xchg   %ax,%ax
  102828:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10282f:	00 

00102830 <perm_audit_log>:
  102830:	56                   	push   %esi
  102831:	8b 35 24 da 10 00    	mov    0x10da24,%esi
  102837:	53                   	push   %ebx
  102838:	8b 5c 24 0c          	mov    0xc(%esp),%ebx
  10283c:	8d 0c 76             	lea    (%esi,%esi,2),%ecx
  10283f:	0f b6 13             	movzbl (%ebx),%edx
  102842:	c1 e1 05             	shl    $0x5,%ecx
  102845:	81 c1 40 da 10 00    	add    $0x10da40,%ecx
  10284b:	84 d2                	test   %dl,%dl
  10284d:	74 26                	je     102875 <perm_audit_log+0x45>
  10284f:	31 c0                	xor    %eax,%eax
  102851:	eb 12                	jmp    102865 <perm_audit_log+0x35>
  102853:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  102858:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10285f:	00 
  102860:	83 f8 5f             	cmp    $0x5f,%eax
  102863:	74 40                	je     1028a5 <perm_audit_log+0x75>
  102865:	88 14 01             	mov    %dl,(%ecx,%eax,1)
  102868:	83 c0 01             	add    $0x1,%eax
  10286b:	0f b6 14 03          	movzbl (%ebx,%eax,1),%edx
  10286f:	84 d2                	test   %dl,%dl
  102871:	75 ed                	jne    102860 <perm_audit_log+0x30>
  102873:	01 c1                	add    %eax,%ecx
  102875:	8d 46 01             	lea    0x1(%esi),%eax
  102878:	c6 01 00             	movb   $0x0,(%ecx)
  10287b:	c1 f8 1f             	sar    $0x1f,%eax
  10287e:	c1 e8 1c             	shr    $0x1c,%eax
  102881:	8d 74 30 01          	lea    0x1(%eax,%esi,1),%esi
  102885:	83 e6 0f             	and    $0xf,%esi
  102888:	29 c6                	sub    %eax,%esi
  10288a:	a1 20 da 10 00       	mov    0x10da20,%eax
  10288f:	89 35 24 da 10 00    	mov    %esi,0x10da24
  102895:	83 f8 0f             	cmp    $0xf,%eax
  102898:	7f 08                	jg     1028a2 <perm_audit_log+0x72>
  10289a:	83 c0 01             	add    $0x1,%eax
  10289d:	a3 20 da 10 00       	mov    %eax,0x10da20
  1028a2:	5b                   	pop    %ebx
  1028a3:	5e                   	pop    %esi
  1028a4:	c3                   	ret
  1028a5:	83 c1 5f             	add    $0x5f,%ecx
  1028a8:	eb cb                	jmp    102875 <perm_audit_log+0x45>
  1028aa:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi

001028b0 <perm_set_level>:
  1028b0:	55                   	push   %ebp
  1028b1:	57                   	push   %edi
  1028b2:	56                   	push   %esi
  1028b3:	53                   	push   %ebx
  1028b4:	83 ec 64             	sub    $0x64,%esp
  1028b7:	8b 74 24 78          	mov    0x78(%esp),%esi
  1028bb:	83 fe 04             	cmp    $0x4,%esi
  1028be:	0f 87 62 01 00 00    	ja     102a26 <perm_set_level+0x176>
  1028c4:	8b 1d 18 c0 10 00    	mov    0x10c018,%ebx
  1028ca:	31 c0                	xor    %eax,%eax
  1028cc:	89 35 18 c0 10 00    	mov    %esi,0x10c018
  1028d2:	ba 5b 00 00 00       	mov    $0x5b,%edx
  1028d7:	eb 10                	jmp    1028e9 <perm_set_level+0x39>
  1028d9:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  1028e0:	83 f8 5f             	cmp    $0x5f,%eax
  1028e3:	0f 84 36 01 00 00    	je     102a1f <perm_set_level+0x16f>
  1028e9:	88 54 04 04          	mov    %dl,0x4(%esp,%eax,1)
  1028ed:	0f b6 90 e4 62 10 00 	movzbl 0x1062e4(%eax),%edx
  1028f4:	83 c0 01             	add    $0x1,%eax
  1028f7:	84 d2                	test   %dl,%dl
  1028f9:	75 e5                	jne    1028e0 <perm_set_level+0x30>
  1028fb:	83 f8 47             	cmp    $0x47,%eax
  1028fe:	0f 9e c1             	setle  %cl
  102901:	89 cf                	mov    %ecx,%edi
  102903:	83 fb 04             	cmp    $0x4,%ebx
  102906:	0f 87 04 01 00 00    	ja     102a10 <perm_set_level+0x160>
  10290c:	8b 1c 9d 6c 7d 10 00 	mov    0x107d6c(,%ebx,4),%ebx
  102913:	0f b6 13             	movzbl (%ebx),%edx
  102916:	84 d2                	test   %dl,%dl
  102918:	0f 95 c1             	setne  %cl
  10291b:	89 cd                	mov    %ecx,%ebp
  10291d:	21 ef                	and    %ebp,%edi
  10291f:	89 f9                	mov    %edi,%ecx
  102921:	84 c9                	test   %cl,%cl
  102923:	74 2f                	je     102954 <perm_set_level+0xa4>
  102925:	29 c3                	sub    %eax,%ebx
  102927:	eb 1c                	jmp    102945 <perm_set_level+0x95>
  102929:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  102930:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102937:	00 
  102938:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10293f:	00 
  102940:	83 f8 48             	cmp    $0x48,%eax
  102943:	74 0f                	je     102954 <perm_set_level+0xa4>
  102945:	83 c0 01             	add    $0x1,%eax
  102948:	88 54 04 03          	mov    %dl,0x3(%esp,%eax,1)
  10294c:	0f b6 14 03          	movzbl (%ebx,%eax,1),%edx
  102950:	84 d2                	test   %dl,%dl
  102952:	75 ec                	jne    102940 <perm_set_level+0x90>
  102954:	83 f8 47             	cmp    $0x47,%eax
  102957:	7f 57                	jg     1029b0 <perm_set_level+0x100>
  102959:	c6 44 24 03 20       	movb   $0x20,0x3(%esp)
  10295e:	31 d2                	xor    %edx,%edx
  102960:	eb 1e                	jmp    102980 <perm_set_level+0xd0>
  102962:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  102968:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10296f:	00 
  102970:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102977:	00 
  102978:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10297f:	00 
  102980:	0f b6 4c 24 03       	movzbl 0x3(%esp),%ecx
  102985:	83 c0 01             	add    $0x1,%eax
  102988:	0f b6 9a 87 66 10 00 	movzbl 0x106687(%edx),%ebx
  10298f:	83 f8 48             	cmp    $0x48,%eax
  102992:	88 4c 04 03          	mov    %cl,0x3(%esp,%eax,1)
  102996:	0f 95 c1             	setne  %cl
  102999:	83 fa 03             	cmp    $0x3,%edx
  10299c:	89 cd                	mov    %ecx,%ebp
  10299e:	0f 95 c1             	setne  %cl
  1029a1:	88 5c 24 03          	mov    %bl,0x3(%esp)
  1029a5:	83 c2 01             	add    $0x1,%edx
  1029a8:	89 cb                	mov    %ecx,%ebx
  1029aa:	89 e9                	mov    %ebp,%ecx
  1029ac:	84 d9                	test   %bl,%cl
  1029ae:	75 d0                	jne    102980 <perm_set_level+0xd0>
  1029b0:	8b 1c b5 6c 7d 10 00 	mov    0x107d6c(,%esi,4),%ebx
  1029b7:	0f b6 13             	movzbl (%ebx),%edx
  1029ba:	83 f8 5d             	cmp    $0x5d,%eax
  1029bd:	7f 35                	jg     1029f4 <perm_set_level+0x144>
  1029bf:	84 d2                	test   %dl,%dl
  1029c1:	74 31                	je     1029f4 <perm_set_level+0x144>
  1029c3:	29 c3                	sub    %eax,%ebx
  1029c5:	eb 1d                	jmp    1029e4 <perm_set_level+0x134>
  1029c7:	eb 17                	jmp    1029e0 <perm_set_level+0x130>
  1029c9:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  1029d0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1029d7:	00 
  1029d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1029df:	00 
  1029e0:	84 d2                	test   %dl,%dl
  1029e2:	74 10                	je     1029f4 <perm_set_level+0x144>
  1029e4:	83 c0 01             	add    $0x1,%eax
  1029e7:	88 54 04 03          	mov    %dl,0x3(%esp,%eax,1)
  1029eb:	0f b6 14 03          	movzbl (%ebx,%eax,1),%edx
  1029ef:	83 f8 5e             	cmp    $0x5e,%eax
  1029f2:	75 ec                	jne    1029e0 <perm_set_level+0x130>
  1029f4:	c6 44 04 04 00       	movb   $0x0,0x4(%esp,%eax,1)
  1029f9:	8d 44 24 04          	lea    0x4(%esp),%eax
  1029fd:	50                   	push   %eax
  1029fe:	e8 2d fe ff ff       	call   102830 <perm_audit_log>
  102a03:	58                   	pop    %eax
  102a04:	31 c0                	xor    %eax,%eax
  102a06:	83 c4 64             	add    $0x64,%esp
  102a09:	5b                   	pop    %ebx
  102a0a:	5e                   	pop    %esi
  102a0b:	5f                   	pop    %edi
  102a0c:	5d                   	pop    %ebp
  102a0d:	c3                   	ret
  102a0e:	66 90                	xchg   %ax,%ax
  102a10:	ba 55 00 00 00       	mov    $0x55,%edx
  102a15:	bb b4 62 10 00       	mov    $0x1062b4,%ebx
  102a1a:	e9 00 ff ff ff       	jmp    10291f <perm_set_level+0x6f>
  102a1f:	83 fb 04             	cmp    $0x4,%ebx
  102a22:	76 8c                	jbe    1029b0 <perm_set_level+0x100>
  102a24:	eb ce                	jmp    1029f4 <perm_set_level+0x144>
  102a26:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  102a2b:	eb d9                	jmp    102a06 <perm_set_level+0x156>
  102a2d:	8d 76 00             	lea    0x0(%esi),%esi

00102a30 <perm_has_cap>:
  102a30:	a1 18 c0 10 00       	mov    0x10c018,%eax
  102a35:	31 d2                	xor    %edx,%edx
  102a37:	83 e8 01             	sub    $0x1,%eax
  102a3a:	83 f8 03             	cmp    $0x3,%eax
  102a3d:	77 11                	ja     102a50 <perm_has_cap+0x20>
  102a3f:	8b 54 24 04          	mov    0x4(%esp),%edx
  102a43:	23 14 85 5c 7d 10 00 	and    0x107d5c(,%eax,4),%edx
  102a4a:	0f 95 c2             	setne  %dl
  102a4d:	0f b6 d2             	movzbl %dl,%edx
  102a50:	89 d0                	mov    %edx,%eax
  102a52:	c3                   	ret
  102a53:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  102a58:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102a5f:	00 

00102a60 <perm_unlock_superroot>:
  102a60:	53                   	push   %ebx
  102a61:	8b 5c 24 08          	mov    0x8(%esp),%ebx
  102a65:	85 db                	test   %ebx,%ebx
  102a67:	74 66                	je     102acf <perm_unlock_superroot+0x6f>
  102a69:	0f b6 13             	movzbl (%ebx),%edx
  102a6c:	84 d2                	test   %dl,%dl
  102a6e:	74 5f                	je     102acf <perm_unlock_superroot+0x6f>
  102a70:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  102a75:	8d 76 00             	lea    0x0(%esi),%esi
  102a78:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102a7f:	00 
  102a80:	31 d0                	xor    %edx,%eax
  102a82:	83 c3 01             	add    $0x1,%ebx
  102a85:	ba 08 00 00 00       	mov    $0x8,%edx
  102a8a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  102a90:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102a97:	00 
  102a98:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102a9f:	00 
  102aa0:	89 c1                	mov    %eax,%ecx
  102aa2:	83 e0 01             	and    $0x1,%eax
  102aa5:	f7 d8                	neg    %eax
  102aa7:	d1 e9                	shr    $1,%ecx
  102aa9:	25 20 83 b8 ed       	and    $0xedb88320,%eax
  102aae:	31 c8                	xor    %ecx,%eax
  102ab0:	83 ea 01             	sub    $0x1,%edx
  102ab3:	75 eb                	jne    102aa0 <perm_unlock_superroot+0x40>
  102ab5:	0f b6 13             	movzbl (%ebx),%edx
  102ab8:	84 d2                	test   %dl,%dl
  102aba:	75 c4                	jne    102a80 <perm_unlock_superroot+0x20>
  102abc:	3d 35 c9 3f 35       	cmp    $0x353fc935,%eax
  102ac1:	75 0c                	jne    102acf <perm_unlock_superroot+0x6f>
  102ac3:	6a 04                	push   $0x4
  102ac5:	e8 e6 fd ff ff       	call   1028b0 <perm_set_level>
  102aca:	58                   	pop    %eax
  102acb:	31 c0                	xor    %eax,%eax
  102acd:	5b                   	pop    %ebx
  102ace:	c3                   	ret
  102acf:	68 1c 6e 10 00       	push   $0x106e1c
  102ad4:	e8 57 fd ff ff       	call   102830 <perm_audit_log>
  102ad9:	5a                   	pop    %edx
  102ada:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  102adf:	5b                   	pop    %ebx
  102ae0:	c3                   	ret
  102ae1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  102ae8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102aef:	00 

00102af0 <perm_audit_dump>:
  102af0:	56                   	push   %esi
  102af1:	53                   	push   %ebx
  102af2:	83 ec 04             	sub    $0x4,%esp
  102af5:	a1 20 da 10 00       	mov    0x10da20,%eax
  102afa:	85 c0                	test   %eax,%eax
  102afc:	74 72                	je     102b70 <perm_audit_dump+0x80>
  102afe:	8b 1d 24 da 10 00    	mov    0x10da24,%ebx
  102b04:	83 f8 0f             	cmp    $0xf,%eax
  102b07:	7f 06                	jg     102b0f <perm_audit_dump+0x1f>
  102b09:	85 c0                	test   %eax,%eax
  102b0b:	7e 4f                	jle    102b5c <perm_audit_dump+0x6c>
  102b0d:	31 db                	xor    %ebx,%ebx
  102b0f:	31 f6                	xor    %esi,%esi
  102b11:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  102b18:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102b1f:	00 
  102b20:	8d 04 33             	lea    (%ebx,%esi,1),%eax
  102b23:	83 ec 0c             	sub    $0xc,%esp
  102b26:	83 c6 01             	add    $0x1,%esi
  102b29:	99                   	cltd
  102b2a:	c1 ea 1c             	shr    $0x1c,%edx
  102b2d:	01 d0                	add    %edx,%eax
  102b2f:	83 e0 0f             	and    $0xf,%eax
  102b32:	29 d0                	sub    %edx,%eax
  102b34:	8d 04 40             	lea    (%eax,%eax,2),%eax
  102b37:	c1 e0 05             	shl    $0x5,%eax
  102b3a:	05 40 da 10 00       	add    $0x10da40,%eax
  102b3f:	50                   	push   %eax
  102b40:	e8 db dd ff ff       	call   100920 <console_puts>
  102b45:	c7 04 24 4f 60 10 00 	movl   $0x10604f,(%esp)
  102b4c:	e8 cf dd ff ff       	call   100920 <console_puts>
  102b51:	83 c4 10             	add    $0x10,%esp
  102b54:	39 35 20 da 10 00    	cmp    %esi,0x10da20
  102b5a:	7f c4                	jg     102b20 <perm_audit_dump+0x30>
  102b5c:	83 c4 04             	add    $0x4,%esp
  102b5f:	5b                   	pop    %ebx
  102b60:	5e                   	pop    %esi
  102b61:	e9 8a dc ff ff       	jmp    1007f0 <console_flush>
  102b66:	66 90                	xchg   %ax,%ax
  102b68:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102b6f:	00 
  102b70:	83 ec 0c             	sub    $0xc,%esp
  102b73:	68 f1 62 10 00       	push   $0x1062f1
  102b78:	e8 a3 dd ff ff       	call   100920 <console_puts>
  102b7d:	83 c4 14             	add    $0x14,%esp
  102b80:	5b                   	pop    %ebx
  102b81:	5e                   	pop    %esi
  102b82:	c3                   	ret
  102b83:	66 90                	xchg   %ax,%ax
  102b85:	66 90                	xchg   %ax,%ax
  102b87:	66 90                	xchg   %ax,%ax
  102b89:	66 90                	xchg   %ax,%ax
  102b8b:	66 90                	xchg   %ax,%ax
  102b8d:	66 90                	xchg   %ax,%ax
  102b8f:	66 90                	xchg   %ax,%ax
  102b91:	66 90                	xchg   %ax,%ax
  102b93:	66 90                	xchg   %ax,%ax
  102b95:	66 90                	xchg   %ax,%ax
  102b97:	66 90                	xchg   %ax,%ax
  102b99:	66 90                	xchg   %ax,%ax
  102b9b:	66 90                	xchg   %ax,%ax
  102b9d:	66 90                	xchg   %ax,%ax
  102b9f:	66 90                	xchg   %ax,%ax
  102ba1:	66 90                	xchg   %ax,%ax
  102ba3:	66 90                	xchg   %ax,%ax
  102ba5:	66 90                	xchg   %ax,%ax
  102ba7:	66 90                	xchg   %ax,%ax
  102ba9:	66 90                	xchg   %ax,%ax
  102bab:	66 90                	xchg   %ax,%ax
  102bad:	66 90                	xchg   %ax,%ax
  102baf:	66 90                	xchg   %ax,%ax
  102bb1:	66 90                	xchg   %ax,%ax
  102bb3:	66 90                	xchg   %ax,%ax
  102bb5:	66 90                	xchg   %ax,%ax
  102bb7:	66 90                	xchg   %ax,%ax
  102bb9:	66 90                	xchg   %ax,%ax
  102bbb:	66 90                	xchg   %ax,%ax
  102bbd:	66 90                	xchg   %ax,%ax
  102bbf:	90                   	nop

00102bc0 <reserve_range>:
  102bc0:	55                   	push   %ebp
  102bc1:	89 c1                	mov    %eax,%ecx
  102bc3:	57                   	push   %edi
  102bc4:	0f ac d1 0c          	shrd   $0xc,%edx,%ecx
  102bc8:	56                   	push   %esi
  102bc9:	53                   	push   %ebx
  102bca:	83 ec 0c             	sub    $0xc,%esp
  102bcd:	8b 35 44 e0 10 00    	mov    0x10e044,%esi
  102bd3:	8b 44 24 20          	mov    0x20(%esp),%eax
  102bd7:	8b 54 24 24          	mov    0x24(%esp),%edx
  102bdb:	c6 44 24 07 00       	movb   $0x0,0x7(%esp)
  102be0:	05 ff 0f 00 00       	add    $0xfff,%eax
  102be5:	83 d2 00             	adc    $0x0,%edx
  102be8:	89 c5                	mov    %eax,%ebp
  102bea:	b8 00 00 10 00       	mov    $0x100000,%eax
  102bef:	0f ac d5 0c          	shrd   $0xc,%edx,%ebp
  102bf3:	39 c5                	cmp    %eax,%ebp
  102bf5:	0f 47 e8             	cmova  %eax,%ebp
  102bf8:	39 e9                	cmp    %ebp,%ecx
  102bfa:	73 40                	jae    102c3c <reserve_range+0x7c>
  102bfc:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  102c00:	89 ca                	mov    %ecx,%edx
  102c02:	bb 01 00 00 00       	mov    $0x1,%ebx
  102c07:	c1 ea 05             	shr    $0x5,%edx
  102c0a:	d3 e3                	shl    %cl,%ebx
  102c0c:	8b 04 95 60 e0 10 00 	mov    0x10e060(,%edx,4),%eax
  102c13:	85 d8                	test   %ebx,%eax
  102c15:	75 11                	jne    102c28 <reserve_range+0x68>
  102c17:	09 d8                	or     %ebx,%eax
  102c19:	c6 44 24 07 01       	movb   $0x1,0x7(%esp)
  102c1e:	83 c6 01             	add    $0x1,%esi
  102c21:	89 04 95 60 e0 10 00 	mov    %eax,0x10e060(,%edx,4)
  102c28:	83 c1 01             	add    $0x1,%ecx
  102c2b:	39 e9                	cmp    %ebp,%ecx
  102c2d:	75 d1                	jne    102c00 <reserve_range+0x40>
  102c2f:	80 7c 24 07 00       	cmpb   $0x0,0x7(%esp)
  102c34:	74 06                	je     102c3c <reserve_range+0x7c>
  102c36:	89 35 44 e0 10 00    	mov    %esi,0x10e044
  102c3c:	83 c4 0c             	add    $0xc,%esp
  102c3f:	5b                   	pop    %ebx
  102c40:	5e                   	pop    %esi
  102c41:	5f                   	pop    %edi
  102c42:	5d                   	pop    %ebp
  102c43:	c3                   	ret
  102c44:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  102c48:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102c4f:	00 

00102c50 <pmm_init>:
  102c50:	55                   	push   %ebp
  102c51:	57                   	push   %edi
  102c52:	56                   	push   %esi
  102c53:	53                   	push   %ebx
  102c54:	83 ec 1c             	sub    $0x1c,%esp
  102c57:	8b 44 24 30          	mov    0x30(%esp),%eax
  102c5b:	89 44 24 0c          	mov    %eax,0xc(%esp)
  102c5f:	31 c0                	xor    %eax,%eax
  102c61:	eb 1d                	jmp    102c80 <pmm_init+0x30>
  102c63:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  102c68:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102c6f:	00 
  102c70:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102c77:	00 
  102c78:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102c7f:	00 
  102c80:	c7 04 85 60 e0 10 00 	movl   $0x0,0x10e060(,%eax,4)
  102c87:	00 00 00 00 
  102c8b:	c7 04 85 64 e0 10 00 	movl   $0x0,0x10e064(,%eax,4)
  102c92:	00 00 00 00 
  102c96:	83 c0 02             	add    $0x2,%eax
  102c99:	3d 00 80 00 00       	cmp    $0x8000,%eax
  102c9e:	75 e0                	jne    102c80 <pmm_init+0x30>
  102ca0:	c7 05 44 e0 10 00 00 	movl   $0x0,0x10e044
  102ca7:	00 00 00 
  102caa:	8b 7c 24 0c          	mov    0xc(%esp),%edi
  102cae:	8b 47 08             	mov    0x8(%edi),%eax
  102cb1:	85 c0                	test   %eax,%eax
  102cb3:	0f 84 09 02 00 00    	je     102ec2 <pmm_init+0x272>
  102cb9:	c7 04 24 00 00 10 00 	movl   $0x100000,(%esp)
  102cc0:	8d 6f 08             	lea    0x8(%edi),%ebp
  102cc3:	c7 44 24 04 00 00 00 	movl   $0x0,0x4(%esp)
  102cca:	00 
  102ccb:	eb 22                	jmp    102cef <pmm_init+0x9f>
  102ccd:	8d 76 00             	lea    0x0(%esi),%esi
  102cd0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102cd7:	00 
  102cd8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102cdf:	00 
  102ce0:	8d 41 07             	lea    0x7(%ecx),%eax
  102ce3:	83 e0 f8             	and    $0xfffffff8,%eax
  102ce6:	01 c5                	add    %eax,%ebp
  102ce8:	8b 45 00             	mov    0x0(%ebp),%eax
  102ceb:	85 c0                	test   %eax,%eax
  102ced:	74 7f                	je     102d6e <pmm_init+0x11e>
  102cef:	8b 4d 04             	mov    0x4(%ebp),%ecx
  102cf2:	83 f8 06             	cmp    $0x6,%eax
  102cf5:	75 e9                	jne    102ce0 <pmm_init+0x90>
  102cf7:	8d 5d 10             	lea    0x10(%ebp),%ebx
  102cfa:	8d 44 0d 00          	lea    0x0(%ebp,%ecx,1),%eax
  102cfe:	39 c3                	cmp    %eax,%ebx
  102d00:	72 49                	jb     102d4b <pmm_init+0xfb>
  102d02:	eb dc                	jmp    102ce0 <pmm_init+0x90>
  102d04:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  102d08:	83 fa 00             	cmp    $0x0,%edx
  102d0b:	77 33                	ja     102d40 <pmm_init+0xf0>
  102d0d:	8b 04 24             	mov    (%esp),%eax
  102d10:	8b 54 24 04          	mov    0x4(%esp),%edx
  102d14:	39 f0                	cmp    %esi,%eax
  102d16:	89 d0                	mov    %edx,%eax
  102d18:	19 f8                	sbb    %edi,%eax
  102d1a:	73 24                	jae    102d40 <pmm_init+0xf0>
  102d1c:	b8 01 00 00 00       	mov    $0x1,%eax
  102d21:	31 d2                	xor    %edx,%edx
  102d23:	39 f2                	cmp    %esi,%edx
  102d25:	89 c2                	mov    %eax,%edx
  102d27:	19 fa                	sbb    %edi,%edx
  102d29:	ba 00 00 00 00       	mov    $0x0,%edx
  102d2e:	0f 43 d6             	cmovae %esi,%edx
  102d31:	0f 43 c7             	cmovae %edi,%eax
  102d34:	89 14 24             	mov    %edx,(%esp)
  102d37:	89 44 24 04          	mov    %eax,0x4(%esp)
  102d3b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  102d40:	03 5d 08             	add    0x8(%ebp),%ebx
  102d43:	8d 44 0d 00          	lea    0x0(%ebp,%ecx,1),%eax
  102d47:	39 c3                	cmp    %eax,%ebx
  102d49:	73 95                	jae    102ce0 <pmm_init+0x90>
  102d4b:	8b 03                	mov    (%ebx),%eax
  102d4d:	8b 53 04             	mov    0x4(%ebx),%edx
  102d50:	89 c6                	mov    %eax,%esi
  102d52:	89 d7                	mov    %edx,%edi
  102d54:	03 73 08             	add    0x8(%ebx),%esi
  102d57:	13 7b 0c             	adc    0xc(%ebx),%edi
  102d5a:	83 7b 10 01          	cmpl   $0x1,0x10(%ebx)
  102d5e:	74 a8                	je     102d08 <pmm_init+0xb8>
  102d60:	57                   	push   %edi
  102d61:	56                   	push   %esi
  102d62:	e8 59 fe ff ff       	call   102bc0 <reserve_range>
  102d67:	58                   	pop    %eax
  102d68:	8b 4d 04             	mov    0x4(%ebp),%ecx
  102d6b:	5a                   	pop    %edx
  102d6c:	eb d2                	jmp    102d40 <pmm_init+0xf0>
  102d6e:	8b 3c 24             	mov    (%esp),%edi
  102d71:	8b 6c 24 04          	mov    0x4(%esp),%ebp
  102d75:	a1 44 e0 10 00       	mov    0x10e044,%eax
  102d7a:	89 fa                	mov    %edi,%edx
  102d7c:	0f ac ea 0c          	shrd   $0xc,%ebp,%edx
  102d80:	89 15 48 e0 10 00    	mov    %edx,0x10e048
  102d86:	31 ff                	xor    %edi,%edi
  102d88:	31 c9                	xor    %ecx,%ecx
  102d8a:	eb 34                	jmp    102dc0 <pmm_init+0x170>
  102d8c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  102d90:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102d97:	00 
  102d98:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102d9f:	00 
  102da0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102da7:	00 
  102da8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102daf:	00 
  102db0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102db7:	00 
  102db8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102dbf:	00 
  102dc0:	89 cb                	mov    %ecx,%ebx
  102dc2:	bd 01 00 00 00       	mov    $0x1,%ebp
  102dc7:	c1 eb 05             	shr    $0x5,%ebx
  102dca:	d3 e5                	shl    %cl,%ebp
  102dcc:	8b 14 9d 60 e0 10 00 	mov    0x10e060(,%ebx,4),%edx
  102dd3:	85 ea                	test   %ebp,%edx
  102dd5:	75 11                	jne    102de8 <pmm_init+0x198>
  102dd7:	09 ea                	or     %ebp,%edx
  102dd9:	83 c0 01             	add    $0x1,%eax
  102ddc:	bf 01 00 00 00       	mov    $0x1,%edi
  102de1:	89 14 9d 60 e0 10 00 	mov    %edx,0x10e060(,%ebx,4)
  102de8:	83 c1 01             	add    $0x1,%ecx
  102deb:	81 f9 00 01 00 00    	cmp    $0x100,%ecx
  102df1:	75 cd                	jne    102dc0 <pmm_init+0x170>
  102df3:	89 fa                	mov    %edi,%edx
  102df5:	84 d2                	test   %dl,%dl
  102df7:	74 05                	je     102dfe <pmm_init+0x1ae>
  102df9:	a3 44 e0 10 00       	mov    %eax,0x10e044
  102dfe:	b9 00 50 15 00       	mov    $0x155000,%ecx
  102e03:	31 db                	xor    %ebx,%ebx
  102e05:	31 d2                	xor    %edx,%edx
  102e07:	b8 00 00 10 00       	mov    $0x100000,%eax
  102e0c:	53                   	push   %ebx
  102e0d:	31 db                	xor    %ebx,%ebx
  102e0f:	51                   	push   %ecx
  102e10:	e8 ab fd ff ff       	call   102bc0 <reserve_range>
  102e15:	8b 7c 24 14          	mov    0x14(%esp),%edi
  102e19:	31 d2                	xor    %edx,%edx
  102e1b:	89 f8                	mov    %edi,%eax
  102e1d:	89 f9                	mov    %edi,%ecx
  102e1f:	25 00 f0 ff ff       	and    $0xfffff000,%eax
  102e24:	81 c1 00 00 01 00    	add    $0x10000,%ecx
  102e2a:	83 d3 00             	adc    $0x0,%ebx
  102e2d:	53                   	push   %ebx
  102e2e:	51                   	push   %ecx
  102e2f:	e8 8c fd ff ff       	call   102bc0 <reserve_range>
  102e34:	b8 ff 5f 15 00       	mov    $0x155fff,%eax
  102e39:	ba 00 01 00 00       	mov    $0x100,%edx
  102e3e:	c7 04 24 24 63 10 00 	movl   $0x106324,(%esp)
  102e45:	c1 e8 0c             	shr    $0xc,%eax
  102e48:	39 d0                	cmp    %edx,%eax
  102e4a:	0f 42 c2             	cmovb  %edx,%eax
  102e4d:	a3 40 e0 10 00       	mov    %eax,0x10e040
  102e52:	e8 c9 da ff ff       	call   100920 <console_puts>
  102e57:	a1 48 e0 10 00       	mov    0x10e048,%eax
  102e5c:	c1 e0 02             	shl    $0x2,%eax
  102e5f:	c1 e8 0a             	shr    $0xa,%eax
  102e62:	89 04 24             	mov    %eax,(%esp)
  102e65:	e8 46 db ff ff       	call   1009b0 <console_put_dec>
  102e6a:	c7 04 24 33 63 10 00 	movl   $0x106333,(%esp)
  102e71:	e8 aa da ff ff       	call   100920 <console_puts>
  102e76:	a1 44 e0 10 00       	mov    0x10e044,%eax
  102e7b:	c1 e0 02             	shl    $0x2,%eax
  102e7e:	c1 e8 0a             	shr    $0xa,%eax
  102e81:	89 04 24             	mov    %eax,(%esp)
  102e84:	e8 27 db ff ff       	call   1009b0 <console_put_dec>
  102e89:	c7 04 24 42 63 10 00 	movl   $0x106342,(%esp)
  102e90:	e8 8b da ff ff       	call   100920 <console_puts>
  102e95:	a1 48 e0 10 00       	mov    0x10e048,%eax
  102e9a:	2b 05 44 e0 10 00    	sub    0x10e044,%eax
  102ea0:	c1 e0 02             	shl    $0x2,%eax
  102ea3:	c1 e8 0a             	shr    $0xa,%eax
  102ea6:	89 04 24             	mov    %eax,(%esp)
  102ea9:	e8 02 db ff ff       	call   1009b0 <console_put_dec>
  102eae:	c7 44 24 40 41 60 10 	movl   $0x106041,0x40(%esp)
  102eb5:	00 
  102eb6:	83 c4 2c             	add    $0x2c,%esp
  102eb9:	5b                   	pop    %ebx
  102eba:	5e                   	pop    %esi
  102ebb:	5f                   	pop    %edi
  102ebc:	5d                   	pop    %ebp
  102ebd:	e9 5e da ff ff       	jmp    100920 <console_puts>
  102ec2:	ba 00 01 00 00       	mov    $0x100,%edx
  102ec7:	e9 b4 fe ff ff       	jmp    102d80 <pmm_init+0x130>
  102ecc:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi

00102ed0 <pmm_alloc_page>:
  102ed0:	57                   	push   %edi
  102ed1:	8b 0d 40 e0 10 00    	mov    0x10e040,%ecx
  102ed7:	56                   	push   %esi
  102ed8:	8b 35 48 e0 10 00    	mov    0x10e048,%esi
  102ede:	53                   	push   %ebx
  102edf:	39 f1                	cmp    %esi,%ecx
  102ee1:	72 24                	jb     102f07 <pmm_alloc_page+0x37>
  102ee3:	eb 5b                	jmp    102f40 <pmm_alloc_page+0x70>
  102ee5:	eb 19                	jmp    102f00 <pmm_alloc_page+0x30>
  102ee7:	90                   	nop
  102ee8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102eef:	00 
  102ef0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102ef7:	00 
  102ef8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102eff:	00 
  102f00:	83 c1 01             	add    $0x1,%ecx
  102f03:	39 f1                	cmp    %esi,%ecx
  102f05:	74 39                	je     102f40 <pmm_alloc_page+0x70>
  102f07:	89 ca                	mov    %ecx,%edx
  102f09:	bb 01 00 00 00       	mov    $0x1,%ebx
  102f0e:	c1 ea 05             	shr    $0x5,%edx
  102f11:	d3 e3                	shl    %cl,%ebx
  102f13:	8b 04 95 60 e0 10 00 	mov    0x10e060(,%edx,4),%eax
  102f1a:	85 d8                	test   %ebx,%eax
  102f1c:	75 e2                	jne    102f00 <pmm_alloc_page+0x30>
  102f1e:	09 d8                	or     %ebx,%eax
  102f20:	83 05 44 e0 10 00 01 	addl   $0x1,0x10e044
  102f27:	89 04 95 60 e0 10 00 	mov    %eax,0x10e060(,%edx,4)
  102f2e:	89 c8                	mov    %ecx,%eax
  102f30:	5b                   	pop    %ebx
  102f31:	c1 e0 0c             	shl    $0xc,%eax
  102f34:	5e                   	pop    %esi
  102f35:	5f                   	pop    %edi
  102f36:	c3                   	ret
  102f37:	90                   	nop
  102f38:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102f3f:	00 
  102f40:	5b                   	pop    %ebx
  102f41:	31 c0                	xor    %eax,%eax
  102f43:	5e                   	pop    %esi
  102f44:	5f                   	pop    %edi
  102f45:	c3                   	ret
  102f46:	66 90                	xchg   %ax,%ax
  102f48:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  102f4f:	00 

00102f50 <pmm_free_page>:
  102f50:	53                   	push   %ebx
  102f51:	8b 44 24 08          	mov    0x8(%esp),%eax
  102f55:	89 c1                	mov    %eax,%ecx
  102f57:	c1 e9 0c             	shr    $0xc,%ecx
  102f5a:	3b 0d 40 e0 10 00    	cmp    0x10e040,%ecx
  102f60:	72 1f                	jb     102f81 <pmm_free_page+0x31>
  102f62:	3b 0d 48 e0 10 00    	cmp    0x10e048,%ecx
  102f68:	73 17                	jae    102f81 <pmm_free_page+0x31>
  102f6a:	c1 e8 11             	shr    $0x11,%eax
  102f6d:	8b 1c 85 60 e0 10 00 	mov    0x10e060(,%eax,4),%ebx
  102f74:	89 c2                	mov    %eax,%edx
  102f76:	b8 01 00 00 00       	mov    $0x1,%eax
  102f7b:	d3 e0                	shl    %cl,%eax
  102f7d:	85 c3                	test   %eax,%ebx
  102f7f:	75 07                	jne    102f88 <pmm_free_page+0x38>
  102f81:	5b                   	pop    %ebx
  102f82:	c3                   	ret
  102f83:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  102f88:	f7 d0                	not    %eax
  102f8a:	83 2d 44 e0 10 00 01 	subl   $0x1,0x10e044
  102f91:	21 d8                	and    %ebx,%eax
  102f93:	89 04 95 60 e0 10 00 	mov    %eax,0x10e060(,%edx,4)
  102f9a:	5b                   	pop    %ebx
  102f9b:	c3                   	ret
  102f9c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi

00102fa0 <pmm_get_free_memory>:
  102fa0:	a1 48 e0 10 00       	mov    0x10e048,%eax
  102fa5:	2b 05 44 e0 10 00    	sub    0x10e044,%eax
  102fab:	c1 e0 02             	shl    $0x2,%eax
  102fae:	c3                   	ret
  102faf:	90                   	nop

00102fb0 <pmm_get_total_memory>:
  102fb0:	a1 48 e0 10 00       	mov    0x10e048,%eax
  102fb5:	c1 e0 02             	shl    $0x2,%eax
  102fb8:	c3                   	ret
  102fb9:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi

00102fc0 <pmm_get_used_pages>:
  102fc0:	a1 44 e0 10 00       	mov    0x10e044,%eax
  102fc5:	c3                   	ret
  102fc6:	66 90                	xchg   %ax,%ax
  102fc8:	66 90                	xchg   %ax,%ax
  102fca:	66 90                	xchg   %ax,%ax
  102fcc:	66 90                	xchg   %ax,%ax
  102fce:	66 90                	xchg   %ax,%ax
  102fd0:	66 90                	xchg   %ax,%ax
  102fd2:	66 90                	xchg   %ax,%ax
  102fd4:	66 90                	xchg   %ax,%ax
  102fd6:	66 90                	xchg   %ax,%ax
  102fd8:	66 90                	xchg   %ax,%ax
  102fda:	66 90                	xchg   %ax,%ax
  102fdc:	66 90                	xchg   %ax,%ax
  102fde:	66 90                	xchg   %ax,%ax
  102fe0:	66 90                	xchg   %ax,%ax
  102fe2:	66 90                	xchg   %ax,%ax
  102fe4:	66 90                	xchg   %ax,%ax
  102fe6:	66 90                	xchg   %ax,%ax
  102fe8:	66 90                	xchg   %ax,%ax
  102fea:	66 90                	xchg   %ax,%ax
  102fec:	66 90                	xchg   %ax,%ax
  102fee:	66 90                	xchg   %ax,%ax
  102ff0:	66 90                	xchg   %ax,%ax
  102ff2:	66 90                	xchg   %ax,%ax
  102ff4:	66 90                	xchg   %ax,%ax
  102ff6:	66 90                	xchg   %ax,%ax
  102ff8:	66 90                	xchg   %ax,%ax
  102ffa:	66 90                	xchg   %ax,%ax
  102ffc:	66 90                	xchg   %ax,%ax
  102ffe:	66 90                	xchg   %ax,%ax

00103000 <proc_spawn_user>:
  103000:	57                   	push   %edi
  103001:	56                   	push   %esi
  103002:	53                   	push   %ebx
  103003:	8b 74 24 10          	mov    0x10(%esp),%esi
  103007:	85 f6                	test   %esi,%esi
  103009:	0f 84 f1 00 00 00    	je     103100 <proc_spawn_user+0x100>
  10300f:	80 3e 00             	cmpb   $0x0,(%esi)
  103012:	b8 4d 63 10 00       	mov    $0x10634d,%eax
  103017:	0f 44 f0             	cmove  %eax,%esi
  10301a:	31 db                	xor    %ebx,%ebx
  10301c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  103020:	89 d9                	mov    %ebx,%ecx
  103022:	c1 e1 05             	shl    $0x5,%ecx
  103025:	8b b9 a4 e0 12 00    	mov    0x12e0a4(%ecx),%edi
  10302b:	85 ff                	test   %edi,%edi
  10302d:	74 29                	je     103058 <proc_spawn_user+0x58>
  10302f:	83 c3 01             	add    $0x1,%ebx
  103032:	83 fb 08             	cmp    $0x8,%ebx
  103035:	75 e9                	jne    103020 <proc_spawn_user+0x20>
  103037:	83 ec 0c             	sub    $0xc,%esp
  10303a:	68 53 63 10 00       	push   $0x106353
  10303f:	e8 dc d8 ff ff       	call   100920 <console_puts>
  103044:	83 c4 10             	add    $0x10,%esp
  103047:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  10304c:	e9 97 00 00 00       	jmp    1030e8 <proc_spawn_user+0xe8>
  103051:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  103058:	a1 20 c0 10 00       	mov    0x10c020,%eax
  10305d:	8d 50 01             	lea    0x1(%eax),%edx
  103060:	89 81 a0 e0 12 00    	mov    %eax,0x12e0a0(%ecx)
  103066:	31 c0                	xor    %eax,%eax
  103068:	89 15 20 c0 10 00    	mov    %edx,0x10c020
  10306e:	0f b6 16             	movzbl (%esi),%edx
  103071:	84 d2                	test   %dl,%dl
  103073:	74 22                	je     103097 <proc_spawn_user+0x97>
  103075:	8d 76 00             	lea    0x0(%esi),%esi
  103078:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10307f:	00 
  103080:	88 94 01 a8 e0 12 00 	mov    %dl,0x12e0a8(%ecx,%eax,1)
  103087:	83 c0 01             	add    $0x1,%eax
  10308a:	0f b6 14 06          	movzbl (%esi,%eax,1),%edx
  10308e:	84 d2                	test   %dl,%dl
  103090:	74 05                	je     103097 <proc_spawn_user+0x97>
  103092:	83 f8 0f             	cmp    $0xf,%eax
  103095:	75 e9                	jne    103080 <proc_spawn_user+0x80>
  103097:	89 da                	mov    %ebx,%edx
  103099:	83 ec 0c             	sub    $0xc,%esp
  10309c:	89 1d 1c c0 10 00    	mov    %ebx,0x10c01c
  1030a2:	c1 e2 05             	shl    $0x5,%edx
  1030a5:	c6 84 10 a8 e0 12 00 	movb   $0x0,0x12e0a8(%eax,%edx,1)
  1030ac:	00 
  1030ad:	c7 82 b8 e0 12 00 00 	movl   $0x400000,0x12e0b8(%edx)
  1030b4:	00 40 00 
  1030b7:	c7 82 bc e0 12 00 00 	movl   $0x0,0x12e0bc(%edx)
  1030be:	00 00 00 
  1030c1:	56                   	push   %esi
  1030c2:	e8 39 1a 00 00       	call   104b00 <user_start>
  1030c7:	83 c4 10             	add    $0x10,%esp
  1030ca:	85 c0                	test   %eax,%eax
  1030cc:	74 22                	je     1030f0 <proc_spawn_user+0xf0>
  1030ce:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  1030d3:	c1 e3 05             	shl    $0x5,%ebx
  1030d6:	89 bb a4 e0 12 00    	mov    %edi,0x12e0a4(%ebx)
  1030dc:	89 83 bc e0 12 00    	mov    %eax,0x12e0bc(%ebx)
  1030e2:	8b 83 a0 e0 12 00    	mov    0x12e0a0(%ebx),%eax
  1030e8:	5b                   	pop    %ebx
  1030e9:	5e                   	pop    %esi
  1030ea:	5f                   	pop    %edi
  1030eb:	c3                   	ret
  1030ec:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  1030f0:	bf 03 00 00 00       	mov    $0x3,%edi
  1030f5:	eb dc                	jmp    1030d3 <proc_spawn_user+0xd3>
  1030f7:	90                   	nop
  1030f8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1030ff:	00 
  103100:	be 4d 63 10 00       	mov    $0x10634d,%esi
  103105:	e9 10 ff ff ff       	jmp    10301a <proc_spawn_user+0x1a>
  10310a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi

00103110 <proc_list>:
  103110:	53                   	push   %ebx
  103111:	31 c0                	xor    %eax,%eax
  103113:	bb a8 e0 12 00       	mov    $0x12e0a8,%ebx
  103118:	83 ec 08             	sub    $0x8,%esp
  10311b:	eb 5e                	jmp    10317b <proc_list+0x6b>
  10311d:	8d 76 00             	lea    0x0(%esi),%esi
  103120:	83 f8 01             	cmp    $0x1,%eax
  103123:	0f 85 c7 00 00 00    	jne    1031f0 <proc_list+0xe0>
  103129:	83 ec 0c             	sub    $0xc,%esp
  10312c:	68 6e 63 10 00       	push   $0x10636e
  103131:	e8 ea d7 ff ff       	call   100920 <console_puts>
  103136:	83 c4 10             	add    $0x10,%esp
  103139:	83 ec 0c             	sub    $0xc,%esp
  10313c:	68 38 61 10 00       	push   $0x106138
  103141:	e8 da d7 ff ff       	call   100920 <console_puts>
  103146:	89 1c 24             	mov    %ebx,(%esp)
  103149:	e8 d2 d7 ff ff       	call   100920 <console_puts>
  10314e:	83 c4 10             	add    $0x10,%esp
  103151:	83 7b fc 03          	cmpl   $0x3,-0x4(%ebx)
  103155:	0f 84 ad 00 00 00    	je     103208 <proc_list+0xf8>
  10315b:	83 ec 0c             	sub    $0xc,%esp
  10315e:	68 4f 60 10 00       	push   $0x10604f
  103163:	e8 b8 d7 ff ff       	call   100920 <console_puts>
  103168:	83 c4 10             	add    $0x10,%esp
  10316b:	b8 01 00 00 00       	mov    $0x1,%eax
  103170:	83 c3 20             	add    $0x20,%ebx
  103173:	81 fb a8 e1 12 00    	cmp    $0x12e1a8,%ebx
  103179:	74 4d                	je     1031c8 <proc_list+0xb8>
  10317b:	8b 53 fc             	mov    -0x4(%ebx),%edx
  10317e:	85 d2                	test   %edx,%edx
  103180:	74 ee                	je     103170 <proc_list+0x60>
  103182:	83 ec 0c             	sub    $0xc,%esp
  103185:	ff 73 f8             	push   -0x8(%ebx)
  103188:	e8 23 d8 ff ff       	call   1009b0 <console_put_dec>
  10318d:	c7 04 24 38 61 10 00 	movl   $0x106138,(%esp)
  103194:	e8 87 d7 ff ff       	call   100920 <console_puts>
  103199:	8b 43 fc             	mov    -0x4(%ebx),%eax
  10319c:	83 c4 10             	add    $0x10,%esp
  10319f:	83 f8 02             	cmp    $0x2,%eax
  1031a2:	74 34                	je     1031d8 <proc_list+0xc8>
  1031a4:	83 f8 03             	cmp    $0x3,%eax
  1031a7:	0f 85 73 ff ff ff    	jne    103120 <proc_list+0x10>
  1031ad:	83 ec 0c             	sub    $0xc,%esp
  1031b0:	68 80 63 10 00       	push   $0x106380
  1031b5:	e8 66 d7 ff ff       	call   100920 <console_puts>
  1031ba:	83 c4 10             	add    $0x10,%esp
  1031bd:	e9 77 ff ff ff       	jmp    103139 <proc_list+0x29>
  1031c2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  1031c8:	85 c0                	test   %eax,%eax
  1031ca:	74 64                	je     103230 <proc_list+0x120>
  1031cc:	83 c4 08             	add    $0x8,%esp
  1031cf:	5b                   	pop    %ebx
  1031d0:	c3                   	ret
  1031d1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  1031d8:	83 ec 0c             	sub    $0xc,%esp
  1031db:	68 77 63 10 00       	push   $0x106377
  1031e0:	e8 3b d7 ff ff       	call   100920 <console_puts>
  1031e5:	83 c4 10             	add    $0x10,%esp
  1031e8:	e9 4c ff ff ff       	jmp    103139 <proc_list+0x29>
  1031ed:	8d 76 00             	lea    0x0(%esi),%esi
  1031f0:	83 ec 0c             	sub    $0xc,%esp
  1031f3:	68 89 63 10 00       	push   $0x106389
  1031f8:	e8 23 d7 ff ff       	call   100920 <console_puts>
  1031fd:	83 c4 10             	add    $0x10,%esp
  103200:	e9 34 ff ff ff       	jmp    103139 <proc_list+0x29>
  103205:	8d 76 00             	lea    0x0(%esi),%esi
  103208:	83 ec 0c             	sub    $0xc,%esp
  10320b:	68 92 63 10 00       	push   $0x106392
  103210:	e8 0b d7 ff ff       	call   100920 <console_puts>
  103215:	58                   	pop    %eax
  103216:	ff 73 14             	push   0x14(%ebx)
  103219:	e8 92 d7 ff ff       	call   1009b0 <console_put_dec>
  10321e:	83 c4 10             	add    $0x10,%esp
  103221:	e9 35 ff ff ff       	jmp    10315b <proc_list+0x4b>
  103226:	66 90                	xchg   %ax,%ax
  103228:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10322f:	00 
  103230:	83 ec 0c             	sub    $0xc,%esp
  103233:	68 9a 63 10 00       	push   $0x10639a
  103238:	e8 e3 d6 ff ff       	call   100920 <console_puts>
  10323d:	83 c4 10             	add    $0x10,%esp
  103240:	83 c4 08             	add    $0x8,%esp
  103243:	5b                   	pop    %ebx
  103244:	c3                   	ret
  103245:	8d 76 00             	lea    0x0(%esi),%esi
  103248:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10324f:	00 

00103250 <proc_current>:
  103250:	8b 15 1c c0 10 00    	mov    0x10c01c,%edx
  103256:	89 d0                	mov    %edx,%eax
  103258:	c1 e0 05             	shl    $0x5,%eax
  10325b:	05 a0 e0 12 00       	add    $0x12e0a0,%eax
  103260:	85 d2                	test   %edx,%edx
  103262:	ba 00 00 00 00       	mov    $0x0,%edx
  103267:	0f 48 c2             	cmovs  %edx,%eax
  10326a:	c3                   	ret
  10326b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi

00103270 <proc_schedule_tick>:
  103270:	c3                   	ret
  103271:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  103278:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10327f:	00 

00103280 <task_yield>:
  103280:	56                   	push   %esi
  103281:	53                   	push   %ebx
  103282:	83 ec 04             	sub    $0x4,%esp
  103285:	8b 35 60 e0 12 00    	mov    0x12e060,%esi
  10328b:	8d 56 01             	lea    0x1(%esi),%edx
  10328e:	8d 5e 09             	lea    0x9(%esi),%ebx
  103291:	eb 2d                	jmp    1032c0 <task_yield+0x40>
  103293:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  103298:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10329f:	00 
  1032a0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1032a7:	00 
  1032a8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1032af:	00 
  1032b0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1032b7:	00 
  1032b8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1032bf:	00 
  1032c0:	89 d1                	mov    %edx,%ecx
  1032c2:	c1 f9 1f             	sar    $0x1f,%ecx
  1032c5:	c1 e9 1d             	shr    $0x1d,%ecx
  1032c8:	8d 04 0a             	lea    (%edx,%ecx,1),%eax
  1032cb:	83 e0 07             	and    $0x7,%eax
  1032ce:	29 c8                	sub    %ecx,%eax
  1032d0:	8b 0c 85 80 e0 12 00 	mov    0x12e080(,%eax,4),%ecx
  1032d7:	85 c9                	test   %ecx,%ecx
  1032d9:	75 15                	jne    1032f0 <task_yield+0x70>
  1032db:	83 c2 01             	add    $0x1,%edx
  1032de:	39 da                	cmp    %ebx,%edx
  1032e0:	75 de                	jne    1032c0 <task_yield+0x40>
  1032e2:	83 c4 04             	add    $0x4,%esp
  1032e5:	5b                   	pop    %ebx
  1032e6:	5e                   	pop    %esi
  1032e7:	c3                   	ret
  1032e8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1032ef:	00 
  1032f0:	85 c0                	test   %eax,%eax
  1032f2:	78 ee                	js     1032e2 <task_yield+0x62>
  1032f4:	39 c6                	cmp    %eax,%esi
  1032f6:	74 ea                	je     1032e2 <task_yield+0x62>
  1032f8:	83 ec 08             	sub    $0x8,%esp
  1032fb:	a3 60 e0 12 00       	mov    %eax,0x12e060
  103300:	ff 34 85 80 e0 12 00 	push   0x12e080(,%eax,4)
  103307:	8d 04 b5 80 e0 12 00 	lea    0x12e080(,%esi,4),%eax
  10330e:	50                   	push   %eax
  10330f:	e8 dc ce ff ff       	call   1001f0 <switch_to>
  103314:	83 c4 10             	add    $0x10,%esp
  103317:	83 c4 04             	add    $0x4,%esp
  10331a:	5b                   	pop    %ebx
  10331b:	5e                   	pop    %esi
  10331c:	c3                   	ret
  10331d:	66 90                	xchg   %ax,%ax
  10331f:	90                   	nop

00103320 <streq>:
  103320:	53                   	push   %ebx
  103321:	0f b6 08             	movzbl (%eax),%ecx
  103324:	84 c9                	test   %cl,%cl
  103326:	75 1a                	jne    103342 <streq+0x22>
  103328:	eb 43                	jmp    10336d <streq+0x4d>
  10332a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  103330:	38 cb                	cmp    %cl,%bl
  103332:	75 24                	jne    103358 <streq+0x38>
  103334:	0f b6 48 01          	movzbl 0x1(%eax),%ecx
  103338:	83 c0 01             	add    $0x1,%eax
  10333b:	84 c9                	test   %cl,%cl
  10333d:	74 21                	je     103360 <streq+0x40>
  10333f:	83 c2 01             	add    $0x1,%edx
  103342:	0f b6 1a             	movzbl (%edx),%ebx
  103345:	84 db                	test   %bl,%bl
  103347:	75 e7                	jne    103330 <streq+0x10>
  103349:	31 c0                	xor    %eax,%eax
  10334b:	38 d9                	cmp    %bl,%cl
  10334d:	0f 94 c0             	sete   %al
  103350:	5b                   	pop    %ebx
  103351:	c3                   	ret
  103352:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  103358:	31 c0                	xor    %eax,%eax
  10335a:	5b                   	pop    %ebx
  10335b:	c3                   	ret
  10335c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  103360:	0f b6 5a 01          	movzbl 0x1(%edx),%ebx
  103364:	31 c0                	xor    %eax,%eax
  103366:	38 d9                	cmp    %bl,%cl
  103368:	0f 94 c0             	sete   %al
  10336b:	eb e3                	jmp    103350 <streq+0x30>
  10336d:	0f b6 1a             	movzbl (%edx),%ebx
  103370:	eb d7                	jmp    103349 <streq+0x29>
  103372:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  103378:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10337f:	00 

00103380 <audit_denied>:
  103380:	56                   	push   %esi
  103381:	89 d6                	mov    %edx,%esi
  103383:	31 d2                	xor    %edx,%edx
  103385:	53                   	push   %ebx
  103386:	89 c3                	mov    %eax,%ebx
  103388:	b8 5b 00 00 00       	mov    $0x5b,%eax
  10338d:	83 ec 64             	sub    $0x64,%esp
  103390:	eb 17                	jmp    1033a9 <audit_denied+0x29>
  103392:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  103398:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10339f:	00 
  1033a0:	83 fa 5a             	cmp    $0x5a,%edx
  1033a3:	0f 84 07 01 00 00    	je     1034b0 <audit_denied+0x130>
  1033a9:	83 c2 01             	add    $0x1,%edx
  1033ac:	88 44 14 ff          	mov    %al,-0x1(%esp,%edx,1)
  1033b0:	0f b6 82 af 63 10 00 	movzbl 0x1063af(%edx),%eax
  1033b7:	84 c0                	test   %al,%al
  1033b9:	75 e5                	jne    1033a0 <audit_denied+0x20>
  1033bb:	0f b6 0b             	movzbl (%ebx),%ecx
  1033be:	84 c9                	test   %cl,%cl
  1033c0:	74 3e                	je     103400 <audit_denied+0x80>
  1033c2:	89 d8                	mov    %ebx,%eax
  1033c4:	29 d0                	sub    %edx,%eax
  1033c6:	eb 27                	jmp    1033ef <audit_denied+0x6f>
  1033c8:	eb 16                	jmp    1033e0 <audit_denied+0x60>
  1033ca:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  1033d0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1033d7:	00 
  1033d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1033df:	00 
  1033e0:	83 c2 01             	add    $0x1,%edx
  1033e3:	88 4c 14 ff          	mov    %cl,-0x1(%esp,%edx,1)
  1033e7:	0f b6 0c 10          	movzbl (%eax,%edx,1),%ecx
  1033eb:	84 c9                	test   %cl,%cl
  1033ed:	74 11                	je     103400 <audit_denied+0x80>
  1033ef:	83 fa 5a             	cmp    $0x5a,%edx
  1033f2:	75 ec                	jne    1033e0 <audit_denied+0x60>
  1033f4:	bb 5a 00 00 00       	mov    $0x5a,%ebx
  1033f9:	eb 11                	jmp    10340c <audit_denied+0x8c>
  1033fb:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  103400:	83 fa 5a             	cmp    $0x5a,%edx
  103403:	74 ef                	je     1033f4 <audit_denied+0x74>
  103405:	c6 04 14 20          	movb   $0x20,(%esp,%edx,1)
  103409:	8d 5a 01             	lea    0x1(%edx),%ebx
  10340c:	0f b6 06             	movzbl (%esi),%eax
  10340f:	29 de                	sub    %ebx,%esi
  103411:	89 f2                	mov    %esi,%edx
  103413:	84 c0                	test   %al,%al
  103415:	75 18                	jne    10342f <audit_denied+0xaf>
  103417:	eb 1b                	jmp    103434 <audit_denied+0xb4>
  103419:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  103420:	83 c3 01             	add    $0x1,%ebx
  103423:	88 44 1c ff          	mov    %al,-0x1(%esp,%ebx,1)
  103427:	0f b6 04 1a          	movzbl (%edx,%ebx,1),%eax
  10342b:	84 c0                	test   %al,%al
  10342d:	74 05                	je     103434 <audit_denied+0xb4>
  10342f:	83 fb 5a             	cmp    $0x5a,%ebx
  103432:	75 ec                	jne    103420 <audit_denied+0xa0>
  103434:	b8 aa 63 10 00       	mov    $0x1063aa,%eax
  103439:	ba 20 00 00 00       	mov    $0x20,%edx
  10343e:	83 fb 5a             	cmp    $0x5a,%ebx
  103441:	74 14                	je     103457 <audit_denied+0xd7>
  103443:	83 c0 01             	add    $0x1,%eax
  103446:	83 c3 01             	add    $0x1,%ebx
  103449:	88 54 1c ff          	mov    %dl,-0x1(%esp,%ebx,1)
  10344d:	0f b6 10             	movzbl (%eax),%edx
  103450:	3d ae 63 10 00       	cmp    $0x1063ae,%eax
  103455:	75 e7                	jne    10343e <audit_denied+0xbe>
  103457:	e8 c4 f3 ff ff       	call   102820 <perm_get_level>
  10345c:	83 ec 0c             	sub    $0xc,%esp
  10345f:	50                   	push   %eax
  103460:	e8 5b f1 ff ff       	call   1025c0 <perm_level_name>
  103465:	83 c4 10             	add    $0x10,%esp
  103468:	0f b6 10             	movzbl (%eax),%edx
  10346b:	29 d8                	sub    %ebx,%eax
  10346d:	84 d2                	test   %dl,%dl
  10346f:	75 1e                	jne    10348f <audit_denied+0x10f>
  103471:	eb 21                	jmp    103494 <audit_denied+0x114>
  103473:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  103478:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10347f:	00 
  103480:	83 c3 01             	add    $0x1,%ebx
  103483:	88 54 1c ff          	mov    %dl,-0x1(%esp,%ebx,1)
  103487:	0f b6 14 18          	movzbl (%eax,%ebx,1),%edx
  10348b:	84 d2                	test   %dl,%dl
  10348d:	74 05                	je     103494 <audit_denied+0x114>
  10348f:	83 fb 5a             	cmp    $0x5a,%ebx
  103492:	75 ec                	jne    103480 <audit_denied+0x100>
  103494:	c6 04 1c 00          	movb   $0x0,(%esp,%ebx,1)
  103498:	83 ec 0c             	sub    $0xc,%esp
  10349b:	8d 44 24 0c          	lea    0xc(%esp),%eax
  10349f:	50                   	push   %eax
  1034a0:	e8 8b f3 ff ff       	call   102830 <perm_audit_log>
  1034a5:	83 c4 74             	add    $0x74,%esp
  1034a8:	5b                   	pop    %ebx
  1034a9:	5e                   	pop    %esi
  1034aa:	c3                   	ret
  1034ab:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  1034b0:	0f b6 0b             	movzbl (%ebx),%ecx
  1034b3:	84 c9                	test   %cl,%cl
  1034b5:	0f 85 07 ff ff ff    	jne    1033c2 <audit_denied+0x42>
  1034bb:	e9 34 ff ff ff       	jmp    1033f4 <audit_denied+0x74>

001034c0 <fs_error>:
  1034c0:	83 ec 1c             	sub    $0x1c,%esp
  1034c3:	83 fa fd             	cmp    $0xfffffffd,%edx
  1034c6:	0f 84 84 00 00 00    	je     103550 <fs_error+0x90>
  1034cc:	83 fa fe             	cmp    $0xfffffffe,%edx
  1034cf:	7d 3f                	jge    103510 <fs_error+0x50>
  1034d1:	83 fa fb             	cmp    $0xfffffffb,%edx
  1034d4:	0f 84 96 00 00 00    	je     103570 <fs_error+0xb0>
  1034da:	83 fa fc             	cmp    $0xfffffffc,%edx
  1034dd:	75 51                	jne    103530 <fs_error+0x70>
  1034df:	89 4c 24 0c          	mov    %ecx,0xc(%esp)
  1034e3:	83 ec 0c             	sub    $0xc,%esp
  1034e6:	50                   	push   %eax
  1034e7:	89 44 24 18          	mov    %eax,0x18(%esp)
  1034eb:	e8 30 d4 ff ff       	call   100920 <console_puts>
  1034f0:	c7 04 24 7c 6e 10 00 	movl   $0x106e7c,(%esp)
  1034f7:	e8 24 d4 ff ff       	call   100920 <console_puts>
  1034fc:	8b 54 24 1c          	mov    0x1c(%esp),%edx
  103500:	8b 44 24 18          	mov    0x18(%esp),%eax
  103504:	83 c4 2c             	add    $0x2c,%esp
  103507:	e9 74 fe ff ff       	jmp    103380 <audit_denied>
  10350c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  103510:	75 1e                	jne    103530 <fs_error+0x70>
  103512:	83 ec 0c             	sub    $0xc,%esp
  103515:	50                   	push   %eax
  103516:	e8 05 d4 ff ff       	call   100920 <console_puts>
  10351b:	c7 04 24 bf 63 10 00 	movl   $0x1063bf,(%esp)
  103522:	e8 f9 d3 ff ff       	call   100920 <console_puts>
  103527:	83 c4 10             	add    $0x10,%esp
  10352a:	83 c4 1c             	add    $0x1c,%esp
  10352d:	c3                   	ret
  10352e:	66 90                	xchg   %ax,%ax
  103530:	83 ec 0c             	sub    $0xc,%esp
  103533:	50                   	push   %eax
  103534:	e8 e7 d3 ff ff       	call   100920 <console_puts>
  103539:	c7 04 24 e9 63 10 00 	movl   $0x1063e9,(%esp)
  103540:	e8 db d3 ff ff       	call   100920 <console_puts>
  103545:	83 c4 10             	add    $0x10,%esp
  103548:	83 c4 1c             	add    $0x1c,%esp
  10354b:	c3                   	ret
  10354c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  103550:	89 4c 24 0c          	mov    %ecx,0xc(%esp)
  103554:	83 ec 0c             	sub    $0xc,%esp
  103557:	50                   	push   %eax
  103558:	89 44 24 18          	mov    %eax,0x18(%esp)
  10355c:	e8 bf d3 ff ff       	call   100920 <console_puts>
  103561:	c7 04 24 4c 6e 10 00 	movl   $0x106e4c,(%esp)
  103568:	eb 8d                	jmp    1034f7 <fs_error+0x37>
  10356a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  103570:	83 ec 0c             	sub    $0xc,%esp
  103573:	50                   	push   %eax
  103574:	e8 a7 d3 ff ff       	call   100920 <console_puts>
  103579:	c7 04 24 d1 63 10 00 	movl   $0x1063d1,(%esp)
  103580:	e8 9b d3 ff ff       	call   100920 <console_puts>
  103585:	83 c4 10             	add    $0x10,%esp
  103588:	83 c4 1c             	add    $0x1c,%esp
  10358b:	c3                   	ret
  10358c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi

00103590 <shell_run>:
  103590:	55                   	push   %ebp
  103591:	57                   	push   %edi
  103592:	56                   	push   %esi
  103593:	53                   	push   %ebx
  103594:	81 ec b8 03 00 00    	sub    $0x3b8,%esp
  10359a:	68 a8 6e 10 00       	push   $0x106ea8
  10359f:	e8 7c d3 ff ff       	call   100920 <console_puts>
  1035a4:	83 c4 10             	add    $0x10,%esp
  1035a7:	8d 6c 24 24          	lea    0x24(%esp),%ebp
  1035ab:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  1035b0:	e8 3b d2 ff ff       	call   1007f0 <console_flush>
  1035b5:	83 ec 0c             	sub    $0xc,%esp
  1035b8:	31 db                	xor    %ebx,%ebx
  1035ba:	68 29 64 10 00       	push   $0x106429
  1035bf:	e8 5c d3 ff ff       	call   100920 <console_puts>
  1035c4:	58                   	pop    %eax
  1035c5:	5a                   	pop    %edx
  1035c6:	68 80 00 00 00       	push   $0x80
  1035cb:	55                   	push   %ebp
  1035cc:	e8 1f 25 00 00       	call   105af0 <vfs_get_cwd_path>
  1035d1:	89 2c 24             	mov    %ebp,(%esp)
  1035d4:	e8 47 d3 ff ff       	call   100920 <console_puts>
  1035d9:	c7 04 24 88 66 10 00 	movl   $0x106688,(%esp)
  1035e0:	e8 3b d3 ff ff       	call   100920 <console_puts>
  1035e5:	83 c4 10             	add    $0x10,%esp
  1035e8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1035ef:	00 
  1035f0:	e8 ab d4 ff ff       	call   100aa0 <console_poll_input>
  1035f5:	e8 b6 ed ff ff       	call   1023b0 <input_getchar>
  1035fa:	3c 0d                	cmp    $0xd,%al
  1035fc:	0f 8f ce 01 00 00    	jg     1037d0 <shell_run+0x240>
  103602:	84 c0                	test   %al,%al
  103604:	78 ea                	js     1035f0 <shell_run+0x60>
  103606:	3c 0d                	cmp    $0xd,%al
  103608:	77 e6                	ja     1035f0 <shell_run+0x60>
  10360a:	0f b6 c0             	movzbl %al,%eax
  10360d:	ff 24 85 80 7d 10 00 	jmp    *0x107d80(,%eax,4)
  103614:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  103618:	83 ec 0c             	sub    $0xc,%esp
  10361b:	6a 0a                	push   $0xa
  10361d:	e8 2e d2 ff ff       	call   100850 <console_putc>
  103622:	c6 84 1c b0 01 00 00 	movb   $0x0,0x1b0(%esp,%ebx,1)
  103629:	00 
  10362a:	0f b6 84 24 b0 01 00 	movzbl 0x1b0(%esp),%eax
  103631:	00 
  103632:	83 c4 10             	add    $0x10,%esp
  103635:	8d 9c 24 a0 01 00 00 	lea    0x1a0(%esp),%ebx
  10363c:	3c 20                	cmp    $0x20,%al
  10363e:	75 0b                	jne    10364b <shell_run+0xbb>
  103640:	0f b6 43 01          	movzbl 0x1(%ebx),%eax
  103644:	83 c3 01             	add    $0x1,%ebx
  103647:	3c 20                	cmp    $0x20,%al
  103649:	74 f5                	je     103640 <shell_run+0xb0>
  10364b:	84 c0                	test   %al,%al
  10364d:	0f 84 5d ff ff ff    	je     1035b0 <shell_run+0x20>
  103653:	31 d2                	xor    %edx,%edx
  103655:	8d 76 00             	lea    0x0(%esi),%esi
  103658:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10365f:	00 
  103660:	89 d0                	mov    %edx,%eax
  103662:	83 c2 01             	add    $0x1,%edx
  103665:	80 3c 13 00          	cmpb   $0x0,(%ebx,%edx,1)
  103669:	75 f5                	jne    103660 <shell_run+0xd0>
  10366b:	01 d8                	add    %ebx,%eax
  10366d:	eb 1b                	jmp    10368a <shell_run+0xfa>
  10366f:	90                   	nop
  103670:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  103677:	00 
  103678:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10367f:	00 
  103680:	c6 00 00             	movb   $0x0,(%eax)
  103683:	39 d8                	cmp    %ebx,%eax
  103685:	74 10                	je     103697 <shell_run+0x107>
  103687:	83 e8 01             	sub    $0x1,%eax
  10368a:	0f b6 10             	movzbl (%eax),%edx
  10368d:	80 fa 20             	cmp    $0x20,%dl
  103690:	74 ee                	je     103680 <shell_run+0xf0>
  103692:	80 fa 09             	cmp    $0x9,%dl
  103695:	74 e9                	je     103680 <shell_run+0xf0>
  103697:	0f b6 03             	movzbl (%ebx),%eax
  10369a:	84 c0                	test   %al,%al
  10369c:	0f 84 0e ff ff ff    	je     1035b0 <shell_run+0x20>
  1036a2:	89 de                	mov    %ebx,%esi
  1036a4:	3c 20                	cmp    $0x20,%al
  1036a6:	0f 84 c4 01 00 00    	je     103870 <shell_run+0x2e0>
  1036ac:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  1036b0:	0f b6 56 01          	movzbl 0x1(%esi),%edx
  1036b4:	83 c6 01             	add    $0x1,%esi
  1036b7:	f6 c2 df             	test   $0xdf,%dl
  1036ba:	75 f4                	jne    1036b0 <shell_run+0x120>
  1036bc:	88 44 24 10          	mov    %al,0x10(%esp)
  1036c0:	84 d2                	test   %dl,%dl
  1036c2:	0f 85 a8 01 00 00    	jne    103870 <shell_run+0x2e0>
  1036c8:	89 5c 24 0c          	mov    %ebx,0xc(%esp)
  1036cc:	89 df                	mov    %ebx,%edi
  1036ce:	ba de 62 10 00       	mov    $0x1062de,%edx
  1036d3:	bb 68 00 00 00       	mov    $0x68,%ebx
  1036d8:	eb 29                	jmp    103703 <shell_run+0x173>
  1036da:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  1036e0:	38 c3                	cmp    %al,%bl
  1036e2:	0f 85 b0 02 00 00    	jne    103998 <shell_run+0x408>
  1036e8:	83 44 24 0c 01       	addl   $0x1,0xc(%esp)
  1036ed:	8b 44 24 0c          	mov    0xc(%esp),%eax
  1036f1:	0f b6 00             	movzbl (%eax),%eax
  1036f4:	84 c0                	test   %al,%al
  1036f6:	0f 84 f4 03 00 00    	je     103af0 <shell_run+0x560>
  1036fc:	0f b6 5a 01          	movzbl 0x1(%edx),%ebx
  103700:	83 c2 01             	add    $0x1,%edx
  103703:	81 fa e2 62 10 00    	cmp    $0x1062e2,%edx
  103709:	75 d5                	jne    1036e0 <shell_run+0x150>
  10370b:	89 d9                	mov    %ebx,%ecx
  10370d:	89 fb                	mov    %edi,%ebx
  10370f:	89 cf                	mov    %ecx,%edi
  103711:	89 f9                	mov    %edi,%ecx
  103713:	38 c1                	cmp    %al,%cl
  103715:	0f 84 d5 01 00 00    	je     1038f0 <shell_run+0x360>
  10371b:	89 d9                	mov    %ebx,%ecx
  10371d:	0f b6 54 24 10       	movzbl 0x10(%esp),%edx
  103722:	89 5c 24 0c          	mov    %ebx,0xc(%esp)
  103726:	b8 03 64 10 00       	mov    $0x106403,%eax
  10372b:	bb 76 00 00 00       	mov    $0x76,%ebx
  103730:	89 cf                	mov    %ecx,%edi
  103732:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  103738:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10373f:	00 
  103740:	38 d3                	cmp    %dl,%bl
  103742:	0f 85 6d 02 00 00    	jne    1039b5 <shell_run+0x425>
  103748:	0f b6 51 01          	movzbl 0x1(%ecx),%edx
  10374c:	83 c1 01             	add    $0x1,%ecx
  10374f:	84 d2                	test   %dl,%dl
  103751:	0f 84 a4 03 00 00    	je     103afb <shell_run+0x56b>
  103757:	83 c0 01             	add    $0x1,%eax
  10375a:	0f b6 18             	movzbl (%eax),%ebx
  10375d:	3d 06 64 10 00       	cmp    $0x106406,%eax
  103762:	75 dc                	jne    103740 <shell_run+0x1b0>
  103764:	89 f8                	mov    %edi,%eax
  103766:	89 df                	mov    %ebx,%edi
  103768:	89 c3                	mov    %eax,%ebx
  10376a:	89 f8                	mov    %edi,%eax
  10376c:	38 d0                	cmp    %dl,%al
  10376e:	0f 85 43 02 00 00    	jne    1039b7 <shell_run+0x427>
  103774:	83 ec 0c             	sub    $0xc,%esp
  103777:	68 64 71 10 00       	push   $0x107164
  10377c:	e8 9f d1 ff ff       	call   100920 <console_puts>
  103781:	83 c4 10             	add    $0x10,%esp
  103784:	e9 27 fe ff ff       	jmp    1035b0 <shell_run+0x20>
  103789:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  103790:	81 fb fe 00 00 00    	cmp    $0xfe,%ebx
  103796:	0f 87 a4 00 00 00    	ja     103840 <shell_run+0x2b0>
  10379c:	c6 84 1c a0 01 00 00 	movb   $0x9,0x1a0(%esp,%ebx,1)
  1037a3:	09 
  1037a4:	83 ec 0c             	sub    $0xc,%esp
  1037a7:	83 c3 01             	add    $0x1,%ebx
  1037aa:	6a 09                	push   $0x9
  1037ac:	e8 9f d0 ff ff       	call   100850 <console_putc>
  1037b1:	83 c4 10             	add    $0x10,%esp
  1037b4:	e8 e7 d2 ff ff       	call   100aa0 <console_poll_input>
  1037b9:	e8 f2 eb ff ff       	call   1023b0 <input_getchar>
  1037be:	3c 0d                	cmp    $0xd,%al
  1037c0:	0f 8e 3c fe ff ff    	jle    103602 <shell_run+0x72>
  1037c6:	66 90                	xchg   %ax,%ax
  1037c8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1037cf:	00 
  1037d0:	3c 7f                	cmp    $0x7f,%al
  1037d2:	75 2c                	jne    103800 <shell_run+0x270>
  1037d4:	85 db                	test   %ebx,%ebx
  1037d6:	0f 85 7c 00 00 00    	jne    103858 <shell_run+0x2c8>
  1037dc:	e8 bf d2 ff ff       	call   100aa0 <console_poll_input>
  1037e1:	e8 ca eb ff ff       	call   1023b0 <input_getchar>
  1037e6:	3c 0d                	cmp    $0xd,%al
  1037e8:	0f 8e 14 fe ff ff    	jle    103602 <shell_run+0x72>
  1037ee:	3c 7f                	cmp    $0x7f,%al
  1037f0:	0f 84 fa fd ff ff    	je     1035f0 <shell_run+0x60>
  1037f6:	66 90                	xchg   %ax,%ax
  1037f8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1037ff:	00 
  103800:	3c 1f                	cmp    $0x1f,%al
  103802:	0f 8e e8 fd ff ff    	jle    1035f0 <shell_run+0x60>
  103808:	81 fb fe 00 00 00    	cmp    $0xfe,%ebx
  10380e:	77 30                	ja     103840 <shell_run+0x2b0>
  103810:	88 84 1c a0 01 00 00 	mov    %al,0x1a0(%esp,%ebx,1)
  103817:	83 ec 0c             	sub    $0xc,%esp
  10381a:	0f be c0             	movsbl %al,%eax
  10381d:	83 c3 01             	add    $0x1,%ebx
  103820:	50                   	push   %eax
  103821:	e8 2a d0 ff ff       	call   100850 <console_putc>
  103826:	83 c4 10             	add    $0x10,%esp
  103829:	e9 c2 fd ff ff       	jmp    1035f0 <shell_run+0x60>
  10382e:	66 90                	xchg   %ax,%ax
  103830:	f4                   	hlt
  103831:	e9 ba fd ff ff       	jmp    1035f0 <shell_run+0x60>
  103836:	66 90                	xchg   %ax,%ax
  103838:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10383f:	00 
  103840:	83 ec 0c             	sub    $0xc,%esp
  103843:	6a 07                	push   $0x7
  103845:	e8 06 d0 ff ff       	call   100850 <console_putc>
  10384a:	83 c4 10             	add    $0x10,%esp
  10384d:	e9 9e fd ff ff       	jmp    1035f0 <shell_run+0x60>
  103852:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  103858:	83 ec 0c             	sub    $0xc,%esp
  10385b:	83 eb 01             	sub    $0x1,%ebx
  10385e:	68 31 64 10 00       	push   $0x106431
  103863:	e8 b8 d0 ff ff       	call   100920 <console_puts>
  103868:	83 c4 10             	add    $0x10,%esp
  10386b:	e9 80 fd ff ff       	jmp    1035f0 <shell_run+0x60>
  103870:	c6 06 00             	movb   $0x0,(%esi)
  103873:	8d 56 01             	lea    0x1(%esi),%edx
  103876:	80 7e 01 20          	cmpb   $0x20,0x1(%esi)
  10387a:	75 0c                	jne    103888 <shell_run+0x2f8>
  10387c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  103880:	83 c2 01             	add    $0x1,%edx
  103883:	80 3a 20             	cmpb   $0x20,(%edx)
  103886:	74 f8                	je     103880 <shell_run+0x2f0>
  103888:	0f b6 03             	movzbl (%ebx),%eax
  10388b:	89 d6                	mov    %edx,%esi
  10388d:	88 44 24 10          	mov    %al,0x10(%esp)
  103891:	84 c0                	test   %al,%al
  103893:	0f 85 2f fe ff ff    	jne    1036c8 <shell_run+0x138>
  103899:	ba 84 64 10 00       	mov    $0x106484,%edx
  10389e:	89 d8                	mov    %ebx,%eax
  1038a0:	e8 7b fa ff ff       	call   103320 <streq>
  1038a5:	85 c0                	test   %eax,%eax
  1038a7:	0f 84 79 03 00 00    	je     103c26 <shell_run+0x696>
  1038ad:	e8 de e5 ff ff       	call   101e90 <timer_get_seconds>
  1038b2:	83 ec 0c             	sub    $0xc,%esp
  1038b5:	50                   	push   %eax
  1038b6:	e8 f5 d0 ff ff       	call   1009b0 <console_put_dec>
  1038bb:	c7 04 24 8b 64 10 00 	movl   $0x10648b,(%esp)
  1038c2:	e8 59 d0 ff ff       	call   100920 <console_puts>
  1038c7:	e8 b4 e5 ff ff       	call   101e80 <timer_get_ticks>
  1038cc:	89 04 24             	mov    %eax,(%esp)
  1038cf:	e8 dc d0 ff ff       	call   1009b0 <console_put_dec>
  1038d4:	c7 04 24 96 64 10 00 	movl   $0x106496,(%esp)
  1038db:	e8 40 d0 ff ff       	call   100920 <console_puts>
  1038e0:	83 c4 10             	add    $0x10,%esp
  1038e3:	e9 c8 fc ff ff       	jmp    1035b0 <shell_run+0x20>
  1038e8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1038ef:	00 
  1038f0:	83 ec 0c             	sub    $0xc,%esp
  1038f3:	68 35 64 10 00       	push   $0x106435
  1038f8:	e8 23 d0 ff ff       	call   100920 <console_puts>
  1038fd:	c7 04 24 cc 6e 10 00 	movl   $0x106ecc,(%esp)
  103904:	e8 17 d0 ff ff       	call   100920 <console_puts>
  103909:	c7 04 24 08 6f 10 00 	movl   $0x106f08,(%esp)
  103910:	e8 0b d0 ff ff       	call   100920 <console_puts>
  103915:	c7 04 24 44 6f 10 00 	movl   $0x106f44,(%esp)
  10391c:	e8 ff cf ff ff       	call   100920 <console_puts>
  103921:	c7 04 24 84 6f 10 00 	movl   $0x106f84,(%esp)
  103928:	e8 f3 cf ff ff       	call   100920 <console_puts>
  10392d:	c7 04 24 c0 6f 10 00 	movl   $0x106fc0,(%esp)
  103934:	e8 e7 cf ff ff       	call   100920 <console_puts>
  103939:	c7 04 24 fc 6f 10 00 	movl   $0x106ffc,(%esp)
  103940:	e8 db cf ff ff       	call   100920 <console_puts>
  103945:	c7 04 24 34 70 10 00 	movl   $0x107034,(%esp)
  10394c:	e8 cf cf ff ff       	call   100920 <console_puts>
  103951:	c7 04 24 70 70 10 00 	movl   $0x107070,(%esp)
  103958:	e8 c3 cf ff ff       	call   100920 <console_puts>
  10395d:	c7 04 24 a8 70 10 00 	movl   $0x1070a8,(%esp)
  103964:	e8 b7 cf ff ff       	call   100920 <console_puts>
  103969:	c7 04 24 e4 70 10 00 	movl   $0x1070e4,(%esp)
  103970:	e8 ab cf ff ff       	call   100920 <console_puts>
  103975:	c7 04 24 20 71 10 00 	movl   $0x107120,(%esp)
  10397c:	e8 9f cf ff ff       	call   100920 <console_puts>
  103981:	c7 04 24 40 64 10 00 	movl   $0x106440,(%esp)
  103988:	e8 93 cf ff ff       	call   100920 <console_puts>
  10398d:	83 c4 10             	add    $0x10,%esp
  103990:	e9 1b fc ff ff       	jmp    1035b0 <shell_run+0x20>
  103995:	8d 76 00             	lea    0x0(%esi),%esi
  103998:	0f b6 54 24 10       	movzbl 0x10(%esp),%edx
  10399d:	bb 76 00 00 00       	mov    $0x76,%ebx
  1039a2:	89 7c 24 0c          	mov    %edi,0xc(%esp)
  1039a6:	89 f9                	mov    %edi,%ecx
  1039a8:	b8 03 64 10 00       	mov    $0x106403,%eax
  1039ad:	38 d3                	cmp    %dl,%bl
  1039af:	0f 84 93 fd ff ff    	je     103748 <shell_run+0x1b8>
  1039b5:	89 fb                	mov    %edi,%ebx
  1039b7:	c6 44 24 14 77       	movb   $0x77,0x14(%esp)
  1039bc:	0f b6 54 24 10       	movzbl 0x10(%esp),%edx
  1039c1:	89 df                	mov    %ebx,%edi
  1039c3:	89 d9                	mov    %ebx,%ecx
  1039c5:	89 5c 24 0c          	mov    %ebx,0xc(%esp)
  1039c9:	b8 07 64 10 00       	mov    $0x106407,%eax
  1039ce:	bb 77 00 00 00       	mov    $0x77,%ebx
  1039d3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  1039d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1039df:	00 
  1039e0:	38 da                	cmp    %bl,%dl
  1039e2:	0f 85 cc 01 00 00    	jne    103bb4 <shell_run+0x624>
  1039e8:	0f b6 51 01          	movzbl 0x1(%ecx),%edx
  1039ec:	83 c1 01             	add    $0x1,%ecx
  1039ef:	84 d2                	test   %dl,%dl
  1039f1:	0f 84 f0 01 00 00    	je     103be7 <shell_run+0x657>
  1039f7:	83 c0 01             	add    $0x1,%eax
  1039fa:	0f b6 18             	movzbl (%eax),%ebx
  1039fd:	3d 0d 64 10 00       	cmp    $0x10640d,%eax
  103a02:	75 dc                	jne    1039e0 <shell_run+0x450>
  103a04:	89 d8                	mov    %ebx,%eax
  103a06:	89 fb                	mov    %edi,%ebx
  103a08:	89 c7                	mov    %eax,%edi
  103a0a:	89 f8                	mov    %edi,%eax
  103a0c:	38 c2                	cmp    %al,%dl
  103a0e:	0f 84 f2 00 00 00    	je     103b06 <shell_run+0x576>
  103a14:	89 d9                	mov    %ebx,%ecx
  103a16:	0f b6 54 24 10       	movzbl 0x10(%esp),%edx
  103a1b:	89 5c 24 0c          	mov    %ebx,0xc(%esp)
  103a1f:	b8 0e 64 10 00       	mov    $0x10640e,%eax
  103a24:	bb 63 00 00 00       	mov    $0x63,%ebx
  103a29:	89 cf                	mov    %ecx,%edi
  103a2b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  103a30:	38 da                	cmp    %bl,%dl
  103a32:	0f 85 99 01 00 00    	jne    103bd1 <shell_run+0x641>
  103a38:	0f b6 51 01          	movzbl 0x1(%ecx),%edx
  103a3c:	83 c1 01             	add    $0x1,%ecx
  103a3f:	84 d2                	test   %dl,%dl
  103a41:	0f 84 c7 01 00 00    	je     103c0e <shell_run+0x67e>
  103a47:	83 c0 01             	add    $0x1,%eax
  103a4a:	0f b6 18             	movzbl (%eax),%ebx
  103a4d:	3d 13 64 10 00       	cmp    $0x106413,%eax
  103a52:	75 dc                	jne    103a30 <shell_run+0x4a0>
  103a54:	89 f8                	mov    %edi,%eax
  103a56:	89 df                	mov    %ebx,%edi
  103a58:	89 c3                	mov    %eax,%ebx
  103a5a:	89 f8                	mov    %edi,%eax
  103a5c:	38 c2                	cmp    %al,%dl
  103a5e:	0f 84 8e 01 00 00    	je     103bf2 <shell_run+0x662>
  103a64:	0f b6 54 24 10       	movzbl 0x10(%esp),%edx
  103a69:	b8 14 64 10 00       	mov    $0x106414,%eax
  103a6e:	b9 70 00 00 00       	mov    $0x70,%ecx
  103a73:	89 df                	mov    %ebx,%edi
  103a75:	8d 76 00             	lea    0x0(%esi),%esi
  103a78:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  103a7f:	00 
  103a80:	38 ca                	cmp    %cl,%dl
  103a82:	0f 85 11 fe ff ff    	jne    103899 <shell_run+0x309>
  103a88:	0f b6 57 01          	movzbl 0x1(%edi),%edx
  103a8c:	83 c7 01             	add    $0x1,%edi
  103a8f:	84 d2                	test   %dl,%dl
  103a91:	0f 84 82 01 00 00    	je     103c19 <shell_run+0x689>
  103a97:	83 c0 01             	add    $0x1,%eax
  103a9a:	0f b6 08             	movzbl (%eax),%ecx
  103a9d:	3d 17 64 10 00       	cmp    $0x106417,%eax
  103aa2:	75 dc                	jne    103a80 <shell_run+0x4f0>
  103aa4:	88 54 24 10          	mov    %dl,0x10(%esp)
  103aa8:	38 4c 24 10          	cmp    %cl,0x10(%esp)
  103aac:	0f 85 e7 fd ff ff    	jne    103899 <shell_run+0x309>
  103ab2:	83 ec 08             	sub    $0x8,%esp
  103ab5:	68 80 00 00 00       	push   $0x80
  103aba:	8d 84 24 ac 02 00 00 	lea    0x2ac(%esp),%eax
  103ac1:	50                   	push   %eax
  103ac2:	e8 29 20 00 00       	call   105af0 <vfs_get_cwd_path>
  103ac7:	58                   	pop    %eax
  103ac8:	8d 84 24 ac 02 00 00 	lea    0x2ac(%esp),%eax
  103acf:	50                   	push   %eax
  103ad0:	e8 4b ce ff ff       	call   100920 <console_puts>
  103ad5:	c7 04 24 4f 60 10 00 	movl   $0x10604f,(%esp)
  103adc:	e8 3f ce ff ff       	call   100920 <console_puts>
  103ae1:	83 c4 10             	add    $0x10,%esp
  103ae4:	e9 c7 fa ff ff       	jmp    1035b0 <shell_run+0x20>
  103ae9:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  103af0:	89 fb                	mov    %edi,%ebx
  103af2:	0f b6 7a 01          	movzbl 0x1(%edx),%edi
  103af6:	e9 16 fc ff ff       	jmp    103711 <shell_run+0x181>
  103afb:	89 fb                	mov    %edi,%ebx
  103afd:	0f b6 78 01          	movzbl 0x1(%eax),%edi
  103b01:	e9 64 fc ff ff       	jmp    10376a <shell_run+0x1da>
  103b06:	83 ec 0c             	sub    $0xc,%esp
  103b09:	31 f6                	xor    %esi,%esi
  103b0b:	31 db                	xor    %ebx,%ebx
  103b0d:	68 5b 64 10 00       	push   $0x10645b
  103b12:	e8 09 ce ff ff       	call   100920 <console_puts>
  103b17:	e8 04 ed ff ff       	call   102820 <perm_get_level>
  103b1c:	89 04 24             	mov    %eax,(%esp)
  103b1f:	e8 9c ea ff ff       	call   1025c0 <perm_level_name>
  103b24:	89 04 24             	mov    %eax,(%esp)
  103b27:	e8 f4 cd ff ff       	call   100920 <console_puts>
  103b2c:	c7 04 24 4f 60 10 00 	movl   $0x10604f,(%esp)
  103b33:	e8 e8 cd ff ff       	call   100920 <console_puts>
  103b38:	c7 04 24 6b 64 10 00 	movl   $0x10646b,(%esp)
  103b3f:	e8 dc cd ff ff       	call   100920 <console_puts>
  103b44:	83 c4 10             	add    $0x10,%esp
  103b47:	eb 23                	jmp    103b6c <shell_run+0x5dc>
  103b49:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  103b50:	83 ec 0c             	sub    $0xc,%esp
  103b53:	ff 34 dd c4 7d 10 00 	push   0x107dc4(,%ebx,8)
  103b5a:	89 fe                	mov    %edi,%esi
  103b5c:	e8 bf cd ff ff       	call   100920 <console_puts>
  103b61:	83 c4 10             	add    $0x10,%esp
  103b64:	83 c3 01             	add    $0x1,%ebx
  103b67:	83 fb 07             	cmp    $0x7,%ebx
  103b6a:	74 2f                	je     103b9b <shell_run+0x60b>
  103b6c:	83 ec 0c             	sub    $0xc,%esp
  103b6f:	ff 34 dd c0 7d 10 00 	push   0x107dc0(,%ebx,8)
  103b76:	e8 b5 ee ff ff       	call   102a30 <perm_has_cap>
  103b7b:	83 c4 10             	add    $0x10,%esp
  103b7e:	85 c0                	test   %eax,%eax
  103b80:	74 e2                	je     103b64 <shell_run+0x5d4>
  103b82:	8d 7e 01             	lea    0x1(%esi),%edi
  103b85:	85 f6                	test   %esi,%esi
  103b87:	74 c7                	je     103b50 <shell_run+0x5c0>
  103b89:	83 ec 0c             	sub    $0xc,%esp
  103b8c:	68 7a 64 10 00       	push   $0x10647a
  103b91:	e8 8a cd ff ff       	call   100920 <console_puts>
  103b96:	83 c4 10             	add    $0x10,%esp
  103b99:	eb b5                	jmp    103b50 <shell_run+0x5c0>
  103b9b:	85 f6                	test   %esi,%esi
  103b9d:	74 5d                	je     103bfc <shell_run+0x66c>
  103b9f:	83 ec 0c             	sub    $0xc,%esp
  103ba2:	68 4f 60 10 00       	push   $0x10604f
  103ba7:	e8 74 cd ff ff       	call   100920 <console_puts>
  103bac:	83 c4 10             	add    $0x10,%esp
  103baf:	e9 fc f9 ff ff       	jmp    1035b0 <shell_run+0x20>
  103bb4:	0f b6 54 24 10       	movzbl 0x10(%esp),%edx
  103bb9:	bb 63 00 00 00       	mov    $0x63,%ebx
  103bbe:	89 7c 24 0c          	mov    %edi,0xc(%esp)
  103bc2:	89 f9                	mov    %edi,%ecx
  103bc4:	b8 0e 64 10 00       	mov    $0x10640e,%eax
  103bc9:	38 da                	cmp    %bl,%dl
  103bcb:	0f 84 67 fe ff ff    	je     103a38 <shell_run+0x4a8>
  103bd1:	0f b6 54 24 10       	movzbl 0x10(%esp),%edx
  103bd6:	89 fb                	mov    %edi,%ebx
  103bd8:	b8 14 64 10 00       	mov    $0x106414,%eax
  103bdd:	b9 70 00 00 00       	mov    $0x70,%ecx
  103be2:	e9 99 fe ff ff       	jmp    103a80 <shell_run+0x4f0>
  103be7:	89 fb                	mov    %edi,%ebx
  103be9:	0f b6 78 01          	movzbl 0x1(%eax),%edi
  103bed:	e9 18 fe ff ff       	jmp    103a0a <shell_run+0x47a>
  103bf2:	e8 e9 cc ff ff       	call   1008e0 <console_clear>
  103bf7:	e9 b4 f9 ff ff       	jmp    1035b0 <shell_run+0x20>
  103bfc:	83 ec 0c             	sub    $0xc,%esp
  103bff:	68 7d 64 10 00       	push   $0x10647d
  103c04:	e8 17 cd ff ff       	call   100920 <console_puts>
  103c09:	83 c4 10             	add    $0x10,%esp
  103c0c:	eb 91                	jmp    103b9f <shell_run+0x60f>
  103c0e:	89 fb                	mov    %edi,%ebx
  103c10:	0f b6 78 01          	movzbl 0x1(%eax),%edi
  103c14:	e9 41 fe ff ff       	jmp    103a5a <shell_run+0x4ca>
  103c19:	88 54 24 10          	mov    %dl,0x10(%esp)
  103c1d:	0f b6 48 01          	movzbl 0x1(%eax),%ecx
  103c21:	e9 82 fe ff ff       	jmp    103aa8 <shell_run+0x518>
  103c26:	ba 9f 64 10 00       	mov    $0x10649f,%edx
  103c2b:	89 d8                	mov    %ebx,%eax
  103c2d:	e8 ee f6 ff ff       	call   103320 <streq>
  103c32:	85 c0                	test   %eax,%eax
  103c34:	0f 84 14 01 00 00    	je     103d4e <shell_run+0x7be>
  103c3a:	83 ec 0c             	sub    $0xc,%esp
  103c3d:	68 a7 64 10 00       	push   $0x1064a7
  103c42:	e8 d9 cc ff ff       	call   100920 <console_puts>
  103c47:	e8 64 f3 ff ff       	call   102fb0 <pmm_get_total_memory>
  103c4c:	c1 e8 0a             	shr    $0xa,%eax
  103c4f:	89 04 24             	mov    %eax,(%esp)
  103c52:	e8 59 cd ff ff       	call   1009b0 <console_put_dec>
  103c57:	c7 04 24 41 60 10 00 	movl   $0x106041,(%esp)
  103c5e:	e8 bd cc ff ff       	call   100920 <console_puts>
  103c63:	c7 04 24 b3 64 10 00 	movl   $0x1064b3,(%esp)
  103c6a:	e8 b1 cc ff ff       	call   100920 <console_puts>
  103c6f:	e8 2c f3 ff ff       	call   102fa0 <pmm_get_free_memory>
  103c74:	c1 e8 0a             	shr    $0xa,%eax
  103c77:	89 04 24             	mov    %eax,(%esp)
  103c7a:	e8 31 cd ff ff       	call   1009b0 <console_put_dec>
  103c7f:	c7 04 24 41 60 10 00 	movl   $0x106041,(%esp)
  103c86:	e8 95 cc ff ff       	call   100920 <console_puts>
  103c8b:	c7 04 24 bf 64 10 00 	movl   $0x1064bf,(%esp)
  103c92:	e8 89 cc ff ff       	call   100920 <console_puts>
  103c97:	e8 24 f3 ff ff       	call   102fc0 <pmm_get_used_pages>
  103c9c:	89 04 24             	mov    %eax,(%esp)
  103c9f:	e8 0c cd ff ff       	call   1009b0 <console_put_dec>
  103ca4:	c7 04 24 4f 60 10 00 	movl   $0x10604f,(%esp)
  103cab:	e8 70 cc ff ff       	call   100920 <console_puts>
  103cb0:	83 c4 0c             	add    $0xc,%esp
  103cb3:	8d 84 24 a4 02 00 00 	lea    0x2a4(%esp),%eax
  103cba:	50                   	push   %eax
  103cbb:	8d 84 24 ac 00 00 00 	lea    0xac(%esp),%eax
  103cc2:	50                   	push   %eax
  103cc3:	8d 44 24 2c          	lea    0x2c(%esp),%eax
  103cc7:	50                   	push   %eax
  103cc8:	e8 33 e1 ff ff       	call   101e00 <heap_stats>
  103ccd:	c7 04 24 d0 64 10 00 	movl   $0x1064d0,(%esp)
  103cd4:	e8 47 cc ff ff       	call   100920 <console_puts>
  103cd9:	e8 12 e1 ff ff       	call   101df0 <heap_pages_used>
  103cde:	89 04 24             	mov    %eax,(%esp)
  103ce1:	e8 ca cc ff ff       	call   1009b0 <console_put_dec>
  103ce6:	c7 04 24 4f 60 10 00 	movl   $0x10604f,(%esp)
  103ced:	e8 2e cc ff ff       	call   100920 <console_puts>
  103cf2:	c7 04 24 dd 64 10 00 	movl   $0x1064dd,(%esp)
  103cf9:	e8 22 cc ff ff       	call   100920 <console_puts>
  103cfe:	5b                   	pop    %ebx
  103cff:	ff 74 24 2c          	push   0x2c(%esp)
  103d03:	e8 a8 cc ff ff       	call   1009b0 <console_put_dec>
  103d08:	c7 04 24 f0 64 10 00 	movl   $0x1064f0,(%esp)
  103d0f:	e8 0c cc ff ff       	call   100920 <console_puts>
  103d14:	5e                   	pop    %esi
  103d15:	ff b4 24 b0 00 00 00 	push   0xb0(%esp)
  103d1c:	e8 8f cc ff ff       	call   1009b0 <console_put_dec>
  103d21:	c7 04 24 fc 64 10 00 	movl   $0x1064fc,(%esp)
  103d28:	e8 f3 cb ff ff       	call   100920 <console_puts>
  103d2d:	5f                   	pop    %edi
  103d2e:	ff b4 24 ac 02 00 00 	push   0x2ac(%esp)
  103d35:	e8 76 cc ff ff       	call   1009b0 <console_put_dec>
  103d3a:	c7 04 24 10 65 10 00 	movl   $0x106510,(%esp)
  103d41:	e8 da cb ff ff       	call   100920 <console_puts>
  103d46:	83 c4 10             	add    $0x10,%esp
  103d49:	e9 62 f8 ff ff       	jmp    1035b0 <shell_run+0x20>
  103d4e:	ba 18 65 10 00       	mov    $0x106518,%edx
  103d53:	89 d8                	mov    %ebx,%eax
  103d55:	e8 c6 f5 ff ff       	call   103320 <streq>
  103d5a:	85 c0                	test   %eax,%eax
  103d5c:	0f 85 a4 00 00 00    	jne    103e06 <shell_run+0x876>
  103d62:	ba 1e 65 10 00       	mov    $0x10651e,%edx
  103d67:	89 d8                	mov    %ebx,%eax
  103d69:	e8 b2 f5 ff ff       	call   103320 <streq>
  103d6e:	85 c0                	test   %eax,%eax
  103d70:	0f 84 aa 00 00 00    	je     103e20 <shell_run+0x890>
  103d76:	50                   	push   %eax
  103d77:	8d 84 24 a4 02 00 00 	lea    0x2a4(%esp),%eax
  103d7e:	50                   	push   %eax
  103d7f:	8d 84 24 ac 00 00 00 	lea    0xac(%esp),%eax
  103d86:	50                   	push   %eax
  103d87:	8d 44 24 2c          	lea    0x2c(%esp),%eax
  103d8b:	50                   	push   %eax
  103d8c:	e8 1f ca ff ff       	call   1007b0 <console_get_stats>
  103d91:	c7 04 24 29 65 10 00 	movl   $0x106529,(%esp)
  103d98:	e8 83 cb ff ff       	call   100920 <console_puts>
  103d9d:	58                   	pop    %eax
  103d9e:	ff 74 24 2c          	push   0x2c(%esp)
  103da2:	e8 09 cc ff ff       	call   1009b0 <console_put_dec>
  103da7:	c7 04 24 39 65 10 00 	movl   $0x106539,(%esp)
  103dae:	e8 6d cb ff ff       	call   100920 <console_puts>
  103db3:	5a                   	pop    %edx
  103db4:	ff b4 24 b0 00 00 00 	push   0xb0(%esp)
  103dbb:	e8 f0 cb ff ff       	call   1009b0 <console_put_dec>
  103dc0:	c7 04 24 47 65 10 00 	movl   $0x106547,(%esp)
  103dc7:	e8 54 cb ff ff       	call   100920 <console_puts>
  103dcc:	59                   	pop    %ecx
  103dcd:	ff b4 24 ac 02 00 00 	push   0x2ac(%esp)
  103dd4:	e8 d7 cb ff ff       	call   1009b0 <console_put_dec>
  103dd9:	c7 04 24 4e 65 10 00 	movl   $0x10654e,(%esp)
  103de0:	e8 3b cb ff ff       	call   100920 <console_puts>
  103de5:	e8 b6 e5 ff ff       	call   1023a0 <input_get_drops>
  103dea:	89 04 24             	mov    %eax,(%esp)
  103ded:	e8 be cb ff ff       	call   1009b0 <console_put_dec>
  103df2:	c7 04 24 4f 60 10 00 	movl   $0x10604f,(%esp)
  103df9:	e8 22 cb ff ff       	call   100920 <console_puts>
  103dfe:	83 c4 10             	add    $0x10,%esp
  103e01:	e9 aa f7 ff ff       	jmp    1035b0 <shell_run+0x20>
  103e06:	83 ec 0c             	sub    $0xc,%esp
  103e09:	68 ac 71 10 00       	push   $0x1071ac
  103e0e:	e8 0d cb ff ff       	call   100920 <console_puts>
  103e13:	e8 d8 ec ff ff       	call   102af0 <perm_audit_dump>
  103e18:	83 c4 10             	add    $0x10,%esp
  103e1b:	e9 90 f7 ff ff       	jmp    1035b0 <shell_run+0x20>
  103e20:	ba 5c 65 10 00       	mov    $0x10655c,%edx
  103e25:	89 d8                	mov    %ebx,%eax
  103e27:	e8 f4 f4 ff ff       	call   103320 <streq>
  103e2c:	85 c0                	test   %eax,%eax
  103e2e:	75 2a                	jne    103e5a <shell_run+0x8ca>
  103e30:	ba 5f 65 10 00       	mov    $0x10655f,%edx
  103e35:	89 d8                	mov    %ebx,%eax
  103e37:	e8 e4 f4 ff ff       	call   103320 <streq>
  103e3c:	85 c0                	test   %eax,%eax
  103e3e:	74 2b                	je     103e6b <shell_run+0x8db>
  103e40:	80 3e 00             	cmpb   $0x0,(%esi)
  103e43:	75 5a                	jne    103e9f <shell_run+0x90f>
  103e45:	83 ec 0c             	sub    $0xc,%esp
  103e48:	68 62 65 10 00       	push   $0x106562
  103e4d:	e8 ce ca ff ff       	call   100920 <console_puts>
  103e52:	83 c4 10             	add    $0x10,%esp
  103e55:	e9 56 f7 ff ff       	jmp    1035b0 <shell_run+0x20>
  103e5a:	83 ec 0c             	sub    $0xc,%esp
  103e5d:	56                   	push   %esi
  103e5e:	e8 1d 1b 00 00       	call   105980 <vfs_list>
  103e63:	83 c4 10             	add    $0x10,%esp
  103e66:	e9 45 f7 ff ff       	jmp    1035b0 <shell_run+0x20>
  103e6b:	89 44 24 0c          	mov    %eax,0xc(%esp)
  103e6f:	ba 74 65 10 00       	mov    $0x106574,%edx
  103e74:	89 d8                	mov    %ebx,%eax
  103e76:	e8 a5 f4 ff ff       	call   103320 <streq>
  103e7b:	89 c7                	mov    %eax,%edi
  103e7d:	85 c0                	test   %eax,%eax
  103e7f:	74 6e                	je     103eef <shell_run+0x95f>
  103e81:	80 3e 00             	cmpb   $0x0,(%esi)
  103e84:	8b 4c 24 0c          	mov    0xc(%esp),%ecx
  103e88:	75 41                	jne    103ecb <shell_run+0x93b>
  103e8a:	83 ec 0c             	sub    $0xc,%esp
  103e8d:	68 7a 65 10 00       	push   $0x10657a
  103e92:	e8 89 ca ff ff       	call   100920 <console_puts>
  103e97:	83 c4 10             	add    $0x10,%esp
  103e9a:	e9 11 f7 ff ff       	jmp    1035b0 <shell_run+0x20>
  103e9f:	83 ec 0c             	sub    $0xc,%esp
  103ea2:	56                   	push   %esi
  103ea3:	e8 18 1c 00 00       	call   105ac0 <vfs_set_cwd>
  103ea8:	83 c4 10             	add    $0x10,%esp
  103eab:	85 c0                	test   %eax,%eax
  103ead:	0f 84 fd f6 ff ff    	je     1035b0 <shell_run+0x20>
  103eb3:	83 ec 0c             	sub    $0xc,%esp
  103eb6:	68 d4 71 10 00       	push   $0x1071d4
  103ebb:	e8 60 ca ff ff       	call   100920 <console_puts>
  103ec0:	83 c4 10             	add    $0x10,%esp
  103ec3:	e9 e8 f6 ff ff       	jmp    1035b0 <shell_run+0x20>
  103ec8:	83 c1 01             	add    $0x1,%ecx
  103ecb:	80 3c 0e 00          	cmpb   $0x0,(%esi,%ecx,1)
  103ecf:	75 f7                	jne    103ec8 <shell_run+0x938>
  103ed1:	83 f9 3f             	cmp    $0x3f,%ecx
  103ed4:	0f 8e 0b 01 00 00    	jle    103fe5 <shell_run+0xa55>
  103eda:	83 ec 0c             	sub    $0xc,%esp
  103edd:	68 8f 65 10 00       	push   $0x10658f
  103ee2:	e8 39 ca ff ff       	call   100920 <console_puts>
  103ee7:	83 c4 10             	add    $0x10,%esp
  103eea:	e9 c1 f6 ff ff       	jmp    1035b0 <shell_run+0x20>
  103eef:	ba b9 65 10 00       	mov    $0x1065b9,%edx
  103ef4:	89 d8                	mov    %ebx,%eax
  103ef6:	e8 25 f4 ff ff       	call   103320 <streq>
  103efb:	85 c0                	test   %eax,%eax
  103efd:	74 41                	je     103f40 <shell_run+0x9b0>
  103eff:	80 3e 00             	cmpb   $0x0,(%esi)
  103f02:	75 18                	jne    103f1c <shell_run+0x98c>
  103f04:	83 ec 0c             	sub    $0xc,%esp
  103f07:	68 bf 65 10 00       	push   $0x1065bf
  103f0c:	e8 0f ca ff ff       	call   100920 <console_puts>
  103f11:	83 c4 10             	add    $0x10,%esp
  103f14:	e9 97 f6 ff ff       	jmp    1035b0 <shell_run+0x20>
  103f19:	83 c7 01             	add    $0x1,%edi
  103f1c:	80 3c 3e 00          	cmpb   $0x0,(%esi,%edi,1)
  103f20:	75 f7                	jne    103f19 <shell_run+0x989>
  103f22:	83 ff 3f             	cmp    $0x3f,%edi
  103f25:	0f 8e f4 00 00 00    	jle    10401f <shell_run+0xa8f>
  103f2b:	83 ec 0c             	sub    $0xc,%esp
  103f2e:	68 d4 65 10 00       	push   $0x1065d4
  103f33:	e8 e8 c9 ff ff       	call   100920 <console_puts>
  103f38:	83 c4 10             	add    $0x10,%esp
  103f3b:	e9 70 f6 ff ff       	jmp    1035b0 <shell_run+0x20>
  103f40:	ba f9 65 10 00       	mov    $0x1065f9,%edx
  103f45:	89 d8                	mov    %ebx,%eax
  103f47:	e8 d4 f3 ff ff       	call   103320 <streq>
  103f4c:	85 c0                	test   %eax,%eax
  103f4e:	0f 84 59 01 00 00    	je     1040ad <shell_run+0xb1d>
  103f54:	80 3e 00             	cmpb   $0x0,(%esi)
  103f57:	0f 84 3b 01 00 00    	je     104098 <shell_run+0xb08>
  103f5d:	83 ec 0c             	sub    $0xc,%esp
  103f60:	56                   	push   %esi
  103f61:	e8 7a 11 00 00       	call   1050e0 <vfs_resolve>
  103f66:	83 c4 10             	add    $0x10,%esp
  103f69:	89 c3                	mov    %eax,%ebx
  103f6b:	85 c0                	test   %eax,%eax
  103f6d:	0f 84 10 01 00 00    	je     104083 <shell_run+0xaf3>
  103f73:	8b 70 20             	mov    0x20(%eax),%esi
  103f76:	85 f6                	test   %esi,%esi
  103f78:	0f 85 05 01 00 00    	jne    104083 <shell_run+0xaf3>
  103f7e:	83 78 24 00          	cmpl   $0x0,0x24(%eax)
  103f82:	0f 84 e6 00 00 00    	je     10406e <shell_run+0xade>
  103f88:	68 81 00 00 00       	push   $0x81
  103f8d:	8d 84 24 a4 02 00 00 	lea    0x2a4(%esp),%eax
  103f94:	50                   	push   %eax
  103f95:	56                   	push   %esi
  103f96:	53                   	push   %ebx
  103f97:	e8 e4 18 00 00       	call   105880 <vfs_read_at>
  103f9c:	83 c4 10             	add    $0x10,%esp
  103f9f:	89 c7                	mov    %eax,%edi
  103fa1:	85 c0                	test   %eax,%eax
  103fa3:	0f 88 9d 00 00 00    	js     104046 <shell_run+0xab6>
  103fa9:	0f 84 f0 fb ff ff    	je     103b9f <shell_run+0x60f>
  103faf:	89 5c 24 0c          	mov    %ebx,0xc(%esp)
  103fb3:	31 db                	xor    %ebx,%ebx
  103fb5:	83 ec 0c             	sub    $0xc,%esp
  103fb8:	0f be 84 1c ac 02 00 	movsbl 0x2ac(%esp,%ebx,1),%eax
  103fbf:	00 
  103fc0:	83 c3 01             	add    $0x1,%ebx
  103fc3:	50                   	push   %eax
  103fc4:	e8 87 c8 ff ff       	call   100850 <console_putc>
  103fc9:	83 c4 10             	add    $0x10,%esp
  103fcc:	39 df                	cmp    %ebx,%edi
  103fce:	7f e5                	jg     103fb5 <shell_run+0xa25>
  103fd0:	8b 5c 24 0c          	mov    0xc(%esp),%ebx
  103fd4:	01 fe                	add    %edi,%esi
  103fd6:	e8 15 c8 ff ff       	call   1007f0 <console_flush>
  103fdb:	83 ff 7f             	cmp    $0x7f,%edi
  103fde:	77 a8                	ja     103f88 <shell_run+0x9f8>
  103fe0:	e9 ba fb ff ff       	jmp    103b9f <shell_run+0x60f>
  103fe5:	50                   	push   %eax
  103fe6:	6a 00                	push   $0x0
  103fe8:	6a 01                	push   $0x1
  103fea:	56                   	push   %esi
  103feb:	e8 e0 12 00 00       	call   1052d0 <vfs_create>
  103ff0:	83 c4 10             	add    $0x10,%esp
  103ff3:	85 c0                	test   %eax,%eax
  103ff5:	75 15                	jne    10400c <shell_run+0xa7c>
  103ff7:	83 ec 0c             	sub    $0xc,%esp
  103ffa:	68 a5 65 10 00       	push   $0x1065a5
  103fff:	e8 1c c9 ff ff       	call   100920 <console_puts>
  104004:	83 c4 10             	add    $0x10,%esp
  104007:	e9 a4 f5 ff ff       	jmp    1035b0 <shell_run+0x20>
  10400c:	89 c2                	mov    %eax,%edx
  10400e:	89 f1                	mov    %esi,%ecx
  104010:	b8 74 65 10 00       	mov    $0x106574,%eax
  104015:	e8 a6 f4 ff ff       	call   1034c0 <fs_error>
  10401a:	e9 91 f5 ff ff       	jmp    1035b0 <shell_run+0x20>
  10401f:	50                   	push   %eax
  104020:	6a 00                	push   $0x0
  104022:	6a 00                	push   $0x0
  104024:	56                   	push   %esi
  104025:	e8 a6 12 00 00       	call   1052d0 <vfs_create>
  10402a:	83 c4 10             	add    $0x10,%esp
  10402d:	85 c0                	test   %eax,%eax
  10402f:	75 2a                	jne    10405b <shell_run+0xacb>
  104031:	83 ec 0c             	sub    $0xc,%esp
  104034:	68 ea 65 10 00       	push   $0x1065ea
  104039:	e8 e2 c8 ff ff       	call   100920 <console_puts>
  10403e:	83 c4 10             	add    $0x10,%esp
  104041:	e9 6a f5 ff ff       	jmp    1035b0 <shell_run+0x20>
  104046:	83 ec 0c             	sub    $0xc,%esp
  104049:	68 33 66 10 00       	push   $0x106633
  10404e:	e8 cd c8 ff ff       	call   100920 <console_puts>
  104053:	83 c4 10             	add    $0x10,%esp
  104056:	e9 44 fb ff ff       	jmp    103b9f <shell_run+0x60f>
  10405b:	89 c2                	mov    %eax,%edx
  10405d:	89 f1                	mov    %esi,%ecx
  10405f:	b8 b9 65 10 00       	mov    $0x1065b9,%eax
  104064:	e8 57 f4 ff ff       	call   1034c0 <fs_error>
  104069:	e9 42 f5 ff ff       	jmp    1035b0 <shell_run+0x20>
  10406e:	83 ec 0c             	sub    $0xc,%esp
  104071:	68 25 66 10 00       	push   $0x106625
  104076:	e8 a5 c8 ff ff       	call   100920 <console_puts>
  10407b:	83 c4 10             	add    $0x10,%esp
  10407e:	e9 2d f5 ff ff       	jmp    1035b0 <shell_run+0x20>
  104083:	83 ec 0c             	sub    $0xc,%esp
  104086:	68 10 66 10 00       	push   $0x106610
  10408b:	e8 90 c8 ff ff       	call   100920 <console_puts>
  104090:	83 c4 10             	add    $0x10,%esp
  104093:	e9 18 f5 ff ff       	jmp    1035b0 <shell_run+0x20>
  104098:	83 ec 0c             	sub    $0xc,%esp
  10409b:	68 fd 65 10 00       	push   $0x1065fd
  1040a0:	e8 7b c8 ff ff       	call   100920 <console_puts>
  1040a5:	83 c4 10             	add    $0x10,%esp
  1040a8:	e9 03 f5 ff ff       	jmp    1035b0 <shell_run+0x20>
  1040ad:	ba 9f 67 10 00       	mov    $0x10679f,%edx
  1040b2:	89 d8                	mov    %ebx,%eax
  1040b4:	e8 67 f2 ff ff       	call   103320 <streq>
  1040b9:	89 c7                	mov    %eax,%edi
  1040bb:	85 c0                	test   %eax,%eax
  1040bd:	74 1e                	je     1040dd <shell_run+0xb4d>
  1040bf:	80 3e 00             	cmpb   $0x0,(%esi)
  1040c2:	0f 85 9d 00 00 00    	jne    104165 <shell_run+0xbd5>
  1040c8:	83 ec 0c             	sub    $0xc,%esp
  1040cb:	68 44 66 10 00       	push   $0x106644
  1040d0:	e8 4b c8 ff ff       	call   100920 <console_puts>
  1040d5:	83 c4 10             	add    $0x10,%esp
  1040d8:	e9 d3 f4 ff ff       	jmp    1035b0 <shell_run+0x20>
  1040dd:	ba 60 66 10 00       	mov    $0x106660,%edx
  1040e2:	89 d8                	mov    %ebx,%eax
  1040e4:	e8 37 f2 ff ff       	call   103320 <streq>
  1040e9:	89 44 24 18          	mov    %eax,0x18(%esp)
  1040ed:	85 c0                	test   %eax,%eax
  1040ef:	0f 84 6e 02 00 00    	je     104363 <shell_run+0xdd3>
  1040f5:	31 c0                	xor    %eax,%eax
  1040f7:	89 7c 24 1c          	mov    %edi,0x1c(%esp)
  1040fb:	31 db                	xor    %ebx,%ebx
  1040fd:	31 c9                	xor    %ecx,%ecx
  1040ff:	89 44 24 10          	mov    %eax,0x10(%esp)
  104103:	89 5c 24 0c          	mov    %ebx,0xc(%esp)
  104107:	31 db                	xor    %ebx,%ebx
  104109:	80 3e 00             	cmpb   $0x0,(%esi)
  10410c:	75 15                	jne    104123 <shell_run+0xb93>
  10410e:	e9 2d 01 00 00       	jmp    104240 <shell_run+0xcb0>
  104113:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  104118:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10411f:	00 
  104120:	83 c6 01             	add    $0x1,%esi
  104123:	0f b6 16             	movzbl (%esi),%edx
  104126:	80 fa 20             	cmp    $0x20,%dl
  104129:	74 f5                	je     104120 <shell_run+0xb90>
  10412b:	84 d2                	test   %dl,%dl
  10412d:	0f 84 0d 01 00 00    	je     104240 <shell_run+0xcb0>
  104133:	89 f0                	mov    %esi,%eax
  104135:	80 fa 3e             	cmp    $0x3e,%dl
  104138:	75 0e                	jne    104148 <shell_run+0xbb8>
  10413a:	e9 c1 00 00 00       	jmp    104200 <shell_run+0xc70>
  10413f:	90                   	nop
  104140:	80 fa 3e             	cmp    $0x3e,%dl
  104143:	74 58                	je     10419d <shell_run+0xc0d>
  104145:	83 c0 01             	add    $0x1,%eax
  104148:	0f b6 10             	movzbl (%eax),%edx
  10414b:	f6 c2 df             	test   $0xdf,%dl
  10414e:	75 f0                	jne    104140 <shell_run+0xbb0>
  104150:	89 c7                	mov    %eax,%edi
  104152:	29 f7                	sub    %esi,%edi
  104154:	89 7c 24 14          	mov    %edi,0x14(%esp)
  104158:	80 fa 20             	cmp    $0x20,%dl
  10415b:	75 48                	jne    1041a5 <shell_run+0xc15>
  10415d:	c6 00 00             	movb   $0x0,(%eax)
  104160:	83 c0 01             	add    $0x1,%eax
  104163:	eb 40                	jmp    1041a5 <shell_run+0xc15>
  104165:	83 ec 0c             	sub    $0xc,%esp
  104168:	56                   	push   %esi
  104169:	e8 62 13 00 00       	call   1054d0 <vfs_delete>
  10416e:	83 c4 10             	add    $0x10,%esp
  104171:	85 c0                	test   %eax,%eax
  104173:	75 15                	jne    10418a <shell_run+0xbfa>
  104175:	83 ec 0c             	sub    $0xc,%esp
  104178:	68 56 66 10 00       	push   $0x106656
  10417d:	e8 9e c7 ff ff       	call   100920 <console_puts>
  104182:	83 c4 10             	add    $0x10,%esp
  104185:	e9 26 f4 ff ff       	jmp    1035b0 <shell_run+0x20>
  10418a:	89 c2                	mov    %eax,%edx
  10418c:	89 f1                	mov    %esi,%ecx
  10418e:	b8 9f 67 10 00       	mov    $0x10679f,%eax
  104193:	e8 28 f3 ff ff       	call   1034c0 <fs_error>
  104198:	e9 13 f4 ff ff       	jmp    1035b0 <shell_run+0x20>
  10419d:	89 c7                	mov    %eax,%edi
  10419f:	29 f7                	sub    %esi,%edi
  1041a1:	89 7c 24 14          	mov    %edi,0x14(%esp)
  1041a5:	83 7c 24 14 00       	cmpl   $0x0,0x14(%esp)
  1041aa:	0f 95 c2             	setne  %dl
  1041ad:	81 f9 fa 00 00 00    	cmp    $0xfa,%ecx
  1041b3:	7f 04                	jg     1041b9 <shell_run+0xc29>
  1041b5:	84 d2                	test   %dl,%dl
  1041b7:	75 0e                	jne    1041c7 <shell_run+0xc37>
  1041b9:	0f b6 d2             	movzbl %dl,%edx
  1041bc:	09 54 24 10          	or     %edx,0x10(%esp)
  1041c0:	89 c6                	mov    %eax,%esi
  1041c2:	e9 42 ff ff ff       	jmp    104109 <shell_run+0xb79>
  1041c7:	85 c9                	test   %ecx,%ecx
  1041c9:	74 0b                	je     1041d6 <shell_run+0xc46>
  1041cb:	c6 84 0c a4 00 00 00 	movb   $0x20,0xa4(%esp,%ecx,1)
  1041d2:	20 
  1041d3:	83 c1 01             	add    $0x1,%ecx
  1041d6:	31 ff                	xor    %edi,%edi
  1041d8:	eb 15                	jmp    1041ef <shell_run+0xc5f>
  1041da:	84 d2                	test   %dl,%dl
  1041dc:	74 db                	je     1041b9 <shell_run+0xc29>
  1041de:	0f b6 14 3e          	movzbl (%esi,%edi,1),%edx
  1041e2:	83 c1 01             	add    $0x1,%ecx
  1041e5:	83 c7 01             	add    $0x1,%edi
  1041e8:	88 94 0c a3 00 00 00 	mov    %dl,0xa3(%esp,%ecx,1)
  1041ef:	39 7c 24 14          	cmp    %edi,0x14(%esp)
  1041f3:	0f 9f c2             	setg   %dl
  1041f6:	81 f9 fb 00 00 00    	cmp    $0xfb,%ecx
  1041fc:	75 dc                	jne    1041da <shell_run+0xc4a>
  1041fe:	eb b9                	jmp    1041b9 <shell_run+0xc29>
  104200:	80 7e 01 3e          	cmpb   $0x3e,0x1(%esi)
  104204:	0f 84 8e 02 00 00    	je     104498 <shell_run+0xf08>
  10420a:	8b 44 24 18          	mov    0x18(%esp),%eax
  10420e:	8d 5e 01             	lea    0x1(%esi),%ebx
  104211:	89 44 24 0c          	mov    %eax,0xc(%esp)
  104215:	eb 04                	jmp    10421b <shell_run+0xc8b>
  104217:	90                   	nop
  104218:	83 c3 01             	add    $0x1,%ebx
  10421b:	80 3b 20             	cmpb   $0x20,(%ebx)
  10421e:	74 f8                	je     104218 <shell_run+0xc88>
  104220:	89 d8                	mov    %ebx,%eax
  104222:	eb 03                	jmp    104227 <shell_run+0xc97>
  104224:	83 c0 01             	add    $0x1,%eax
  104227:	0f b6 10             	movzbl (%eax),%edx
  10422a:	f6 c2 df             	test   $0xdf,%dl
  10422d:	75 f5                	jne    104224 <shell_run+0xc94>
  10422f:	84 d2                	test   %dl,%dl
  104231:	74 8d                	je     1041c0 <shell_run+0xc30>
  104233:	c6 00 00             	movb   $0x0,(%eax)
  104236:	83 c0 01             	add    $0x1,%eax
  104239:	89 c6                	mov    %eax,%esi
  10423b:	e9 c9 fe ff ff       	jmp    104109 <shell_run+0xb79>
  104240:	c6 84 0c a4 00 00 00 	movb   $0x0,0xa4(%esp,%ecx,1)
  104247:	00 
  104248:	8b 7c 24 1c          	mov    0x1c(%esp),%edi
  10424c:	83 7c 24 10 00       	cmpl   $0x0,0x10(%esp)
  104251:	0f 85 1b 02 00 00    	jne    104472 <shell_run+0xee2>
  104257:	83 7c 24 0c 00       	cmpl   $0x0,0xc(%esp)
  10425c:	0f 84 01 02 00 00    	je     104463 <shell_run+0xed3>
  104262:	85 db                	test   %ebx,%ebx
  104264:	0f 84 1a 01 00 00    	je     104384 <shell_run+0xdf4>
  10426a:	31 c0                	xor    %eax,%eax
  10426c:	80 3b 00             	cmpb   $0x0,(%ebx)
  10426f:	75 12                	jne    104283 <shell_run+0xcf3>
  104271:	e9 0e 01 00 00       	jmp    104384 <shell_run+0xdf4>
  104276:	66 90                	xchg   %ax,%ax
  104278:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10427f:	00 
  104280:	83 c0 01             	add    $0x1,%eax
  104283:	80 3c 03 00          	cmpb   $0x0,(%ebx,%eax,1)
  104287:	75 f7                	jne    104280 <shell_run+0xcf0>
  104289:	83 f8 1f             	cmp    $0x1f,%eax
  10428c:	0f 8f 37 02 00 00    	jg     1044c9 <shell_run+0xf39>
  104292:	89 4c 24 10          	mov    %ecx,0x10(%esp)
  104296:	be fe 00 00 00       	mov    $0xfe,%esi
  10429b:	e8 80 e5 ff ff       	call   102820 <perm_get_level>
  1042a0:	8b 4c 24 10          	mov    0x10(%esp),%ecx
  1042a4:	81 f9 fe 00 00 00    	cmp    $0xfe,%ecx
  1042aa:	0f 4e f1             	cmovle %ecx,%esi
  1042ad:	85 c0                	test   %eax,%eax
  1042af:	75 21                	jne    1042d2 <shell_run+0xd42>
  1042b1:	e9 f2 01 00 00       	jmp    1044a8 <shell_run+0xf18>
  1042b6:	66 90                	xchg   %ax,%ax
  1042b8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1042bf:	00 
  1042c0:	0f b6 84 3c a4 00 00 	movzbl 0xa4(%esp,%edi,1),%eax
  1042c7:	00 
  1042c8:	88 84 3c a0 02 00 00 	mov    %al,0x2a0(%esp,%edi,1)
  1042cf:	83 c7 01             	add    $0x1,%edi
  1042d2:	39 fe                	cmp    %edi,%esi
  1042d4:	7f ea                	jg     1042c0 <shell_run+0xd30>
  1042d6:	c6 84 34 a0 02 00 00 	movb   $0xa,0x2a0(%esp,%esi,1)
  1042dd:	0a 
  1042de:	83 ec 0c             	sub    $0xc,%esp
  1042e1:	53                   	push   %ebx
  1042e2:	e8 f9 0d 00 00       	call   1050e0 <vfs_resolve>
  1042e7:	89 44 24 30          	mov    %eax,0x30(%esp)
  1042eb:	83 c4 10             	add    $0x10,%esp
  1042ee:	85 c0                	test   %eax,%eax
  1042f0:	0f 84 41 01 00 00    	je     104437 <shell_run+0xea7>
  1042f6:	8b 44 24 20          	mov    0x20(%esp),%eax
  1042fa:	83 c6 01             	add    $0x1,%esi
  1042fd:	83 7c 24 0c 02       	cmpl   $0x2,0xc(%esp)
  104302:	0f 84 0c 01 00 00    	je     104414 <shell_run+0xe84>
  104308:	57                   	push   %edi
  104309:	56                   	push   %esi
  10430a:	8d bc 24 a8 02 00 00 	lea    0x2a8(%esp),%edi
  104311:	57                   	push   %edi
  104312:	50                   	push   %eax
  104313:	e8 c8 12 00 00       	call   1055e0 <vfs_write>
  104318:	83 c4 10             	add    $0x10,%esp
  10431b:	89 c2                	mov    %eax,%edx
  10431d:	b8 22 64 10 00       	mov    $0x106422,%eax
  104322:	85 d2                	test   %edx,%edx
  104324:	0f 85 a3 00 00 00    	jne    1043cd <shell_run+0xe3d>
  10432a:	83 ec 0c             	sub    $0xc,%esp
  10432d:	50                   	push   %eax
  10432e:	e8 ed c5 ff ff       	call   100920 <console_puts>
  104333:	89 34 24             	mov    %esi,(%esp)
  104336:	e8 75 c6 ff ff       	call   1009b0 <console_put_dec>
  10433b:	c7 04 24 80 66 10 00 	movl   $0x106680,(%esp)
  104342:	e8 d9 c5 ff ff       	call   100920 <console_puts>
  104347:	89 1c 24             	mov    %ebx,(%esp)
  10434a:	e8 d1 c5 ff ff       	call   100920 <console_puts>
  10434f:	c7 04 24 4f 60 10 00 	movl   $0x10604f,(%esp)
  104356:	e8 c5 c5 ff ff       	call   100920 <console_puts>
  10435b:	83 c4 10             	add    $0x10,%esp
  10435e:	e9 4d f2 ff ff       	jmp    1035b0 <shell_run+0x20>
  104363:	ba 8b 66 10 00       	mov    $0x10668b,%edx
  104368:	89 d8                	mov    %ebx,%eax
  10436a:	e8 b1 ef ff ff       	call   103320 <streq>
  10436f:	85 c0                	test   %eax,%eax
  104371:	74 26                	je     104399 <shell_run+0xe09>
  104373:	83 ec 0c             	sub    $0xc,%esp
  104376:	56                   	push   %esi
  104377:	e8 84 ec ff ff       	call   103000 <proc_spawn_user>
  10437c:	83 c4 10             	add    $0x10,%esp
  10437f:	e9 2c f2 ff ff       	jmp    1035b0 <shell_run+0x20>
  104384:	83 ec 0c             	sub    $0xc,%esp
  104387:	68 65 66 10 00       	push   $0x106665
  10438c:	e8 8f c5 ff ff       	call   100920 <console_puts>
  104391:	83 c4 10             	add    $0x10,%esp
  104394:	e9 17 f2 ff ff       	jmp    1035b0 <shell_run+0x20>
  104399:	ba 90 66 10 00       	mov    $0x106690,%edx
  10439e:	89 d8                	mov    %ebx,%eax
  1043a0:	e8 7b ef ff ff       	call   103320 <streq>
  1043a5:	85 c0                	test   %eax,%eax
  1043a7:	74 0a                	je     1043b3 <shell_run+0xe23>
  1043a9:	e8 62 ed ff ff       	call   103110 <proc_list>
  1043ae:	e9 fd f1 ff ff       	jmp    1035b0 <shell_run+0x20>
  1043b3:	ba 93 66 10 00       	mov    $0x106693,%edx
  1043b8:	89 d8                	mov    %ebx,%eax
  1043ba:	e8 61 ef ff ff       	call   103320 <streq>
  1043bf:	85 c0                	test   %eax,%eax
  1043c1:	74 1b                	je     1043de <shell_run+0xe4e>
  1043c3:	e8 b8 be ff ff       	call   100280 <ata_scan>
  1043c8:	e9 e3 f1 ff ff       	jmp    1035b0 <shell_run+0x20>
  1043cd:	89 d9                	mov    %ebx,%ecx
  1043cf:	b8 60 66 10 00       	mov    $0x106660,%eax
  1043d4:	e8 e7 f0 ff ff       	call   1034c0 <fs_error>
  1043d9:	e9 d2 f1 ff ff       	jmp    1035b0 <shell_run+0x20>
  1043de:	ba 97 66 10 00       	mov    $0x106697,%edx
  1043e3:	89 d8                	mov    %ebx,%eax
  1043e5:	e8 36 ef ff ff       	call   103320 <streq>
  1043ea:	89 44 24 10          	mov    %eax,0x10(%esp)
  1043ee:	85 c0                	test   %eax,%eax
  1043f0:	0f 84 16 01 00 00    	je     10450c <shell_run+0xf7c>
  1043f6:	80 3e 00             	cmpb   $0x0,(%esi)
  1043f9:	0f 85 df 00 00 00    	jne    1044de <shell_run+0xf4e>
  1043ff:	83 ec 0c             	sub    $0xc,%esp
  104402:	68 9f 66 10 00       	push   $0x10669f
  104407:	e8 14 c5 ff ff       	call   100920 <console_puts>
  10440c:	83 c4 10             	add    $0x10,%esp
  10440f:	e9 9c f1 ff ff       	jmp    1035b0 <shell_run+0x20>
  104414:	52                   	push   %edx
  104415:	56                   	push   %esi
  104416:	8d bc 24 a8 02 00 00 	lea    0x2a8(%esp),%edi
  10441d:	57                   	push   %edi
  10441e:	50                   	push   %eax
  10441f:	e8 1c 13 00 00       	call   105740 <vfs_append>
  104424:	83 c4 10             	add    $0x10,%esp
  104427:	89 c2                	mov    %eax,%edx
  104429:	85 c0                	test   %eax,%eax
  10442b:	75 a0                	jne    1043cd <shell_run+0xe3d>
  10442d:	b8 18 64 10 00       	mov    $0x106418,%eax
  104432:	e9 f3 fe ff ff       	jmp    10432a <shell_run+0xd9a>
  104437:	51                   	push   %ecx
  104438:	8d 44 24 24          	lea    0x24(%esp),%eax
  10443c:	50                   	push   %eax
  10443d:	6a 00                	push   $0x0
  10443f:	53                   	push   %ebx
  104440:	e8 8b 0e 00 00       	call   1052d0 <vfs_create>
  104445:	83 c4 10             	add    $0x10,%esp
  104448:	85 c0                	test   %eax,%eax
  10444a:	0f 84 a6 fe ff ff    	je     1042f6 <shell_run+0xd66>
  104450:	89 c2                	mov    %eax,%edx
  104452:	89 d9                	mov    %ebx,%ecx
  104454:	b8 60 66 10 00       	mov    $0x106660,%eax
  104459:	e8 62 f0 ff ff       	call   1034c0 <fs_error>
  10445e:	e9 4d f1 ff ff       	jmp    1035b0 <shell_run+0x20>
  104463:	83 ec 0c             	sub    $0xc,%esp
  104466:	8d 84 24 b0 00 00 00 	lea    0xb0(%esp),%eax
  10446d:	e9 5d f6 ff ff       	jmp    103acf <shell_run+0x53f>
  104472:	89 4c 24 10          	mov    %ecx,0x10(%esp)
  104476:	83 ec 0c             	sub    $0xc,%esp
  104479:	6a 07                	push   $0x7
  10447b:	e8 d0 c3 ff ff       	call   100850 <console_putc>
  104480:	c7 04 24 fc 71 10 00 	movl   $0x1071fc,(%esp)
  104487:	e8 94 c4 ff ff       	call   100920 <console_puts>
  10448c:	83 c4 10             	add    $0x10,%esp
  10448f:	8b 4c 24 10          	mov    0x10(%esp),%ecx
  104493:	e9 bf fd ff ff       	jmp    104257 <shell_run+0xcc7>
  104498:	c7 44 24 0c 02 00 00 	movl   $0x2,0xc(%esp)
  10449f:	00 
  1044a0:	8d 5e 02             	lea    0x2(%esi),%ebx
  1044a3:	e9 73 fd ff ff       	jmp    10421b <shell_run+0xc8b>
  1044a8:	83 ec 0c             	sub    $0xc,%esp
  1044ab:	68 48 72 10 00       	push   $0x107248
  1044b0:	e8 6b c4 ff ff       	call   100920 <console_puts>
  1044b5:	89 da                	mov    %ebx,%edx
  1044b7:	b8 60 66 10 00       	mov    $0x106660,%eax
  1044bc:	e8 bf ee ff ff       	call   103380 <audit_denied>
  1044c1:	83 c4 10             	add    $0x10,%esp
  1044c4:	e9 e7 f0 ff ff       	jmp    1035b0 <shell_run+0x20>
  1044c9:	83 ec 0c             	sub    $0xc,%esp
  1044cc:	68 24 72 10 00       	push   $0x107224
  1044d1:	e8 4a c4 ff ff       	call   100920 <console_puts>
  1044d6:	83 c4 10             	add    $0x10,%esp
  1044d9:	e9 d2 f0 ff ff       	jmp    1035b0 <shell_run+0x20>
  1044de:	31 c0                	xor    %eax,%eax
  1044e0:	eb 12                	jmp    1044f4 <shell_run+0xf64>
  1044e2:	8d 4a d0             	lea    -0x30(%edx),%ecx
  1044e5:	80 f9 09             	cmp    $0x9,%cl
  1044e8:	77 74                	ja     10455e <shell_run+0xfce>
  1044ea:	6b c0 0a             	imul   $0xa,%eax,%eax
  1044ed:	83 c6 01             	add    $0x1,%esi
  1044f0:	8d 44 10 d0          	lea    -0x30(%eax,%edx,1),%eax
  1044f4:	0f be 16             	movsbl (%esi),%edx
  1044f7:	84 d2                	test   %dl,%dl
  1044f9:	75 e7                	jne    1044e2 <shell_run+0xf52>
  1044fb:	83 ec 0c             	sub    $0xc,%esp
  1044fe:	50                   	push   %eax
  1044ff:	e8 2c c1 ff ff       	call   100630 <ata_dump_lba>
  104504:	83 c4 10             	add    $0x10,%esp
  104507:	e9 a4 f0 ff ff       	jmp    1035b0 <shell_run+0x20>
  10450c:	ba b5 66 10 00       	mov    $0x1066b5,%edx
  104511:	89 d8                	mov    %ebx,%eax
  104513:	e8 08 ee ff ff       	call   103320 <streq>
  104518:	85 c0                	test   %eax,%eax
  10451a:	0f 85 04 01 00 00    	jne    104624 <shell_run+0x1094>
  104520:	ba 66 67 10 00       	mov    $0x106766,%edx
  104525:	89 d8                	mov    %ebx,%eax
  104527:	e8 f4 ed ff ff       	call   103320 <streq>
  10452c:	85 c0                	test   %eax,%eax
  10452e:	74 75                	je     1045a5 <shell_run+0x1015>
  104530:	ba 6c 67 10 00       	mov    $0x10676c,%edx
  104535:	89 f0                	mov    %esi,%eax
  104537:	e8 e4 ed ff ff       	call   103320 <streq>
  10453c:	85 c0                	test   %eax,%eax
  10453e:	74 33                	je     104573 <shell_run+0xfe3>
  104540:	83 ec 0c             	sub    $0xc,%esp
  104543:	6a 01                	push   $0x1
  104545:	e8 d6 dd ff ff       	call   102320 <input_set_source>
  10454a:	c7 04 24 73 67 10 00 	movl   $0x106773,(%esp)
  104551:	e8 ca c3 ff ff       	call   100920 <console_puts>
  104556:	83 c4 10             	add    $0x10,%esp
  104559:	e9 52 f0 ff ff       	jmp    1035b0 <shell_run+0x20>
  10455e:	83 ec 0c             	sub    $0xc,%esp
  104561:	68 bc 67 10 00       	push   $0x1067bc
  104566:	e8 b5 c3 ff ff       	call   100920 <console_puts>
  10456b:	83 c4 10             	add    $0x10,%esp
  10456e:	e9 3d f0 ff ff       	jmp    1035b0 <shell_run+0x20>
  104573:	ba 8f 67 10 00       	mov    $0x10678f,%edx
  104578:	89 f0                	mov    %esi,%eax
  10457a:	e8 a1 ed ff ff       	call   103320 <streq>
  10457f:	85 c0                	test   %eax,%eax
  104581:	0f 84 c8 00 00 00    	je     10464f <shell_run+0x10bf>
  104587:	83 ec 0c             	sub    $0xc,%esp
  10458a:	6a 02                	push   $0x2
  10458c:	e8 8f dd ff ff       	call   102320 <input_set_source>
  104591:	c7 04 24 e4 72 10 00 	movl   $0x1072e4,(%esp)
  104598:	e8 83 c3 ff ff       	call   100920 <console_puts>
  10459d:	83 c4 10             	add    $0x10,%esp
  1045a0:	e9 0b f0 ff ff       	jmp    1035b0 <shell_run+0x20>
  1045a5:	ba 9d 67 10 00       	mov    $0x10679d,%edx
  1045aa:	89 d8                	mov    %ebx,%eax
  1045ac:	e8 6f ed ff ff       	call   103320 <streq>
  1045b1:	85 c0                	test   %eax,%eax
  1045b3:	0f 84 16 01 00 00    	je     1046cf <shell_run+0x113f>
  1045b9:	ba d3 62 10 00       	mov    $0x1062d3,%edx
  1045be:	89 f0                	mov    %esi,%eax
  1045c0:	e8 5b ed ff ff       	call   103320 <streq>
  1045c5:	85 c0                	test   %eax,%eax
  1045c7:	0f 85 b4 00 00 00    	jne    104681 <shell_run+0x10f1>
  1045cd:	ba 8b 66 10 00       	mov    $0x10668b,%edx
  1045d2:	89 f0                	mov    %esi,%eax
  1045d4:	e8 47 ed ff ff       	call   103320 <streq>
  1045d9:	85 c0                	test   %eax,%eax
  1045db:	b8 01 00 00 00       	mov    $0x1,%eax
  1045e0:	0f 84 a2 00 00 00    	je     104688 <shell_run+0x10f8>
  1045e6:	83 ec 0c             	sub    $0xc,%esp
  1045e9:	50                   	push   %eax
  1045ea:	e8 c1 e2 ff ff       	call   1028b0 <perm_set_level>
  1045ef:	c7 04 24 a8 67 10 00 	movl   $0x1067a8,(%esp)
  1045f6:	e8 25 c3 ff ff       	call   100920 <console_puts>
  1045fb:	e8 20 e2 ff ff       	call   102820 <perm_get_level>
  104600:	89 04 24             	mov    %eax,(%esp)
  104603:	e8 b8 df ff ff       	call   1025c0 <perm_level_name>
  104608:	89 04 24             	mov    %eax,(%esp)
  10460b:	e8 10 c3 ff ff       	call   100920 <console_puts>
  104610:	c7 04 24 4f 60 10 00 	movl   $0x10604f,(%esp)
  104617:	e8 04 c3 ff ff       	call   100920 <console_puts>
  10461c:	83 c4 10             	add    $0x10,%esp
  10461f:	e9 8c ef ff ff       	jmp    1035b0 <shell_run+0x20>
  104624:	89 f2                	mov    %esi,%edx
  104626:	eb 03                	jmp    10462b <shell_run+0x109b>
  104628:	83 c2 01             	add    $0x1,%edx
  10462b:	0f b6 02             	movzbl (%edx),%eax
  10462e:	a8 df                	test   $0xdf,%al
  104630:	75 f6                	jne    104628 <shell_run+0x1098>
  104632:	84 c0                	test   %al,%al
  104634:	0f 85 f2 00 00 00    	jne    10472c <shell_run+0x119c>
  10463a:	83 ec 0c             	sub    $0xc,%esp
  10463d:	68 be 66 10 00       	push   $0x1066be
  104642:	e8 d9 c2 ff ff       	call   100920 <console_puts>
  104647:	83 c4 10             	add    $0x10,%esp
  10464a:	e9 61 ef ff ff       	jmp    1035b0 <shell_run+0x20>
  10464f:	ba 98 67 10 00       	mov    $0x106798,%edx
  104654:	89 f0                	mov    %esi,%eax
  104656:	e8 c5 ec ff ff       	call   103320 <streq>
  10465b:	85 c0                	test   %eax,%eax
  10465d:	0f 84 b4 00 00 00    	je     104717 <shell_run+0x1187>
  104663:	83 ec 0c             	sub    $0xc,%esp
  104666:	6a 03                	push   $0x3
  104668:	e8 b3 dc ff ff       	call   102320 <input_set_source>
  10466d:	c7 04 24 58 73 10 00 	movl   $0x107358,(%esp)
  104674:	e8 a7 c2 ff ff       	call   100920 <console_puts>
  104679:	83 c4 10             	add    $0x10,%esp
  10467c:	e9 2f ef ff ff       	jmp    1035b0 <shell_run+0x20>
  104681:	31 c0                	xor    %eax,%eax
  104683:	e9 5e ff ff ff       	jmp    1045e6 <shell_run+0x1056>
  104688:	ba a2 67 10 00       	mov    $0x1067a2,%edx
  10468d:	89 f0                	mov    %esi,%eax
  10468f:	e8 8c ec ff ff       	call   103320 <streq>
  104694:	85 c0                	test   %eax,%eax
  104696:	b8 02 00 00 00       	mov    $0x2,%eax
  10469b:	0f 85 45 ff ff ff    	jne    1045e6 <shell_run+0x1056>
  1046a1:	ba c8 62 10 00       	mov    $0x1062c8,%edx
  1046a6:	89 f0                	mov    %esi,%eax
  1046a8:	e8 73 ec ff ff       	call   103320 <streq>
  1046ad:	85 c0                	test   %eax,%eax
  1046af:	b8 03 00 00 00       	mov    $0x3,%eax
  1046b4:	0f 85 2c ff ff ff    	jne    1045e6 <shell_run+0x1056>
  1046ba:	83 ec 0c             	sub    $0xc,%esp
  1046bd:	68 d0 73 10 00       	push   $0x1073d0
  1046c2:	e8 59 c2 ff ff       	call   100920 <console_puts>
  1046c7:	83 c4 10             	add    $0x10,%esp
  1046ca:	e9 e1 ee ff ff       	jmp    1035b0 <shell_run+0x20>
  1046cf:	ba bc 62 10 00       	mov    $0x1062bc,%edx
  1046d4:	89 d8                	mov    %ebx,%eax
  1046d6:	e8 45 ec ff ff       	call   103320 <streq>
  1046db:	85 c0                	test   %eax,%eax
  1046dd:	0f 84 de 00 00 00    	je     1047c1 <shell_run+0x1231>
  1046e3:	80 3e 00             	cmpb   $0x0,(%esi)
  1046e6:	0f 84 c0 00 00 00    	je     1047ac <shell_run+0x121c>
  1046ec:	83 ec 0c             	sub    $0xc,%esp
  1046ef:	56                   	push   %esi
  1046f0:	e8 6b e3 ff ff       	call   102a60 <perm_unlock_superroot>
  1046f5:	83 c4 10             	add    $0x10,%esp
  1046f8:	85 c0                	test   %eax,%eax
  1046fa:	0f 85 82 00 00 00    	jne    104782 <shell_run+0x11f2>
  104700:	83 ec 0c             	sub    $0xc,%esp
  104703:	68 20 74 10 00       	push   $0x107420
  104708:	e8 13 c2 ff ff       	call   100920 <console_puts>
  10470d:	e8 fe e0 ff ff       	call   102810 <perm_hotswap_policy_text>
  104712:	e9 f1 fe ff ff       	jmp    104608 <shell_run+0x1078>
  104717:	83 ec 0c             	sub    $0xc,%esp
  10471a:	68 7c 73 10 00       	push   $0x10737c
  10471f:	e8 fc c1 ff ff       	call   100920 <console_puts>
  104724:	83 c4 10             	add    $0x10,%esp
  104727:	e9 84 ee ff ff       	jmp    1035b0 <shell_run+0x20>
  10472c:	c6 02 00             	movb   $0x0,(%edx)
  10472f:	89 f3                	mov    %esi,%ebx
  104731:	31 ff                	xor    %edi,%edi
  104733:	eb 12                	jmp    104747 <shell_run+0x11b7>
  104735:	8d 48 d0             	lea    -0x30(%eax),%ecx
  104738:	80 f9 09             	cmp    $0x9,%cl
  10473b:	77 5a                	ja     104797 <shell_run+0x1207>
  10473d:	6b ff 0a             	imul   $0xa,%edi,%edi
  104740:	83 c3 01             	add    $0x1,%ebx
  104743:	8d 7c 07 d0          	lea    -0x30(%edi,%eax,1),%edi
  104747:	0f be 03             	movsbl (%ebx),%eax
  10474a:	84 c0                	test   %al,%al
  10474c:	75 e7                	jne    104735 <shell_run+0x11a5>
  10474e:	80 3e 00             	cmpb   $0x0,(%esi)
  104751:	74 44                	je     104797 <shell_run+0x1207>
  104753:	85 ff                	test   %edi,%edi
  104755:	74 40                	je     104797 <shell_run+0x1207>
  104757:	81 ff e7 03 00 00    	cmp    $0x3e7,%edi
  10475d:	0f 86 ce 00 00 00    	jbe    104831 <shell_run+0x12a1>
  104763:	80 7a 01 00          	cmpb   $0x0,0x1(%edx)
  104767:	0f 85 82 00 00 00    	jne    1047ef <shell_run+0x125f>
  10476d:	83 ec 0c             	sub    $0xc,%esp
  104770:	68 dc 66 10 00       	push   $0x1066dc
  104775:	e8 a6 c1 ff ff       	call   100920 <console_puts>
  10477a:	83 c4 10             	add    $0x10,%esp
  10477d:	e9 2e ee ff ff       	jmp    1035b0 <shell_run+0x20>
  104782:	83 ec 0c             	sub    $0xc,%esp
  104785:	68 64 74 10 00       	push   $0x107464
  10478a:	e8 91 c1 ff ff       	call   100920 <console_puts>
  10478f:	83 c4 10             	add    $0x10,%esp
  104792:	e9 19 ee ff ff       	jmp    1035b0 <shell_run+0x20>
  104797:	83 ec 0c             	sub    $0xc,%esp
  10479a:	68 84 72 10 00       	push   $0x107284
  10479f:	e8 7c c1 ff ff       	call   100920 <console_puts>
  1047a4:	83 c4 10             	add    $0x10,%esp
  1047a7:	e9 04 ee ff ff       	jmp    1035b0 <shell_run+0x20>
  1047ac:	83 ec 0c             	sub    $0xc,%esp
  1047af:	68 fc 73 10 00       	push   $0x1073fc
  1047b4:	e8 67 c1 ff ff       	call   100920 <console_puts>
  1047b9:	83 c4 10             	add    $0x10,%esp
  1047bc:	e9 ef ed ff ff       	jmp    1035b0 <shell_run+0x20>
  1047c1:	ba cd 62 10 00       	mov    $0x1062cd,%edx
  1047c6:	89 d8                	mov    %ebx,%eax
  1047c8:	e8 53 eb ff ff       	call   103320 <streq>
  1047cd:	85 c0                	test   %eax,%eax
  1047cf:	74 75                	je     104846 <shell_run+0x12b6>
  1047d1:	83 ec 0c             	sub    $0xc,%esp
  1047d4:	6a 00                	push   $0x0
  1047d6:	e8 d5 e0 ff ff       	call   1028b0 <perm_set_level>
  1047db:	c7 04 24 9c 74 10 00 	movl   $0x10749c,(%esp)
  1047e2:	e8 39 c1 ff ff       	call   100920 <console_puts>
  1047e7:	83 c4 10             	add    $0x10,%esp
  1047ea:	e9 c1 ed ff ff       	jmp    1035b0 <shell_run+0x20>
  1047ef:	89 54 24 0c          	mov    %edx,0xc(%esp)
  1047f3:	83 ec 0c             	sub    $0xc,%esp
  1047f6:	68 00 02 00 00       	push   $0x200
  1047fb:	e8 b0 d4 ff ff       	call   101cb0 <kmalloc>
  104800:	c7 04 24 00 02 00 00 	movl   $0x200,(%esp)
  104807:	89 c3                	mov    %eax,%ebx
  104809:	e8 a2 d4 ff ff       	call   101cb0 <kmalloc>
  10480e:	83 c4 10             	add    $0x10,%esp
  104811:	89 c6                	mov    %eax,%esi
  104813:	85 db                	test   %ebx,%ebx
  104815:	0f 84 88 00 00 00    	je     1048a3 <shell_run+0x1313>
  10481b:	31 c0                	xor    %eax,%eax
  10481d:	85 f6                	test   %esi,%esi
  10481f:	8b 54 24 0c          	mov    0xc(%esp),%edx
  104823:	74 7e                	je     1048a3 <shell_run+0x1313>
  104825:	80 7c 02 01 00       	cmpb   $0x0,0x1(%edx,%eax,1)
  10482a:	74 2f                	je     10485b <shell_run+0x12cb>
  10482c:	83 c0 01             	add    $0x1,%eax
  10482f:	eb f4                	jmp    104825 <shell_run+0x1295>
  104831:	83 ec 0c             	sub    $0xc,%esp
  104834:	68 b0 72 10 00       	push   $0x1072b0
  104839:	e8 e2 c0 ff ff       	call   100920 <console_puts>
  10483e:	83 c4 10             	add    $0x10,%esp
  104841:	e9 6a ed ff ff       	jmp    1035b0 <shell_run+0x20>
  104846:	83 ec 0c             	sub    $0xc,%esp
  104849:	68 e8 74 10 00       	push   $0x1074e8
  10484e:	e8 cd c0 ff ff       	call   100920 <console_puts>
  104853:	83 c4 10             	add    $0x10,%esp
  104856:	e9 55 ed ff ff       	jmp    1035b0 <shell_run+0x20>
  10485b:	b9 ff 01 00 00       	mov    $0x1ff,%ecx
  104860:	39 c8                	cmp    %ecx,%eax
  104862:	0f 4e c8             	cmovle %eax,%ecx
  104865:	8b 44 24 10          	mov    0x10(%esp),%eax
  104869:	89 4c 24 0c          	mov    %ecx,0xc(%esp)
  10486d:	c6 04 03 00          	movb   $0x0,(%ebx,%eax,1)
  104871:	83 c0 01             	add    $0x1,%eax
  104874:	3d 00 02 00 00       	cmp    $0x200,%eax
  104879:	75 f2                	jne    10486d <shell_run+0x12dd>
  10487b:	8b 44 24 0c          	mov    0xc(%esp),%eax
  10487f:	89 5c 24 10          	mov    %ebx,0x10(%esp)
  104883:	83 c2 01             	add    $0x1,%edx
  104886:	8d 0c 03             	lea    (%ebx,%eax,1),%ecx
  104889:	89 d8                	mov    %ebx,%eax
  10488b:	89 4c 24 14          	mov    %ecx,0x14(%esp)
  10488f:	3b 44 24 14          	cmp    0x14(%esp),%eax
  104893:	74 47                	je     1048dc <shell_run+0x134c>
  104895:	0f b6 0a             	movzbl (%edx),%ecx
  104898:	83 c0 01             	add    $0x1,%eax
  10489b:	83 c2 01             	add    $0x1,%edx
  10489e:	88 48 ff             	mov    %cl,-0x1(%eax)
  1048a1:	eb ec                	jmp    10488f <shell_run+0x12ff>
  1048a3:	83 ec 0c             	sub    $0xc,%esp
  1048a6:	68 f2 66 10 00       	push   $0x1066f2
  1048ab:	e8 70 c0 ff ff       	call   100920 <console_puts>
  1048b0:	83 c4 10             	add    $0x10,%esp
  1048b3:	85 db                	test   %ebx,%ebx
  1048b5:	74 0c                	je     1048c3 <shell_run+0x1333>
  1048b7:	83 ec 0c             	sub    $0xc,%esp
  1048ba:	53                   	push   %ebx
  1048bb:	e8 b0 d4 ff ff       	call   101d70 <kfree>
  1048c0:	83 c4 10             	add    $0x10,%esp
  1048c3:	85 f6                	test   %esi,%esi
  1048c5:	0f 84 e5 ec ff ff    	je     1035b0 <shell_run+0x20>
  1048cb:	83 ec 0c             	sub    $0xc,%esp
  1048ce:	56                   	push   %esi
  1048cf:	e8 9c d4 ff ff       	call   101d70 <kfree>
  1048d4:	83 c4 10             	add    $0x10,%esp
  1048d7:	e9 d4 ec ff ff       	jmp    1035b0 <shell_run+0x20>
  1048dc:	51                   	push   %ecx
  1048dd:	51                   	push   %ecx
  1048de:	53                   	push   %ebx
  1048df:	57                   	push   %edi
  1048e0:	e8 7b bc ff ff       	call   100560 <ata_write_lba>
  1048e5:	83 c4 10             	add    $0x10,%esp
  1048e8:	85 c0                	test   %eax,%eax
  1048ea:	74 29                	je     104915 <shell_run+0x1385>
  1048ec:	83 ec 0c             	sub    $0xc,%esp
  1048ef:	68 0b 67 10 00       	push   $0x10670b
  1048f4:	e8 27 c0 ff ff       	call   100920 <console_puts>
  1048f9:	83 c4 10             	add    $0x10,%esp
  1048fc:	83 ec 0c             	sub    $0xc,%esp
  1048ff:	53                   	push   %ebx
  104900:	e8 6b d4 ff ff       	call   101d70 <kfree>
  104905:	89 34 24             	mov    %esi,(%esp)
  104908:	e8 63 d4 ff ff       	call   101d70 <kfree>
  10490d:	83 c4 10             	add    $0x10,%esp
  104910:	e9 9b ec ff ff       	jmp    1035b0 <shell_run+0x20>
  104915:	52                   	push   %edx
  104916:	52                   	push   %edx
  104917:	56                   	push   %esi
  104918:	57                   	push   %edi
  104919:	e8 92 bb ff ff       	call   1004b0 <ata_read_lba>
  10491e:	83 c4 10             	add    $0x10,%esp
  104921:	85 c0                	test   %eax,%eax
  104923:	74 12                	je     104937 <shell_run+0x13a7>
  104925:	83 ec 0c             	sub    $0xc,%esp
  104928:	68 22 67 10 00       	push   $0x106722
  10492d:	e8 ee bf ff ff       	call   100920 <console_puts>
  104932:	83 c4 10             	add    $0x10,%esp
  104935:	eb c5                	jmp    1048fc <shell_run+0x136c>
  104937:	8b 4c 24 0c          	mov    0xc(%esp),%ecx
  10493b:	89 f0                	mov    %esi,%eax
  10493d:	8d 14 0e             	lea    (%esi,%ecx,1),%edx
  104940:	89 54 24 14          	mov    %edx,0x14(%esp)
  104944:	3b 44 24 14          	cmp    0x14(%esp),%eax
  104948:	74 18                	je     104962 <shell_run+0x13d2>
  10494a:	8b 54 24 10          	mov    0x10(%esp),%edx
  10494e:	0f b6 08             	movzbl (%eax),%ecx
  104951:	83 c0 01             	add    $0x1,%eax
  104954:	83 44 24 10 01       	addl   $0x1,0x10(%esp)
  104959:	0f b6 12             	movzbl (%edx),%edx
  10495c:	38 ca                	cmp    %cl,%dl
  10495e:	74 e4                	je     104944 <shell_run+0x13b4>
  104960:	eb c3                	jmp    104925 <shell_run+0x1395>
  104962:	83 ec 0c             	sub    $0xc,%esp
  104965:	68 3d 67 10 00       	push   $0x10673d
  10496a:	e8 b1 bf ff ff       	call   100920 <console_puts>
  10496f:	58                   	pop    %eax
  104970:	ff 74 24 18          	push   0x18(%esp)
  104974:	e8 37 c0 ff ff       	call   1009b0 <console_put_dec>
  104979:	c7 04 24 57 67 10 00 	movl   $0x106757,(%esp)
  104980:	e8 9b bf ff ff       	call   100920 <console_puts>
  104985:	89 3c 24             	mov    %edi,(%esp)
  104988:	e8 23 c0 ff ff       	call   1009b0 <console_put_dec>
  10498d:	c7 04 24 4f 60 10 00 	movl   $0x10604f,(%esp)
  104994:	e8 87 bf ff ff       	call   100920 <console_puts>
  104999:	83 c4 10             	add    $0x10,%esp
  10499c:	e9 5b ff ff ff       	jmp    1048fc <shell_run+0x136c>
  1049a1:	66 90                	xchg   %ax,%ax
  1049a3:	66 90                	xchg   %ax,%ax
  1049a5:	66 90                	xchg   %ax,%ax
  1049a7:	66 90                	xchg   %ax,%ax
  1049a9:	66 90                	xchg   %ax,%ax
  1049ab:	66 90                	xchg   %ax,%ax
  1049ad:	66 90                	xchg   %ax,%ax
  1049af:	90                   	nop

001049b0 <syscall_handler>:
  1049b0:	55                   	push   %ebp
  1049b1:	57                   	push   %edi
  1049b2:	56                   	push   %esi
  1049b3:	53                   	push   %ebx
  1049b4:	83 ec 0c             	sub    $0xc,%esp
  1049b7:	8b 5c 24 20          	mov    0x20(%esp),%ebx
  1049bb:	83 7b 20 04          	cmpl   $0x4,0x20(%ebx)
  1049bf:	0f 87 ba 00 00 00    	ja     104a7f <syscall_handler.cold>
  1049c5:	8b 43 20             	mov    0x20(%ebx),%eax
  1049c8:	ff 24 85 f8 7d 10 00 	jmp    *0x107df8(,%eax,4)
  1049cf:	90                   	nop
  1049d0:	83 ec 0c             	sub    $0xc,%esp
  1049d3:	31 ff                	xor    %edi,%edi
  1049d5:	53                   	push   %ebx
  1049d6:	e8 c5 03 00 00       	call   104da0 <user_exit_return>
  1049db:	83 c4 10             	add    $0x10,%esp
  1049de:	89 7b 20             	mov    %edi,0x20(%ebx)
  1049e1:	83 c4 0c             	add    $0xc,%esp
  1049e4:	5b                   	pop    %ebx
  1049e5:	5e                   	pop    %esi
  1049e6:	5f                   	pop    %edi
  1049e7:	5d                   	pop    %ebp
  1049e8:	c3                   	ret
  1049e9:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  1049f0:	8b 73 14             	mov    0x14(%ebx),%esi
  1049f3:	8b 7b 1c             	mov    0x1c(%ebx),%edi
  1049f6:	85 f6                	test   %esi,%esi
  1049f8:	74 7e                	je     104a78 <syscall_handler+0xc8>
  1049fa:	81 ff 00 10 00 00    	cmp    $0x1000,%edi
  104a00:	77 76                	ja     104a78 <syscall_handler+0xc8>
  104a02:	85 ff                	test   %edi,%edi
  104a04:	74 32                	je     104a38 <syscall_handler+0x88>
  104a06:	8d 2c 3e             	lea    (%esi,%edi,1),%ebp
  104a09:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  104a10:	0f be 06             	movsbl (%esi),%eax
  104a13:	83 ec 0c             	sub    $0xc,%esp
  104a16:	83 c6 01             	add    $0x1,%esi
  104a19:	50                   	push   %eax
  104a1a:	e8 31 be ff ff       	call   100850 <console_putc>
  104a1f:	83 c4 10             	add    $0x10,%esp
  104a22:	39 ee                	cmp    %ebp,%esi
  104a24:	75 ea                	jne    104a10 <syscall_handler+0x60>
  104a26:	eb 10                	jmp    104a38 <syscall_handler+0x88>
  104a28:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  104a2f:	00 
  104a30:	e8 7b d9 ff ff       	call   1023b0 <input_getchar>
  104a35:	0f b6 f8             	movzbl %al,%edi
  104a38:	89 7b 20             	mov    %edi,0x20(%ebx)
  104a3b:	83 c4 0c             	add    $0xc,%esp
  104a3e:	5b                   	pop    %ebx
  104a3f:	5e                   	pop    %esi
  104a40:	5f                   	pop    %edi
  104a41:	5d                   	pop    %ebp
  104a42:	c3                   	ret
  104a43:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  104a48:	0f be 43 14          	movsbl 0x14(%ebx),%eax
  104a4c:	83 ec 0c             	sub    $0xc,%esp
  104a4f:	31 ff                	xor    %edi,%edi
  104a51:	50                   	push   %eax
  104a52:	e8 f9 bd ff ff       	call   100850 <console_putc>
  104a57:	83 c4 10             	add    $0x10,%esp
  104a5a:	eb 82                	jmp    1049de <syscall_handler+0x2e>
  104a5c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  104a60:	e8 2b d4 ff ff       	call   101e90 <timer_get_seconds>
  104a65:	89 c7                	mov    %eax,%edi
  104a67:	89 7b 20             	mov    %edi,0x20(%ebx)
  104a6a:	83 c4 0c             	add    $0xc,%esp
  104a6d:	5b                   	pop    %ebx
  104a6e:	5e                   	pop    %esi
  104a6f:	5f                   	pop    %edi
  104a70:	5d                   	pop    %ebp
  104a71:	c3                   	ret
  104a72:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  104a78:	bf ff ff ff ff       	mov    $0xffffffff,%edi
  104a7d:	eb b9                	jmp    104a38 <syscall_handler+0x88>

00104a7f <syscall_handler.cold>:
  104a7f:	bf ff ff ff ff       	mov    $0xffffffff,%edi
  104a84:	e9 af ff ff ff       	jmp    104a38 <syscall_handler+0x88>
  104a89:	66 90                	xchg   %ax,%ax
  104a8b:	66 90                	xchg   %ax,%ax
  104a8d:	66 90                	xchg   %ax,%ax
  104a8f:	66 90                	xchg   %ax,%ax
  104a91:	66 90                	xchg   %ax,%ax
  104a93:	66 90                	xchg   %ax,%ax
  104a95:	66 90                	xchg   %ax,%ax
  104a97:	66 90                	xchg   %ax,%ax
  104a99:	66 90                	xchg   %ax,%ax
  104a9b:	66 90                	xchg   %ax,%ax
  104a9d:	66 90                	xchg   %ax,%ax
  104a9f:	90                   	nop

00104aa0 <tss_init>:
  104aa0:	b8 a0 e1 12 00       	mov    $0x12e1a0,%eax
  104aa5:	ba 08 e2 12 00       	mov    $0x12e208,%edx
  104aaa:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  104ab0:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  104ab7:	00 
  104ab8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  104abf:	00 
  104ac0:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  104ac6:	83 c0 08             	add    $0x8,%eax
  104ac9:	c7 40 fc 00 00 00 00 	movl   $0x0,-0x4(%eax)
  104ad0:	39 c2                	cmp    %eax,%edx
  104ad2:	75 ec                	jne    104ac0 <tss_init+0x20>
  104ad4:	c7 05 a8 e1 12 00 10 	movl   $0x10,0x12e1a8
  104adb:	00 00 00 
  104ade:	c7 05 a4 e1 12 00 10 	movl   $0x12f210,0x12e1a4
  104ae5:	f2 12 00 
  104ae8:	c3                   	ret
  104ae9:	66 90                	xchg   %ax,%ax
  104aeb:	66 90                	xchg   %ax,%ax
  104aed:	66 90                	xchg   %ax,%ax
  104aef:	66 90                	xchg   %ax,%ax
  104af1:	66 90                	xchg   %ax,%ax
  104af3:	66 90                	xchg   %ax,%ax
  104af5:	66 90                	xchg   %ax,%ax
  104af7:	66 90                	xchg   %ax,%ax
  104af9:	66 90                	xchg   %ax,%ax
  104afb:	66 90                	xchg   %ax,%ax
  104afd:	66 90                	xchg   %ax,%ax
  104aff:	90                   	nop

00104b00 <user_start>:
  104b00:	57                   	push   %edi
  104b01:	56                   	push   %esi
  104b02:	53                   	push   %ebx
  104b03:	83 ec 10             	sub    $0x10,%esp
  104b06:	a1 1c f2 12 00       	mov    0x12f21c,%eax
  104b0b:	8b 5c 24 20          	mov    0x20(%esp),%ebx
  104b0f:	85 c0                	test   %eax,%eax
  104b11:	75 7a                	jne    104b8d <user_start+0x8d>
  104b13:	85 db                	test   %ebx,%ebx
  104b15:	74 09                	je     104b20 <user_start+0x20>
  104b17:	80 3b 00             	cmpb   $0x0,(%ebx)
  104b1a:	0f 85 8e 00 00 00    	jne    104bae <user_start+0xae>
  104b20:	e8 ab e3 ff ff       	call   102ed0 <pmm_alloc_page>
  104b25:	89 c7                	mov    %eax,%edi
  104b27:	85 c0                	test   %eax,%eax
  104b29:	0f 84 4e 02 00 00    	je     104d7d <user_start+0x27d>
  104b2f:	3d ff ff ff 3f       	cmp    $0x3fffffff,%eax
  104b34:	0f 87 43 02 00 00    	ja     104d7d <user_start+0x27d>
  104b3a:	be 20 7e 10 00       	mov    $0x107e20,%esi
  104b3f:	31 db                	xor    %ebx,%ebx
  104b41:	eb 16                	jmp    104b59 <user_start+0x59>
  104b43:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  104b48:	8b 46 08             	mov    0x8(%esi),%eax
  104b4b:	81 c3 00 10 00 00    	add    $0x1000,%ebx
  104b51:	39 c3                	cmp    %eax,%ebx
  104b53:	0f 83 b7 00 00 00    	jae    104c10 <user_start+0x110>
  104b59:	83 ec 04             	sub    $0x4,%esp
  104b5c:	8d 04 1f             	lea    (%edi,%ebx,1),%eax
  104b5f:	6a 01                	push   $0x1
  104b61:	50                   	push   %eax
  104b62:	8d 83 00 00 40 00    	lea    0x400000(%ebx),%eax
  104b68:	50                   	push   %eax
  104b69:	e8 92 11 00 00       	call   105d00 <vmm_map_page>
  104b6e:	83 c4 10             	add    $0x10,%esp
  104b71:	85 c0                	test   %eax,%eax
  104b73:	74 d3                	je     104b48 <user_start+0x48>
  104b75:	83 ec 0c             	sub    $0xc,%esp
  104b78:	68 2a 68 10 00       	push   $0x10682a
  104b7d:	e8 9e bd ff ff       	call   100920 <console_puts>
  104b82:	89 3c 24             	mov    %edi,(%esp)
  104b85:	e8 c6 e3 ff ff       	call   102f50 <pmm_free_page>
  104b8a:	83 c4 10             	add    $0x10,%esp
  104b8d:	83 c4 10             	add    $0x10,%esp
  104b90:	bb ff ff ff ff       	mov    $0xffffffff,%ebx
  104b95:	89 d8                	mov    %ebx,%eax
  104b97:	5b                   	pop    %ebx
  104b98:	5e                   	pop    %esi
  104b99:	5f                   	pop    %edi
  104b9a:	c3                   	ret
  104b9b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  104ba0:	0f b6 88 4d 63 10 00 	movzbl 0x10634d(%eax),%ecx
  104ba7:	83 c0 01             	add    $0x1,%eax
  104baa:	38 d1                	cmp    %dl,%cl
  104bac:	75 11                	jne    104bbf <user_start+0xbf>
  104bae:	0f b6 14 03          	movzbl (%ebx,%eax,1),%edx
  104bb2:	83 f8 05             	cmp    $0x5,%eax
  104bb5:	75 e9                	jne    104ba0 <user_start+0xa0>
  104bb7:	84 d2                	test   %dl,%dl
  104bb9:	0f 84 41 01 00 00    	je     104d00 <user_start+0x200>
  104bbf:	31 c0                	xor    %eax,%eax
  104bc1:	0f b6 14 03          	movzbl (%ebx,%eax,1),%edx
  104bc5:	83 f8 04             	cmp    $0x4,%eax
  104bc8:	75 36                	jne    104c00 <user_start+0x100>
  104bca:	84 d2                	test   %dl,%dl
  104bcc:	0f 84 5e 01 00 00    	je     104d30 <user_start+0x230>
  104bd2:	83 ec 0c             	sub    $0xc,%esp
  104bd5:	68 fc 67 10 00       	push   $0x1067fc
  104bda:	e8 41 bd ff ff       	call   100920 <console_puts>
  104bdf:	89 1c 24             	mov    %ebx,(%esp)
  104be2:	e8 39 bd ff ff       	call   100920 <console_puts>
  104be7:	c7 04 24 15 68 10 00 	movl   $0x106815,(%esp)
  104bee:	e8 2d bd ff ff       	call   100920 <console_puts>
  104bf3:	83 c4 10             	add    $0x10,%esp
  104bf6:	eb 95                	jmp    104b8d <user_start+0x8d>
  104bf8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  104bff:	00 
  104c00:	0f b6 88 60 66 10 00 	movzbl 0x106660(%eax),%ecx
  104c07:	83 c0 01             	add    $0x1,%eax
  104c0a:	38 d1                	cmp    %dl,%cl
  104c0c:	74 b3                	je     104bc1 <user_start+0xc1>
  104c0e:	eb c2                	jmp    104bd2 <user_start+0xd2>
  104c10:	85 c0                	test   %eax,%eax
  104c12:	74 1e                	je     104c32 <user_start+0x132>
  104c14:	31 c0                	xor    %eax,%eax
  104c16:	66 90                	xchg   %ax,%ax
  104c18:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  104c1f:	00 
  104c20:	8b 56 04             	mov    0x4(%esi),%edx
  104c23:	0f b6 14 02          	movzbl (%edx,%eax,1),%edx
  104c27:	88 14 07             	mov    %dl,(%edi,%eax,1)
  104c2a:	83 c0 01             	add    $0x1,%eax
  104c2d:	3b 46 08             	cmp    0x8(%esi),%eax
  104c30:	72 ee                	jb     104c20 <user_start+0x120>
  104c32:	e8 99 e2 ff ff       	call   102ed0 <pmm_alloc_page>
  104c37:	85 c0                	test   %eax,%eax
  104c39:	0f 84 f8 00 00 00    	je     104d37 <user_start+0x237>
  104c3f:	3d ff ff ff 3f       	cmp    $0x3fffffff,%eax
  104c44:	0f 87 ed 00 00 00    	ja     104d37 <user_start+0x237>
  104c4a:	83 ec 04             	sub    $0x4,%esp
  104c4d:	6a 01                	push   $0x1
  104c4f:	50                   	push   %eax
  104c50:	89 44 24 18          	mov    %eax,0x18(%esp)
  104c54:	68 00 f0 ff bf       	push   $0xbffff000
  104c59:	e8 a2 10 00 00       	call   105d00 <vmm_map_page>
  104c5e:	83 c4 10             	add    $0x10,%esp
  104c61:	89 c3                	mov    %eax,%ebx
  104c63:	85 c0                	test   %eax,%eax
  104c65:	0f 85 e9 00 00 00    	jne    104d54 <user_start+0x254>
  104c6b:	83 ec 0c             	sub    $0xc,%esp
  104c6e:	68 65 68 10 00       	push   $0x106865
  104c73:	e8 a8 bc ff ff       	call   100920 <console_puts>
  104c78:	58                   	pop    %eax
  104c79:	ff 36                	push   (%esi)
  104c7b:	e8 a0 bc ff ff       	call   100920 <console_puts>
  104c80:	c7 04 24 4c 75 10 00 	movl   $0x10754c,(%esp)
  104c87:	e8 94 bc ff ff       	call   100920 <console_puts>
  104c8c:	5a                   	pop    %edx
  104c8d:	59                   	pop    %ecx
  104c8e:	68 f0 ff ff bf       	push   $0xbffffff0
  104c93:	68 00 00 40 00       	push   $0x400000
  104c98:	c7 05 1c f2 12 00 01 	movl   $0x1,0x12f21c
  104c9f:	00 00 00 
  104ca2:	c7 05 18 f2 12 00 00 	movl   $0x0,0x12f218
  104ca9:	00 00 00 
  104cac:	e8 ff b4 ff ff       	call   1001b0 <enter_user_mode>
  104cb1:	c7 04 24 7e 68 10 00 	movl   $0x10687e,(%esp)
  104cb8:	c7 05 1c f2 12 00 00 	movl   $0x0,0x12f21c
  104cbf:	00 00 00 
  104cc2:	e8 59 bc ff ff       	call   100920 <console_puts>
  104cc7:	5f                   	pop    %edi
  104cc8:	ff 36                	push   (%esi)
  104cca:	e8 51 bc ff ff       	call   100920 <console_puts>
  104ccf:	c7 04 24 8f 68 10 00 	movl   $0x10688f,(%esp)
  104cd6:	e8 45 bc ff ff       	call   100920 <console_puts>
  104cdb:	58                   	pop    %eax
  104cdc:	ff 35 18 f2 12 00    	push   0x12f218
  104ce2:	e8 c9 bc ff ff       	call   1009b0 <console_put_dec>
  104ce7:	c7 04 24 4f 60 10 00 	movl   $0x10604f,(%esp)
  104cee:	e8 2d bc ff ff       	call   100920 <console_puts>
  104cf3:	83 c4 10             	add    $0x10,%esp
  104cf6:	89 d8                	mov    %ebx,%eax
  104cf8:	83 c4 10             	add    $0x10,%esp
  104cfb:	5b                   	pop    %ebx
  104cfc:	5e                   	pop    %esi
  104cfd:	5f                   	pop    %edi
  104cfe:	c3                   	ret
  104cff:	90                   	nop
  104d00:	be 20 7e 10 00       	mov    $0x107e20,%esi
  104d05:	e8 c6 e1 ff ff       	call   102ed0 <pmm_alloc_page>
  104d0a:	89 c7                	mov    %eax,%edi
  104d0c:	85 c0                	test   %eax,%eax
  104d0e:	74 6d                	je     104d7d <user_start+0x27d>
  104d10:	3d ff ff ff 3f       	cmp    $0x3fffffff,%eax
  104d15:	77 66                	ja     104d7d <user_start+0x27d>
  104d17:	8b 46 08             	mov    0x8(%esi),%eax
  104d1a:	85 c0                	test   %eax,%eax
  104d1c:	0f 84 10 ff ff ff    	je     104c32 <user_start+0x132>
  104d22:	e9 18 fe ff ff       	jmp    104b3f <user_start+0x3f>
  104d27:	90                   	nop
  104d28:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  104d2f:	00 
  104d30:	be 2c 7e 10 00       	mov    $0x107e2c,%esi
  104d35:	eb ce                	jmp    104d05 <user_start+0x205>
  104d37:	83 ec 0c             	sub    $0xc,%esp
  104d3a:	68 28 75 10 00       	push   $0x107528
  104d3f:	e8 dc bb ff ff       	call   100920 <console_puts>
  104d44:	89 3c 24             	mov    %edi,(%esp)
  104d47:	e8 04 e2 ff ff       	call   102f50 <pmm_free_page>
  104d4c:	83 c4 10             	add    $0x10,%esp
  104d4f:	e9 39 fe ff ff       	jmp    104b8d <user_start+0x8d>
  104d54:	83 ec 0c             	sub    $0xc,%esp
  104d57:	68 47 68 10 00       	push   $0x106847
  104d5c:	e8 bf bb ff ff       	call   100920 <console_puts>
  104d61:	89 3c 24             	mov    %edi,(%esp)
  104d64:	e8 e7 e1 ff ff       	call   102f50 <pmm_free_page>
  104d69:	8b 54 24 1c          	mov    0x1c(%esp),%edx
  104d6d:	89 14 24             	mov    %edx,(%esp)
  104d70:	e8 db e1 ff ff       	call   102f50 <pmm_free_page>
  104d75:	83 c4 10             	add    $0x10,%esp
  104d78:	e9 10 fe ff ff       	jmp    104b8d <user_start+0x8d>
  104d7d:	83 ec 0c             	sub    $0xc,%esp
  104d80:	68 08 75 10 00       	push   $0x107508
  104d85:	e8 96 bb ff ff       	call   100920 <console_puts>
  104d8a:	83 c4 10             	add    $0x10,%esp
  104d8d:	e9 fb fd ff ff       	jmp    104b8d <user_start+0x8d>
  104d92:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  104d98:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  104d9f:	00 

00104da0 <user_exit_return>:
  104da0:	83 ec 0c             	sub    $0xc,%esp
  104da3:	8b 15 1c f2 12 00    	mov    0x12f21c,%edx
  104da9:	8b 44 24 10          	mov    0x10(%esp),%eax
  104dad:	85 d2                	test   %edx,%edx
  104daf:	74 7a                	je     104e2b <user_exit_return+0x8b>
  104db1:	83 ec 0c             	sub    $0xc,%esp
  104db4:	8b 50 14             	mov    0x14(%eax),%edx
  104db7:	68 a3 68 10 00       	push   $0x1068a3
  104dbc:	89 15 18 f2 12 00    	mov    %edx,0x12f218
  104dc2:	e8 59 bb ff ff       	call   100920 <console_puts>
  104dc7:	58                   	pop    %eax
  104dc8:	ff 35 14 f2 12 00    	push   0x12f214
  104dce:	e8 7d bb ff ff       	call   100950 <console_puthex32>
  104dd3:	c7 04 24 b8 68 10 00 	movl   $0x1068b8,(%esp)
  104dda:	e8 41 bb ff ff       	call   100920 <console_puts>
  104ddf:	5a                   	pop    %edx
  104de0:	ff 35 10 f2 12 00    	push   0x12f210
  104de6:	e8 65 bb ff ff       	call   100950 <console_puthex32>
  104deb:	c7 04 24 4f 60 10 00 	movl   $0x10604f,(%esp)
  104df2:	e8 29 bb ff ff       	call   100920 <console_puts>
  104df7:	8b 44 24 20          	mov    0x20(%esp),%eax
  104dfb:	8b 15 14 f2 12 00    	mov    0x12f214,%edx
  104e01:	83 c4 10             	add    $0x10,%esp
  104e04:	89 50 2c             	mov    %edx,0x2c(%eax)
  104e07:	8b 15 10 f2 12 00    	mov    0x12f210,%edx
  104e0d:	c7 00 10 00 00 00    	movl   $0x10,(%eax)
  104e13:	c7 40 30 08 00 00 00 	movl   $0x8,0x30(%eax)
  104e1a:	c7 40 34 02 02 00 00 	movl   $0x202,0x34(%eax)
  104e21:	89 50 38             	mov    %edx,0x38(%eax)
  104e24:	c7 40 3c 10 00 00 00 	movl   $0x10,0x3c(%eax)
  104e2b:	83 c4 0c             	add    $0xc,%esp
  104e2e:	c3                   	ret
  104e2f:	66 90                	xchg   %ax,%ax
  104e31:	66 90                	xchg   %ax,%ax
  104e33:	66 90                	xchg   %ax,%ax
  104e35:	66 90                	xchg   %ax,%ax
  104e37:	66 90                	xchg   %ax,%ax
  104e39:	66 90                	xchg   %ax,%ax
  104e3b:	66 90                	xchg   %ax,%ax
  104e3d:	66 90                	xchg   %ax,%ax
  104e3f:	90                   	nop

00104e40 <new_node>:
  104e40:	57                   	push   %edi
  104e41:	56                   	push   %esi
  104e42:	89 c6                	mov    %eax,%esi
  104e44:	53                   	push   %ebx
  104e45:	89 d3                	mov    %edx,%ebx
  104e47:	83 ec 0c             	sub    $0xc,%esp
  104e4a:	6a 3c                	push   $0x3c
  104e4c:	e8 5f ce ff ff       	call   101cb0 <kmalloc>
  104e51:	83 c4 10             	add    $0x10,%esp
  104e54:	89 c7                	mov    %eax,%edi
  104e56:	85 c0                	test   %eax,%eax
  104e58:	74 6d                	je     104ec7 <new_node+0x87>
  104e5a:	0f b6 16             	movzbl (%esi),%edx
  104e5d:	84 d2                	test   %dl,%dl
  104e5f:	74 35                	je     104e96 <new_node+0x56>
  104e61:	31 c0                	xor    %eax,%eax
  104e63:	eb 1b                	jmp    104e80 <new_node+0x40>
  104e65:	8d 76 00             	lea    0x0(%esi),%esi
  104e68:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  104e6f:	00 
  104e70:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  104e77:	00 
  104e78:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  104e7f:	00 
  104e80:	88 14 07             	mov    %dl,(%edi,%eax,1)
  104e83:	83 c0 01             	add    $0x1,%eax
  104e86:	0f b6 14 06          	movzbl (%esi,%eax,1),%edx
  104e8a:	84 d2                	test   %dl,%dl
  104e8c:	74 42                	je     104ed0 <new_node+0x90>
  104e8e:	83 f8 1f             	cmp    $0x1f,%eax
  104e91:	75 ed                	jne    104e80 <new_node+0x40>
  104e93:	8d 47 1f             	lea    0x1f(%edi),%eax
  104e96:	c6 00 00             	movb   $0x0,(%eax)
  104e99:	89 5f 20             	mov    %ebx,0x20(%edi)
  104e9c:	c7 47 24 00 00 00 00 	movl   $0x0,0x24(%edi)
  104ea3:	c7 47 28 00 00 00 00 	movl   $0x0,0x28(%edi)
  104eaa:	e8 71 d9 ff ff       	call   102820 <perm_get_level>
  104eaf:	c7 47 30 00 00 00 00 	movl   $0x0,0x30(%edi)
  104eb6:	89 47 2c             	mov    %eax,0x2c(%edi)
  104eb9:	c7 47 34 00 00 00 00 	movl   $0x0,0x34(%edi)
  104ec0:	c7 47 38 00 00 00 00 	movl   $0x0,0x38(%edi)
  104ec7:	89 f8                	mov    %edi,%eax
  104ec9:	5b                   	pop    %ebx
  104eca:	5e                   	pop    %esi
  104ecb:	5f                   	pop    %edi
  104ecc:	c3                   	ret
  104ecd:	8d 76 00             	lea    0x0(%esi),%esi
  104ed0:	01 f8                	add    %edi,%eax
  104ed2:	eb c2                	jmp    104e96 <new_node+0x56>
  104ed4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  104ed8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  104edf:	00 

00104ee0 <vfs_init>:
  104ee0:	56                   	push   %esi
  104ee1:	ba 01 00 00 00       	mov    $0x1,%edx
  104ee6:	b8 c0 68 10 00       	mov    $0x1068c0,%eax
  104eeb:	53                   	push   %ebx
  104eec:	83 ec 04             	sub    $0x4,%esp
  104eef:	e8 4c ff ff ff       	call   104e40 <new_node>
  104ef4:	ba 01 00 00 00       	mov    $0x1,%edx
  104ef9:	c7 40 2c 03 00 00 00 	movl   $0x3,0x2c(%eax)
  104f00:	a3 24 f2 12 00       	mov    %eax,0x12f224
  104f05:	b8 c2 68 10 00       	mov    $0x1068c2,%eax
  104f0a:	e8 31 ff ff ff       	call   104e40 <new_node>
  104f0f:	8b 15 24 f2 12 00    	mov    0x12f224,%edx
  104f15:	c7 40 2c 03 00 00 00 	movl   $0x3,0x2c(%eax)
  104f1c:	89 c6                	mov    %eax,%esi
  104f1e:	89 50 30             	mov    %edx,0x30(%eax)
  104f21:	8b 42 34             	mov    0x34(%edx),%eax
  104f24:	85 c0                	test   %eax,%eax
  104f26:	0f 84 ec 00 00 00    	je     105018 <vfs_init+0x138>
  104f2c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  104f30:	89 c2                	mov    %eax,%edx
  104f32:	8b 40 38             	mov    0x38(%eax),%eax
  104f35:	85 c0                	test   %eax,%eax
  104f37:	75 f7                	jne    104f30 <vfs_init+0x50>
  104f39:	89 72 38             	mov    %esi,0x38(%edx)
  104f3c:	ba 01 00 00 00       	mov    $0x1,%edx
  104f41:	b8 8b 66 10 00       	mov    $0x10668b,%eax
  104f46:	e8 f5 fe ff ff       	call   104e40 <new_node>
  104f4b:	c7 40 2c 01 00 00 00 	movl   $0x1,0x2c(%eax)
  104f52:	89 c3                	mov    %eax,%ebx
  104f54:	89 70 30             	mov    %esi,0x30(%eax)
  104f57:	8b 46 34             	mov    0x34(%esi),%eax
  104f5a:	85 c0                	test   %eax,%eax
  104f5c:	0f 84 be 00 00 00    	je     105020 <vfs_init+0x140>
  104f62:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  104f68:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  104f6f:	00 
  104f70:	89 c2                	mov    %eax,%edx
  104f72:	8b 40 38             	mov    0x38(%eax),%eax
  104f75:	85 c0                	test   %eax,%eax
  104f77:	75 f7                	jne    104f70 <vfs_init+0x90>
  104f79:	89 5a 38             	mov    %ebx,0x38(%edx)
  104f7c:	ba 01 00 00 00       	mov    $0x1,%edx
  104f81:	b8 c7 68 10 00       	mov    $0x1068c7,%eax
  104f86:	e8 b5 fe ff ff       	call   104e40 <new_node>
  104f8b:	8b 15 24 f2 12 00    	mov    0x12f224,%edx
  104f91:	c7 40 2c 03 00 00 00 	movl   $0x3,0x2c(%eax)
  104f98:	89 c1                	mov    %eax,%ecx
  104f9a:	89 50 30             	mov    %edx,0x30(%eax)
  104f9d:	8b 42 34             	mov    0x34(%edx),%eax
  104fa0:	85 c0                	test   %eax,%eax
  104fa2:	0f 84 88 00 00 00    	je     105030 <vfs_init+0x150>
  104fa8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  104faf:	00 
  104fb0:	89 c2                	mov    %eax,%edx
  104fb2:	8b 40 38             	mov    0x38(%eax),%eax
  104fb5:	85 c0                	test   %eax,%eax
  104fb7:	75 f7                	jne    104fb0 <vfs_init+0xd0>
  104fb9:	89 4a 38             	mov    %ecx,0x38(%edx)
  104fbc:	ba 01 00 00 00       	mov    $0x1,%edx
  104fc1:	b8 ce 68 10 00       	mov    $0x1068ce,%eax
  104fc6:	e8 75 fe ff ff       	call   104e40 <new_node>
  104fcb:	8b 15 24 f2 12 00    	mov    0x12f224,%edx
  104fd1:	c7 40 2c 01 00 00 00 	movl   $0x1,0x2c(%eax)
  104fd8:	89 c1                	mov    %eax,%ecx
  104fda:	89 50 30             	mov    %edx,0x30(%eax)
  104fdd:	8b 42 34             	mov    0x34(%edx),%eax
  104fe0:	85 c0                	test   %eax,%eax
  104fe2:	74 54                	je     105038 <vfs_init+0x158>
  104fe4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  104fe8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  104fef:	00 
  104ff0:	89 c2                	mov    %eax,%edx
  104ff2:	8b 40 38             	mov    0x38(%eax),%eax
  104ff5:	85 c0                	test   %eax,%eax
  104ff7:	75 f7                	jne    104ff0 <vfs_init+0x110>
  104ff9:	89 4a 38             	mov    %ecx,0x38(%edx)
  104ffc:	83 ec 0c             	sub    $0xc,%esp
  104fff:	89 1d 20 f2 12 00    	mov    %ebx,0x12f220
  105005:	68 74 75 10 00       	push   $0x107574
  10500a:	e8 11 b9 ff ff       	call   100920 <console_puts>
  10500f:	83 c4 14             	add    $0x14,%esp
  105012:	5b                   	pop    %ebx
  105013:	5e                   	pop    %esi
  105014:	c3                   	ret
  105015:	8d 76 00             	lea    0x0(%esi),%esi
  105018:	89 72 34             	mov    %esi,0x34(%edx)
  10501b:	e9 1c ff ff ff       	jmp    104f3c <vfs_init+0x5c>
  105020:	89 5e 34             	mov    %ebx,0x34(%esi)
  105023:	e9 54 ff ff ff       	jmp    104f7c <vfs_init+0x9c>
  105028:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10502f:	00 
  105030:	89 4a 34             	mov    %ecx,0x34(%edx)
  105033:	eb 87                	jmp    104fbc <vfs_init+0xdc>
  105035:	8d 76 00             	lea    0x0(%esi),%esi
  105038:	89 4a 34             	mov    %ecx,0x34(%edx)
  10503b:	eb bf                	jmp    104ffc <vfs_init+0x11c>
  10503d:	8d 76 00             	lea    0x0(%esi),%esi

00105040 <vfs_get_root>:
  105040:	a1 24 f2 12 00       	mov    0x12f224,%eax
  105045:	c3                   	ret
  105046:	66 90                	xchg   %ax,%ax
  105048:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10504f:	00 

00105050 <vfs_get_cwd>:
  105050:	a1 20 f2 12 00       	mov    0x12f220,%eax
  105055:	c3                   	ret
  105056:	66 90                	xchg   %ax,%ax
  105058:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10505f:	00 

00105060 <vfs_find_in_dir>:
  105060:	57                   	push   %edi
  105061:	56                   	push   %esi
  105062:	31 f6                	xor    %esi,%esi
  105064:	53                   	push   %ebx
  105065:	8b 44 24 10          	mov    0x10(%esp),%eax
  105069:	8b 7c 24 14          	mov    0x14(%esp),%edi
  10506d:	85 c0                	test   %eax,%eax
  10506f:	74 3f                	je     1050b0 <vfs_find_in_dir+0x50>
  105071:	83 78 20 01          	cmpl   $0x1,0x20(%eax)
  105075:	75 39                	jne    1050b0 <vfs_find_in_dir+0x50>
  105077:	8b 70 34             	mov    0x34(%eax),%esi
  10507a:	85 f6                	test   %esi,%esi
  10507c:	74 32                	je     1050b0 <vfs_find_in_dir+0x50>
  10507e:	66 90                	xchg   %ax,%ax
  105080:	0f b6 06             	movzbl (%esi),%eax
  105083:	89 f3                	mov    %esi,%ebx
  105085:	89 f9                	mov    %edi,%ecx
  105087:	84 c0                	test   %al,%al
  105089:	75 17                	jne    1050a2 <vfs_find_in_dir+0x42>
  10508b:	eb 44                	jmp    1050d1 <vfs_find_in_dir+0x71>
  10508d:	8d 76 00             	lea    0x0(%esi),%esi
  105090:	38 c2                	cmp    %al,%dl
  105092:	75 15                	jne    1050a9 <vfs_find_in_dir+0x49>
  105094:	0f b6 43 01          	movzbl 0x1(%ebx),%eax
  105098:	83 c3 01             	add    $0x1,%ebx
  10509b:	84 c0                	test   %al,%al
  10509d:	74 21                	je     1050c0 <vfs_find_in_dir+0x60>
  10509f:	83 c1 01             	add    $0x1,%ecx
  1050a2:	0f b6 11             	movzbl (%ecx),%edx
  1050a5:	84 d2                	test   %dl,%dl
  1050a7:	75 e7                	jne    105090 <vfs_find_in_dir+0x30>
  1050a9:	8b 76 38             	mov    0x38(%esi),%esi
  1050ac:	85 f6                	test   %esi,%esi
  1050ae:	75 d0                	jne    105080 <vfs_find_in_dir+0x20>
  1050b0:	89 f0                	mov    %esi,%eax
  1050b2:	5b                   	pop    %ebx
  1050b3:	5e                   	pop    %esi
  1050b4:	5f                   	pop    %edi
  1050b5:	c3                   	ret
  1050b6:	66 90                	xchg   %ax,%ax
  1050b8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1050bf:	00 
  1050c0:	0f b6 41 01          	movzbl 0x1(%ecx),%eax
  1050c4:	84 c0                	test   %al,%al
  1050c6:	74 e8                	je     1050b0 <vfs_find_in_dir+0x50>
  1050c8:	8b 76 38             	mov    0x38(%esi),%esi
  1050cb:	85 f6                	test   %esi,%esi
  1050cd:	75 b1                	jne    105080 <vfs_find_in_dir+0x20>
  1050cf:	eb df                	jmp    1050b0 <vfs_find_in_dir+0x50>
  1050d1:	0f b6 07             	movzbl (%edi),%eax
  1050d4:	eb ee                	jmp    1050c4 <vfs_find_in_dir+0x64>
  1050d6:	66 90                	xchg   %ax,%ax
  1050d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1050df:	00 

001050e0 <vfs_resolve>:
  1050e0:	57                   	push   %edi
  1050e1:	56                   	push   %esi
  1050e2:	53                   	push   %ebx
  1050e3:	83 ec 20             	sub    $0x20,%esp
  1050e6:	8b 5c 24 30          	mov    0x30(%esp),%ebx
  1050ea:	85 db                	test   %ebx,%ebx
  1050ec:	0f 84 8e 00 00 00    	je     105180 <vfs_resolve+0xa0>
  1050f2:	0f b6 03             	movzbl (%ebx),%eax
  1050f5:	84 c0                	test   %al,%al
  1050f7:	0f 84 83 00 00 00    	je     105180 <vfs_resolve+0xa0>
  1050fd:	8b 3d 24 f2 12 00    	mov    0x12f224,%edi
  105103:	3c 2f                	cmp    $0x2f,%al
  105105:	89 e6                	mov    %esp,%esi
  105107:	0f 45 3d 20 f2 12 00 	cmovne 0x12f220,%edi
  10510e:	66 90                	xchg   %ax,%ax
  105110:	3c 2f                	cmp    $0x2f,%al
  105112:	75 1b                	jne    10512f <vfs_resolve+0x4f>
  105114:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  105118:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10511f:	00 
  105120:	0f b6 43 01          	movzbl 0x1(%ebx),%eax
  105124:	83 c3 01             	add    $0x1,%ebx
  105127:	3c 2f                	cmp    $0x2f,%al
  105129:	74 f5                	je     105120 <vfs_resolve+0x40>
  10512b:	84 c0                	test   %al,%al
  10512d:	74 44                	je     105173 <vfs_resolve+0x93>
  10512f:	31 d2                	xor    %edx,%edx
  105131:	eb 09                	jmp    10513c <vfs_resolve+0x5c>
  105133:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  105138:	3c 2f                	cmp    $0x2f,%al
  10513a:	74 17                	je     105153 <vfs_resolve+0x73>
  10513c:	83 fa 1f             	cmp    $0x1f,%edx
  10513f:	74 4e                	je     10518f <vfs_resolve+0xaf>
  105141:	83 c3 01             	add    $0x1,%ebx
  105144:	88 04 14             	mov    %al,(%esp,%edx,1)
  105147:	8d 4a 01             	lea    0x1(%edx),%ecx
  10514a:	0f b6 03             	movzbl (%ebx),%eax
  10514d:	89 ca                	mov    %ecx,%edx
  10514f:	84 c0                	test   %al,%al
  105151:	75 e5                	jne    105138 <vfs_resolve+0x58>
  105153:	c6 04 14 00          	movb   $0x0,(%esp,%edx,1)
  105157:	83 7f 20 01          	cmpl   $0x1,0x20(%edi)
  10515b:	75 6f                	jne    1051cc <vfs_resolve+0xec>
  10515d:	56                   	push   %esi
  10515e:	57                   	push   %edi
  10515f:	e8 fc fe ff ff       	call   105060 <vfs_find_in_dir>
  105164:	5a                   	pop    %edx
  105165:	59                   	pop    %ecx
  105166:	89 c7                	mov    %eax,%edi
  105168:	85 c0                	test   %eax,%eax
  10516a:	74 07                	je     105173 <vfs_resolve+0x93>
  10516c:	0f b6 03             	movzbl (%ebx),%eax
  10516f:	84 c0                	test   %al,%al
  105171:	75 9d                	jne    105110 <vfs_resolve+0x30>
  105173:	83 c4 20             	add    $0x20,%esp
  105176:	89 f8                	mov    %edi,%eax
  105178:	5b                   	pop    %ebx
  105179:	5e                   	pop    %esi
  10517a:	5f                   	pop    %edi
  10517b:	c3                   	ret
  10517c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  105180:	8b 3d 20 f2 12 00    	mov    0x12f220,%edi
  105186:	83 c4 20             	add    $0x20,%esp
  105189:	5b                   	pop    %ebx
  10518a:	5e                   	pop    %esi
  10518b:	89 f8                	mov    %edi,%eax
  10518d:	5f                   	pop    %edi
  10518e:	c3                   	ret
  10518f:	89 d8                	mov    %ebx,%eax
  105191:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  105198:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10519f:	00 
  1051a0:	0f b6 48 01          	movzbl 0x1(%eax),%ecx
  1051a4:	8d 58 01             	lea    0x1(%eax),%ebx
  1051a7:	84 c9                	test   %cl,%cl
  1051a9:	74 a8                	je     105153 <vfs_resolve+0x73>
  1051ab:	80 f9 2f             	cmp    $0x2f,%cl
  1051ae:	74 a3                	je     105153 <vfs_resolve+0x73>
  1051b0:	0f b6 48 02          	movzbl 0x2(%eax),%ecx
  1051b4:	83 c0 02             	add    $0x2,%eax
  1051b7:	80 f9 2f             	cmp    $0x2f,%cl
  1051ba:	74 04                	je     1051c0 <vfs_resolve+0xe0>
  1051bc:	84 c9                	test   %cl,%cl
  1051be:	75 e0                	jne    1051a0 <vfs_resolve+0xc0>
  1051c0:	c6 04 14 00          	movb   $0x0,(%esp,%edx,1)
  1051c4:	89 c3                	mov    %eax,%ebx
  1051c6:	83 7f 20 01          	cmpl   $0x1,0x20(%edi)
  1051ca:	74 91                	je     10515d <vfs_resolve+0x7d>
  1051cc:	83 c4 20             	add    $0x20,%esp
  1051cf:	31 ff                	xor    %edi,%edi
  1051d1:	89 f8                	mov    %edi,%eax
  1051d3:	5b                   	pop    %ebx
  1051d4:	5e                   	pop    %esi
  1051d5:	5f                   	pop    %edi
  1051d6:	c3                   	ret
  1051d7:	90                   	nop
  1051d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1051df:	00 

001051e0 <vfs_create_in>:
  1051e0:	57                   	push   %edi
  1051e1:	56                   	push   %esi
  1051e2:	53                   	push   %ebx
  1051e3:	8b 74 24 1c          	mov    0x1c(%esp),%esi
  1051e7:	8b 5c 24 10          	mov    0x10(%esp),%ebx
  1051eb:	8b 7c 24 14          	mov    0x14(%esp),%edi
  1051ef:	85 f6                	test   %esi,%esi
  1051f1:	74 06                	je     1051f9 <vfs_create_in+0x19>
  1051f3:	c7 06 00 00 00 00    	movl   $0x0,(%esi)
  1051f9:	85 db                	test   %ebx,%ebx
  1051fb:	0f 84 a4 00 00 00    	je     1052a5 <vfs_create_in+0xc5>
  105201:	83 7b 20 01          	cmpl   $0x1,0x20(%ebx)
  105205:	0f 85 9a 00 00 00    	jne    1052a5 <vfs_create_in+0xc5>
  10520b:	80 3f 00             	cmpb   $0x0,(%edi)
  10520e:	74 1e                	je     10522e <vfs_create_in+0x4e>
  105210:	31 c0                	xor    %eax,%eax
  105212:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  105218:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10521f:	00 
  105220:	83 c0 01             	add    $0x1,%eax
  105223:	80 3c 07 00          	cmpb   $0x0,(%edi,%eax,1)
  105227:	75 f7                	jne    105220 <vfs_create_in+0x40>
  105229:	83 f8 1f             	cmp    $0x1f,%eax
  10522c:	7f 77                	jg     1052a5 <vfs_create_in+0xc5>
  10522e:	57                   	push   %edi
  10522f:	53                   	push   %ebx
  105230:	e8 2b fe ff ff       	call   105060 <vfs_find_in_dir>
  105235:	5a                   	pop    %edx
  105236:	59                   	pop    %ecx
  105237:	85 c0                	test   %eax,%eax
  105239:	75 71                	jne    1052ac <vfs_create_in+0xcc>
  10523b:	83 ec 0c             	sub    $0xc,%esp
  10523e:	6a 08                	push   $0x8
  105240:	e8 eb d7 ff ff       	call   102a30 <perm_has_cap>
  105245:	83 c4 10             	add    $0x10,%esp
  105248:	85 c0                	test   %eax,%eax
  10524a:	74 67                	je     1052b3 <vfs_create_in+0xd3>
  10524c:	e8 cf d5 ff ff       	call   102820 <perm_get_level>
  105251:	3b 43 2c             	cmp    0x2c(%ebx),%eax
  105254:	72 64                	jb     1052ba <vfs_create_in+0xda>
  105256:	8b 54 24 18          	mov    0x18(%esp),%edx
  10525a:	89 f8                	mov    %edi,%eax
  10525c:	e8 df fb ff ff       	call   104e40 <new_node>
  105261:	89 c1                	mov    %eax,%ecx
  105263:	85 c0                	test   %eax,%eax
  105265:	74 5a                	je     1052c1 <vfs_create_in+0xe1>
  105267:	89 58 30             	mov    %ebx,0x30(%eax)
  10526a:	8b 43 34             	mov    0x34(%ebx),%eax
  10526d:	85 c0                	test   %eax,%eax
  10526f:	74 2f                	je     1052a0 <vfs_create_in+0xc0>
  105271:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  105278:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10527f:	00 
  105280:	89 c2                	mov    %eax,%edx
  105282:	8b 40 38             	mov    0x38(%eax),%eax
  105285:	85 c0                	test   %eax,%eax
  105287:	75 f7                	jne    105280 <vfs_create_in+0xa0>
  105289:	89 4a 38             	mov    %ecx,0x38(%edx)
  10528c:	85 f6                	test   %esi,%esi
  10528e:	74 02                	je     105292 <vfs_create_in+0xb2>
  105290:	89 0e                	mov    %ecx,(%esi)
  105292:	31 c0                	xor    %eax,%eax
  105294:	5b                   	pop    %ebx
  105295:	5e                   	pop    %esi
  105296:	5f                   	pop    %edi
  105297:	c3                   	ret
  105298:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10529f:	00 
  1052a0:	89 4b 34             	mov    %ecx,0x34(%ebx)
  1052a3:	eb e7                	jmp    10528c <vfs_create_in+0xac>
  1052a5:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  1052aa:	eb e8                	jmp    105294 <vfs_create_in+0xb4>
  1052ac:	b8 fe ff ff ff       	mov    $0xfffffffe,%eax
  1052b1:	eb e1                	jmp    105294 <vfs_create_in+0xb4>
  1052b3:	b8 fd ff ff ff       	mov    $0xfffffffd,%eax
  1052b8:	eb da                	jmp    105294 <vfs_create_in+0xb4>
  1052ba:	b8 fc ff ff ff       	mov    $0xfffffffc,%eax
  1052bf:	eb d3                	jmp    105294 <vfs_create_in+0xb4>
  1052c1:	b8 fb ff ff ff       	mov    $0xfffffffb,%eax
  1052c6:	eb cc                	jmp    105294 <vfs_create_in+0xb4>
  1052c8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1052cf:	00 

001052d0 <vfs_create>:
  1052d0:	55                   	push   %ebp
  1052d1:	57                   	push   %edi
  1052d2:	56                   	push   %esi
  1052d3:	53                   	push   %ebx
  1052d4:	81 ec 0c 01 00 00    	sub    $0x10c,%esp
  1052da:	8b 8c 24 28 01 00 00 	mov    0x128(%esp),%ecx
  1052e1:	8b b4 24 20 01 00 00 	mov    0x120(%esp),%esi
  1052e8:	85 c9                	test   %ecx,%ecx
  1052ea:	74 06                	je     1052f2 <vfs_create+0x22>
  1052ec:	c7 01 00 00 00 00    	movl   $0x0,(%ecx)
  1052f2:	0f b6 1e             	movzbl (%esi),%ebx
  1052f5:	84 db                	test   %bl,%bl
  1052f7:	0f 84 a9 01 00 00    	je     1054a6 <vfs_create+0x1d6>
  1052fd:	31 d2                	xor    %edx,%edx
  1052ff:	89 e0                	mov    %esp,%eax
  105301:	eb 1d                	jmp    105320 <vfs_create+0x50>
  105303:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  105308:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10530f:	00 
  105310:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  105317:	00 
  105318:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10531f:	00 
  105320:	88 1c 10             	mov    %bl,(%eax,%edx,1)
  105323:	83 c2 01             	add    $0x1,%edx
  105326:	0f b6 1c 16          	movzbl (%esi,%edx,1),%ebx
  10532a:	84 db                	test   %bl,%bl
  10532c:	0f 84 1e 01 00 00    	je     105450 <vfs_create+0x180>
  105332:	83 fa 7f             	cmp    $0x7f,%edx
  105335:	75 e9                	jne    105320 <vfs_create+0x50>
  105337:	8d 54 24 7f          	lea    0x7f(%esp),%edx
  10533b:	c6 02 00             	movb   $0x0,(%edx)
  10533e:	80 3c 24 00          	cmpb   $0x0,(%esp)
  105342:	0f 84 f8 00 00 00    	je     105440 <vfs_create+0x170>
  105348:	31 d2                	xor    %edx,%edx
  10534a:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  105350:	83 c2 01             	add    $0x1,%edx
  105353:	80 3c 10 00          	cmpb   $0x0,(%eax,%edx,1)
  105357:	75 f7                	jne    105350 <vfs_create+0x80>
  105359:	83 fa 01             	cmp    $0x1,%edx
  10535c:	0f 85 cc 00 00 00    	jne    10542e <vfs_create+0x15e>
  105362:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  105368:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10536f:	00 
  105370:	bb 01 00 00 00       	mov    $0x1,%ebx
  105375:	31 d2                	xor    %edx,%edx
  105377:	be ff ff ff ff       	mov    $0xffffffff,%esi
  10537c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  105380:	80 3c 10 2f          	cmpb   $0x2f,(%eax,%edx,1)
  105384:	0f 44 f2             	cmove  %edx,%esi
  105387:	83 c2 01             	add    $0x1,%edx
  10538a:	39 d3                	cmp    %edx,%ebx
  10538c:	75 f2                	jne    105380 <vfs_create+0xb0>
  10538e:	83 fe ff             	cmp    $0xffffffff,%esi
  105391:	0f 84 a9 00 00 00    	je     105440 <vfs_create+0x170>
  105397:	85 f6                	test   %esi,%esi
  105399:	0f 85 c1 00 00 00    	jne    105460 <vfs_create+0x190>
  10539f:	0f b6 14 24          	movzbl (%esp),%edx
  1053a3:	88 94 24 80 00 00 00 	mov    %dl,0x80(%esp)
  1053aa:	ba 01 00 00 00       	mov    $0x1,%edx
  1053af:	c6 84 14 80 00 00 00 	movb   $0x0,0x80(%esp,%edx,1)
  1053b6:	00 
  1053b7:	8d 5c 30 01          	lea    0x1(%eax,%esi,1),%ebx
  1053bb:	80 bc 24 80 00 00 00 	cmpb   $0x0,0x80(%esp)
  1053c2:	00 
  1053c3:	74 7d                	je     105442 <vfs_create+0x172>
  1053c5:	8d 84 24 80 00 00 00 	lea    0x80(%esp),%eax
  1053cc:	89 8c 24 28 01 00 00 	mov    %ecx,0x128(%esp)
  1053d3:	50                   	push   %eax
  1053d4:	e8 07 fd ff ff       	call   1050e0 <vfs_resolve>
  1053d9:	5a                   	pop    %edx
  1053da:	8b 8c 24 28 01 00 00 	mov    0x128(%esp),%ecx
  1053e1:	85 c0                	test   %eax,%eax
  1053e3:	0f 84 d1 00 00 00    	je     1054ba <vfs_create+0x1ea>
  1053e9:	51                   	push   %ecx
  1053ea:	ff b4 24 28 01 00 00 	push   0x128(%esp)
  1053f1:	53                   	push   %ebx
  1053f2:	50                   	push   %eax
  1053f3:	e8 e8 fd ff ff       	call   1051e0 <vfs_create_in>
  1053f8:	83 c4 10             	add    $0x10,%esp
  1053fb:	81 c4 0c 01 00 00    	add    $0x10c,%esp
  105401:	5b                   	pop    %ebx
  105402:	5e                   	pop    %esi
  105403:	5f                   	pop    %edi
  105404:	5d                   	pop    %ebp
  105405:	c3                   	ret
  105406:	eb 18                	jmp    105420 <vfs_create+0x150>
  105408:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10540f:	00 
  105410:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  105417:	00 
  105418:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10541f:	00 
  105420:	c6 44 18 ff 00       	movb   $0x0,-0x1(%eax,%ebx,1)
  105425:	83 fa 01             	cmp    $0x1,%edx
  105428:	0f 84 42 ff ff ff    	je     105370 <vfs_create+0xa0>
  10542e:	89 d3                	mov    %edx,%ebx
  105430:	8d 52 ff             	lea    -0x1(%edx),%edx
  105433:	80 7c 18 ff 2f       	cmpb   $0x2f,-0x1(%eax,%ebx,1)
  105438:	74 e6                	je     105420 <vfs_create+0x150>
  10543a:	e9 36 ff ff ff       	jmp    105375 <vfs_create+0xa5>
  10543f:	90                   	nop
  105440:	89 c3                	mov    %eax,%ebx
  105442:	a1 20 f2 12 00       	mov    0x12f220,%eax
  105447:	eb 98                	jmp    1053e1 <vfs_create+0x111>
  105449:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  105450:	01 c2                	add    %eax,%edx
  105452:	e9 e4 fe ff ff       	jmp    10533b <vfs_create+0x6b>
  105457:	90                   	nop
  105458:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10545f:	00 
  105460:	8d 56 ff             	lea    -0x1(%esi),%edx
  105463:	83 fa 02             	cmp    $0x2,%edx
  105466:	76 47                	jbe    1054af <vfs_create+0x1df>
  105468:	89 f5                	mov    %esi,%ebp
  10546a:	31 d2                	xor    %edx,%edx
  10546c:	8d bc 24 80 00 00 00 	lea    0x80(%esp),%edi
  105473:	83 e5 fc             	and    $0xfffffffc,%ebp
  105476:	66 90                	xchg   %ax,%ax
  105478:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10547f:	00 
  105480:	8b 1c 10             	mov    (%eax,%edx,1),%ebx
  105483:	89 1c 17             	mov    %ebx,(%edi,%edx,1)
  105486:	83 c2 04             	add    $0x4,%edx
  105489:	39 ea                	cmp    %ebp,%edx
  10548b:	75 f3                	jne    105480 <vfs_create+0x1b0>
  10548d:	39 d6                	cmp    %edx,%esi
  10548f:	74 0e                	je     10549f <vfs_create+0x1cf>
  105491:	0f b6 1c 10          	movzbl (%eax,%edx,1),%ebx
  105495:	88 1c 17             	mov    %bl,(%edi,%edx,1)
  105498:	83 c2 01             	add    $0x1,%edx
  10549b:	39 d6                	cmp    %edx,%esi
  10549d:	7f f2                	jg     105491 <vfs_create+0x1c1>
  10549f:	89 f2                	mov    %esi,%edx
  1054a1:	e9 09 ff ff ff       	jmp    1053af <vfs_create+0xdf>
  1054a6:	89 e0                	mov    %esp,%eax
  1054a8:	89 e2                	mov    %esp,%edx
  1054aa:	e9 8c fe ff ff       	jmp    10533b <vfs_create+0x6b>
  1054af:	31 d2                	xor    %edx,%edx
  1054b1:	8d bc 24 80 00 00 00 	lea    0x80(%esp),%edi
  1054b8:	eb d7                	jmp    105491 <vfs_create+0x1c1>
  1054ba:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  1054bf:	e9 37 ff ff ff       	jmp    1053fb <vfs_create+0x12b>
  1054c4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  1054c8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1054cf:	00 

001054d0 <vfs_delete>:
  1054d0:	56                   	push   %esi
  1054d1:	53                   	push   %ebx
  1054d2:	83 ec 04             	sub    $0x4,%esp
  1054d5:	ff 74 24 10          	push   0x10(%esp)
  1054d9:	e8 02 fc ff ff       	call   1050e0 <vfs_resolve>
  1054de:	5a                   	pop    %edx
  1054df:	85 c0                	test   %eax,%eax
  1054e1:	74 5a                	je     10553d <vfs_delete+0x6d>
  1054e3:	89 c3                	mov    %eax,%ebx
  1054e5:	39 05 24 f2 12 00    	cmp    %eax,0x12f224
  1054eb:	74 50                	je     10553d <vfs_delete+0x6d>
  1054ed:	83 ec 0c             	sub    $0xc,%esp
  1054f0:	6a 08                	push   $0x8
  1054f2:	e8 39 d5 ff ff       	call   102a30 <perm_has_cap>
  1054f7:	83 c4 10             	add    $0x10,%esp
  1054fa:	85 c0                	test   %eax,%eax
  1054fc:	0f 84 c4 00 00 00    	je     1055c6 <vfs_delete+0xf6>
  105502:	e8 19 d3 ff ff       	call   102820 <perm_get_level>
  105507:	3b 43 2c             	cmp    0x2c(%ebx),%eax
  10550a:	0f 82 bd 00 00 00    	jb     1055cd <vfs_delete+0xfd>
  105510:	8b 73 20             	mov    0x20(%ebx),%esi
  105513:	83 fe 01             	cmp    $0x1,%esi
  105516:	0f 84 84 00 00 00    	je     1055a0 <vfs_delete+0xd0>
  10551c:	8b 4b 30             	mov    0x30(%ebx),%ecx
  10551f:	85 c9                	test   %ecx,%ecx
  105521:	74 1a                	je     10553d <vfs_delete+0x6d>
  105523:	8b 41 34             	mov    0x34(%ecx),%eax
  105526:	39 d8                	cmp    %ebx,%eax
  105528:	75 0f                	jne    105539 <vfs_delete+0x69>
  10552a:	e9 81 00 00 00       	jmp    1055b0 <vfs_delete+0xe0>
  10552f:	90                   	nop
  105530:	8b 50 38             	mov    0x38(%eax),%edx
  105533:	39 da                	cmp    %ebx,%edx
  105535:	74 11                	je     105548 <vfs_delete+0x78>
  105537:	89 d0                	mov    %edx,%eax
  105539:	85 c0                	test   %eax,%eax
  10553b:	75 f3                	jne    105530 <vfs_delete+0x60>
  10553d:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  105542:	eb 4e                	jmp    105592 <vfs_delete+0xc2>
  105544:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  105548:	8b 53 38             	mov    0x38(%ebx),%edx
  10554b:	89 50 38             	mov    %edx,0x38(%eax)
  10554e:	39 1d 20 f2 12 00    	cmp    %ebx,0x12f220
  105554:	74 68                	je     1055be <vfs_delete+0xee>
  105556:	85 f6                	test   %esi,%esi
  105558:	75 2a                	jne    105584 <vfs_delete+0xb4>
  10555a:	8b 73 28             	mov    0x28(%ebx),%esi
  10555d:	85 f6                	test   %esi,%esi
  10555f:	74 23                	je     105584 <vfs_delete+0xb4>
  105561:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  105568:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10556f:	00 
  105570:	89 f0                	mov    %esi,%eax
  105572:	83 ec 0c             	sub    $0xc,%esp
  105575:	8b 36                	mov    (%esi),%esi
  105577:	50                   	push   %eax
  105578:	e8 f3 c7 ff ff       	call   101d70 <kfree>
  10557d:	83 c4 10             	add    $0x10,%esp
  105580:	85 f6                	test   %esi,%esi
  105582:	75 ec                	jne    105570 <vfs_delete+0xa0>
  105584:	83 ec 0c             	sub    $0xc,%esp
  105587:	53                   	push   %ebx
  105588:	e8 e3 c7 ff ff       	call   101d70 <kfree>
  10558d:	83 c4 10             	add    $0x10,%esp
  105590:	31 c0                	xor    %eax,%eax
  105592:	83 c4 04             	add    $0x4,%esp
  105595:	5b                   	pop    %ebx
  105596:	5e                   	pop    %esi
  105597:	c3                   	ret
  105598:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10559f:	00 
  1055a0:	8b 43 34             	mov    0x34(%ebx),%eax
  1055a3:	85 c0                	test   %eax,%eax
  1055a5:	0f 84 71 ff ff ff    	je     10551c <vfs_delete+0x4c>
  1055ab:	eb 90                	jmp    10553d <vfs_delete+0x6d>
  1055ad:	8d 76 00             	lea    0x0(%esi),%esi
  1055b0:	8b 43 38             	mov    0x38(%ebx),%eax
  1055b3:	89 41 34             	mov    %eax,0x34(%ecx)
  1055b6:	39 1d 20 f2 12 00    	cmp    %ebx,0x12f220
  1055bc:	75 98                	jne    105556 <vfs_delete+0x86>
  1055be:	89 0d 20 f2 12 00    	mov    %ecx,0x12f220
  1055c4:	eb 90                	jmp    105556 <vfs_delete+0x86>
  1055c6:	b8 fd ff ff ff       	mov    $0xfffffffd,%eax
  1055cb:	eb c5                	jmp    105592 <vfs_delete+0xc2>
  1055cd:	b8 fc ff ff ff       	mov    $0xfffffffc,%eax
  1055d2:	eb be                	jmp    105592 <vfs_delete+0xc2>
  1055d4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  1055d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1055df:	00 

001055e0 <vfs_write>:
  1055e0:	55                   	push   %ebp
  1055e1:	57                   	push   %edi
  1055e2:	56                   	push   %esi
  1055e3:	53                   	push   %ebx
  1055e4:	83 ec 1c             	sub    $0x1c,%esp
  1055e7:	8b 7c 24 30          	mov    0x30(%esp),%edi
  1055eb:	85 ff                	test   %edi,%edi
  1055ed:	0f 84 2f 01 00 00    	je     105722 <vfs_write+0x142>
  1055f3:	8b 6f 20             	mov    0x20(%edi),%ebp
  1055f6:	85 ed                	test   %ebp,%ebp
  1055f8:	0f 85 24 01 00 00    	jne    105722 <vfs_write+0x142>
  1055fe:	83 ec 0c             	sub    $0xc,%esp
  105601:	6a 08                	push   $0x8
  105603:	e8 28 d4 ff ff       	call   102a30 <perm_has_cap>
  105608:	83 c4 10             	add    $0x10,%esp
  10560b:	85 c0                	test   %eax,%eax
  10560d:	0f 84 16 01 00 00    	je     105729 <vfs_write+0x149>
  105613:	e8 08 d2 ff ff       	call   102820 <perm_get_level>
  105618:	3b 47 2c             	cmp    0x2c(%edi),%eax
  10561b:	0f 82 0f 01 00 00    	jb     105730 <vfs_write+0x150>
  105621:	8b 4c 24 38          	mov    0x38(%esp),%ecx
  105625:	85 c9                	test   %ecx,%ecx
  105627:	0f 84 f1 00 00 00    	je     10571e <vfs_write+0x13e>
  10562d:	c7 44 24 08 00 00 00 	movl   $0x0,0x8(%esp)
  105634:	00 
  105635:	8b 5c 24 38          	mov    0x38(%esp),%ebx
  105639:	31 c0                	xor    %eax,%eax
  10563b:	89 7c 24 30          	mov    %edi,0x30(%esp)
  10563f:	90                   	nop
  105640:	89 44 24 0c          	mov    %eax,0xc(%esp)
  105644:	83 ec 0c             	sub    $0xc,%esp
  105647:	68 08 02 00 00       	push   $0x208
  10564c:	e8 5f c6 ff ff       	call   101cb0 <kmalloc>
  105651:	83 c4 10             	add    $0x10,%esp
  105654:	85 c0                	test   %eax,%eax
  105656:	0f 84 8c 00 00 00    	je     1056e8 <vfs_write+0x108>
  10565c:	89 d9                	mov    %ebx,%ecx
  10565e:	ba 00 02 00 00       	mov    $0x200,%edx
  105663:	8b 74 24 34          	mov    0x34(%esp),%esi
  105667:	8d 78 08             	lea    0x8(%eax),%edi
  10566a:	29 e9                	sub    %ebp,%ecx
  10566c:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  105672:	39 d1                	cmp    %edx,%ecx
  105674:	c7 40 04 00 00 00 00 	movl   $0x0,0x4(%eax)
  10567b:	0f 47 ca             	cmova  %edx,%ecx
  10567e:	01 ee                	add    %ebp,%esi
  105680:	8d 14 0e             	lea    (%esi,%ecx,1),%edx
  105683:	39 eb                	cmp    %ebp,%ebx
  105685:	74 0e                	je     105695 <vfs_write+0xb5>
  105687:	90                   	nop
  105688:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10568f:	00 
  105690:	a4                   	movsb  %ds:(%esi),%es:(%edi)
  105691:	39 f2                	cmp    %esi,%edx
  105693:	75 fb                	jne    105690 <vfs_write+0xb0>
  105695:	8b 54 24 08          	mov    0x8(%esp),%edx
  105699:	89 48 04             	mov    %ecx,0x4(%eax)
  10569c:	85 d2                	test   %edx,%edx
  10569e:	74 78                	je     105718 <vfs_write+0x138>
  1056a0:	8b 54 24 0c          	mov    0xc(%esp),%edx
  1056a4:	89 02                	mov    %eax,(%edx)
  1056a6:	01 cd                	add    %ecx,%ebp
  1056a8:	39 dd                	cmp    %ebx,%ebp
  1056aa:	72 94                	jb     105640 <vfs_write+0x60>
  1056ac:	8b 5c 24 08          	mov    0x8(%esp),%ebx
  1056b0:	8b 7c 24 30          	mov    0x30(%esp),%edi
  1056b4:	8b 77 28             	mov    0x28(%edi),%esi
  1056b7:	85 f6                	test   %esi,%esi
  1056b9:	74 19                	je     1056d4 <vfs_write+0xf4>
  1056bb:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  1056c0:	89 f0                	mov    %esi,%eax
  1056c2:	83 ec 0c             	sub    $0xc,%esp
  1056c5:	8b 36                	mov    (%esi),%esi
  1056c7:	50                   	push   %eax
  1056c8:	e8 a3 c6 ff ff       	call   101d70 <kfree>
  1056cd:	83 c4 10             	add    $0x10,%esp
  1056d0:	85 f6                	test   %esi,%esi
  1056d2:	75 ec                	jne    1056c0 <vfs_write+0xe0>
  1056d4:	89 5f 28             	mov    %ebx,0x28(%edi)
  1056d7:	31 c0                	xor    %eax,%eax
  1056d9:	89 6f 24             	mov    %ebp,0x24(%edi)
  1056dc:	83 c4 1c             	add    $0x1c,%esp
  1056df:	5b                   	pop    %ebx
  1056e0:	5e                   	pop    %esi
  1056e1:	5f                   	pop    %edi
  1056e2:	5d                   	pop    %ebp
  1056e3:	c3                   	ret
  1056e4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  1056e8:	8b 5c 24 08          	mov    0x8(%esp),%ebx
  1056ec:	85 db                	test   %ebx,%ebx
  1056ee:	74 14                	je     105704 <vfs_write+0x124>
  1056f0:	89 d8                	mov    %ebx,%eax
  1056f2:	83 ec 0c             	sub    $0xc,%esp
  1056f5:	8b 1b                	mov    (%ebx),%ebx
  1056f7:	50                   	push   %eax
  1056f8:	e8 73 c6 ff ff       	call   101d70 <kfree>
  1056fd:	83 c4 10             	add    $0x10,%esp
  105700:	85 db                	test   %ebx,%ebx
  105702:	75 ec                	jne    1056f0 <vfs_write+0x110>
  105704:	b8 fb ff ff ff       	mov    $0xfffffffb,%eax
  105709:	83 c4 1c             	add    $0x1c,%esp
  10570c:	5b                   	pop    %ebx
  10570d:	5e                   	pop    %esi
  10570e:	5f                   	pop    %edi
  10570f:	5d                   	pop    %ebp
  105710:	c3                   	ret
  105711:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  105718:	89 44 24 08          	mov    %eax,0x8(%esp)
  10571c:	eb 88                	jmp    1056a6 <vfs_write+0xc6>
  10571e:	31 db                	xor    %ebx,%ebx
  105720:	eb 92                	jmp    1056b4 <vfs_write+0xd4>
  105722:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  105727:	eb e0                	jmp    105709 <vfs_write+0x129>
  105729:	b8 fd ff ff ff       	mov    $0xfffffffd,%eax
  10572e:	eb d9                	jmp    105709 <vfs_write+0x129>
  105730:	b8 fc ff ff ff       	mov    $0xfffffffc,%eax
  105735:	eb d2                	jmp    105709 <vfs_write+0x129>
  105737:	90                   	nop
  105738:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10573f:	00 

00105740 <vfs_append>:
  105740:	55                   	push   %ebp
  105741:	57                   	push   %edi
  105742:	56                   	push   %esi
  105743:	53                   	push   %ebx
  105744:	83 ec 0c             	sub    $0xc,%esp
  105747:	8b 6c 24 20          	mov    0x20(%esp),%ebp
  10574b:	85 ed                	test   %ebp,%ebp
  10574d:	0f 84 0a 01 00 00    	je     10585d <vfs_append+0x11d>
  105753:	8b 55 20             	mov    0x20(%ebp),%edx
  105756:	85 d2                	test   %edx,%edx
  105758:	0f 85 ff 00 00 00    	jne    10585d <vfs_append+0x11d>
  10575e:	83 ec 0c             	sub    $0xc,%esp
  105761:	6a 08                	push   $0x8
  105763:	e8 c8 d2 ff ff       	call   102a30 <perm_has_cap>
  105768:	83 c4 10             	add    $0x10,%esp
  10576b:	85 c0                	test   %eax,%eax
  10576d:	0f 84 f1 00 00 00    	je     105864 <vfs_append+0x124>
  105773:	e8 a8 d0 ff ff       	call   102820 <perm_get_level>
  105778:	3b 45 2c             	cmp    0x2c(%ebp),%eax
  10577b:	0f 82 ea 00 00 00    	jb     10586b <vfs_append+0x12b>
  105781:	8b 44 24 28          	mov    0x28(%esp),%eax
  105785:	31 db                	xor    %ebx,%ebx
  105787:	85 c0                	test   %eax,%eax
  105789:	74 68                	je     1057f3 <vfs_append+0xb3>
  10578b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  105790:	8b 55 28             	mov    0x28(%ebp),%edx
  105793:	85 d2                	test   %edx,%edx
  105795:	74 69                	je     105800 <vfs_append+0xc0>
  105797:	90                   	nop
  105798:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10579f:	00 
  1057a0:	89 d0                	mov    %edx,%eax
  1057a2:	8b 12                	mov    (%edx),%edx
  1057a4:	85 d2                	test   %edx,%edx
  1057a6:	75 f8                	jne    1057a0 <vfs_append+0x60>
  1057a8:	8b 50 04             	mov    0x4(%eax),%edx
  1057ab:	81 fa ff 01 00 00    	cmp    $0x1ff,%edx
  1057b1:	77 4d                	ja     105800 <vfs_append+0xc0>
  1057b3:	be 00 02 00 00       	mov    $0x200,%esi
  1057b8:	29 d6                	sub    %edx,%esi
  1057ba:	8b 4c 24 28          	mov    0x28(%esp),%ecx
  1057be:	8d 7c 10 08          	lea    0x8(%eax,%edx,1),%edi
  1057c2:	29 d9                	sub    %ebx,%ecx
  1057c4:	39 f1                	cmp    %esi,%ecx
  1057c6:	0f 47 ce             	cmova  %esi,%ecx
  1057c9:	8b 74 24 24          	mov    0x24(%esp),%esi
  1057cd:	01 de                	add    %ebx,%esi
  1057cf:	8d 14 0e             	lea    (%esi,%ecx,1),%edx
  1057d2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  1057d8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  1057df:	00 
  1057e0:	a4                   	movsb  %ds:(%esi),%es:(%edi)
  1057e1:	39 d6                	cmp    %edx,%esi
  1057e3:	75 fb                	jne    1057e0 <vfs_append+0xa0>
  1057e5:	01 48 04             	add    %ecx,0x4(%eax)
  1057e8:	01 cb                	add    %ecx,%ebx
  1057ea:	01 4d 24             	add    %ecx,0x24(%ebp)
  1057ed:	3b 5c 24 28          	cmp    0x28(%esp),%ebx
  1057f1:	72 9d                	jb     105790 <vfs_append+0x50>
  1057f3:	31 c0                	xor    %eax,%eax
  1057f5:	83 c4 0c             	add    $0xc,%esp
  1057f8:	5b                   	pop    %ebx
  1057f9:	5e                   	pop    %esi
  1057fa:	5f                   	pop    %edi
  1057fb:	5d                   	pop    %ebp
  1057fc:	c3                   	ret
  1057fd:	8d 76 00             	lea    0x0(%esi),%esi
  105800:	83 ec 0c             	sub    $0xc,%esp
  105803:	68 08 02 00 00       	push   $0x208
  105808:	e8 a3 c4 ff ff       	call   101cb0 <kmalloc>
  10580d:	83 c4 10             	add    $0x10,%esp
  105810:	85 c0                	test   %eax,%eax
  105812:	74 3c                	je     105850 <vfs_append+0x110>
  105814:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  10581a:	8b 55 28             	mov    0x28(%ebp),%edx
  10581d:	c7 40 04 00 00 00 00 	movl   $0x0,0x4(%eax)
  105824:	85 d2                	test   %edx,%edx
  105826:	75 18                	jne    105840 <vfs_append+0x100>
  105828:	89 45 28             	mov    %eax,0x28(%ebp)
  10582b:	31 d2                	xor    %edx,%edx
  10582d:	be 00 02 00 00       	mov    $0x200,%esi
  105832:	eb 86                	jmp    1057ba <vfs_append+0x7a>
  105834:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  105838:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10583f:	00 
  105840:	89 d1                	mov    %edx,%ecx
  105842:	8b 12                	mov    (%edx),%edx
  105844:	85 d2                	test   %edx,%edx
  105846:	75 f8                	jne    105840 <vfs_append+0x100>
  105848:	89 01                	mov    %eax,(%ecx)
  10584a:	eb df                	jmp    10582b <vfs_append+0xeb>
  10584c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  105850:	83 c4 0c             	add    $0xc,%esp
  105853:	b8 fb ff ff ff       	mov    $0xfffffffb,%eax
  105858:	5b                   	pop    %ebx
  105859:	5e                   	pop    %esi
  10585a:	5f                   	pop    %edi
  10585b:	5d                   	pop    %ebp
  10585c:	c3                   	ret
  10585d:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  105862:	eb 91                	jmp    1057f5 <vfs_append+0xb5>
  105864:	b8 fd ff ff ff       	mov    $0xfffffffd,%eax
  105869:	eb 8a                	jmp    1057f5 <vfs_append+0xb5>
  10586b:	b8 fc ff ff ff       	mov    $0xfffffffc,%eax
  105870:	eb 83                	jmp    1057f5 <vfs_append+0xb5>
  105872:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  105878:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10587f:	00 

00105880 <vfs_read_at>:
  105880:	55                   	push   %ebp
  105881:	57                   	push   %edi
  105882:	56                   	push   %esi
  105883:	53                   	push   %ebx
  105884:	8b 54 24 14          	mov    0x14(%esp),%edx
  105888:	8b 4c 24 18          	mov    0x18(%esp),%ecx
  10588c:	8b 6c 24 20          	mov    0x20(%esp),%ebp
  105890:	85 d2                	test   %edx,%edx
  105892:	0f 84 b9 00 00 00    	je     105951 <vfs_read_at+0xd1>
  105898:	8b 5a 20             	mov    0x20(%edx),%ebx
  10589b:	85 db                	test   %ebx,%ebx
  10589d:	0f 85 ae 00 00 00    	jne    105951 <vfs_read_at+0xd1>
  1058a3:	8b 44 24 1c          	mov    0x1c(%esp),%eax
  1058a7:	85 c0                	test   %eax,%eax
  1058a9:	0f 84 a2 00 00 00    	je     105951 <vfs_read_at+0xd1>
  1058af:	85 ed                	test   %ebp,%ebp
  1058b1:	0f 84 9a 00 00 00    	je     105951 <vfs_read_at+0xd1>
  1058b7:	31 c0                	xor    %eax,%eax
  1058b9:	3b 4a 24             	cmp    0x24(%edx),%ecx
  1058bc:	73 1f                	jae    1058dd <vfs_read_at+0x5d>
  1058be:	8b 52 28             	mov    0x28(%edx),%edx
  1058c1:	85 d2                	test   %edx,%edx
  1058c3:	74 18                	je     1058dd <vfs_read_at+0x5d>
  1058c5:	89 c8                	mov    %ecx,%eax
  1058c7:	c1 e8 09             	shr    $0x9,%eax
  1058ca:	74 20                	je     1058ec <vfs_read_at+0x6c>
  1058cc:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  1058d0:	8b 12                	mov    (%edx),%edx
  1058d2:	83 e8 01             	sub    $0x1,%eax
  1058d5:	74 11                	je     1058e8 <vfs_read_at+0x68>
  1058d7:	85 d2                	test   %edx,%edx
  1058d9:	75 f5                	jne    1058d0 <vfs_read_at+0x50>
  1058db:	31 c0                	xor    %eax,%eax
  1058dd:	5b                   	pop    %ebx
  1058de:	5e                   	pop    %esi
  1058df:	5f                   	pop    %edi
  1058e0:	5d                   	pop    %ebp
  1058e1:	c3                   	ret
  1058e2:	8d b6 00 00 00 00    	lea    0x0(%esi),%esi
  1058e8:	85 d2                	test   %edx,%edx
  1058ea:	74 ef                	je     1058db <vfs_read_at+0x5b>
  1058ec:	89 c8                	mov    %ecx,%eax
  1058ee:	31 db                	xor    %ebx,%ebx
  1058f0:	25 ff 01 00 00       	and    $0x1ff,%eax
  1058f5:	83 ed 01             	sub    $0x1,%ebp
  1058f8:	75 12                	jne    10590c <vfs_read_at+0x8c>
  1058fa:	eb 51                	jmp    10594d <vfs_read_at+0xcd>
  1058fc:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  105900:	8b 12                	mov    (%edx),%edx
  105902:	39 eb                	cmp    %ebp,%ebx
  105904:	73 35                	jae    10593b <vfs_read_at+0xbb>
  105906:	85 d2                	test   %edx,%edx
  105908:	74 31                	je     10593b <vfs_read_at+0xbb>
  10590a:	31 c0                	xor    %eax,%eax
  10590c:	8b 4a 04             	mov    0x4(%edx),%ecx
  10590f:	39 c8                	cmp    %ecx,%eax
  105911:	73 ed                	jae    105900 <vfs_read_at+0x80>
  105913:	89 ee                	mov    %ebp,%esi
  105915:	29 c1                	sub    %eax,%ecx
  105917:	29 de                	sub    %ebx,%esi
  105919:	39 f1                	cmp    %esi,%ecx
  10591b:	0f 47 ce             	cmova  %esi,%ecx
  10591e:	85 c9                	test   %ecx,%ecx
  105920:	74 13                	je     105935 <vfs_read_at+0xb5>
  105922:	8b 7c 24 1c          	mov    0x1c(%esp),%edi
  105926:	8d 74 02 08          	lea    0x8(%edx,%eax,1),%esi
  10592a:	8d 04 0e             	lea    (%esi,%ecx,1),%eax
  10592d:	01 df                	add    %ebx,%edi
  10592f:	90                   	nop
  105930:	a4                   	movsb  %ds:(%esi),%es:(%edi)
  105931:	39 c6                	cmp    %eax,%esi
  105933:	75 fb                	jne    105930 <vfs_read_at+0xb0>
  105935:	01 cb                	add    %ecx,%ebx
  105937:	39 eb                	cmp    %ebp,%ebx
  105939:	72 c5                	jb     105900 <vfs_read_at+0x80>
  10593b:	01 5c 24 1c          	add    %ebx,0x1c(%esp)
  10593f:	89 d8                	mov    %ebx,%eax
  105941:	8b 7c 24 1c          	mov    0x1c(%esp),%edi
  105945:	c6 07 00             	movb   $0x0,(%edi)
  105948:	5b                   	pop    %ebx
  105949:	5e                   	pop    %esi
  10594a:	5f                   	pop    %edi
  10594b:	5d                   	pop    %ebp
  10594c:	c3                   	ret
  10594d:	31 c0                	xor    %eax,%eax
  10594f:	eb f0                	jmp    105941 <vfs_read_at+0xc1>
  105951:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  105956:	eb 85                	jmp    1058dd <vfs_read_at+0x5d>
  105958:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10595f:	00 

00105960 <vfs_read>:
  105960:	ff 74 24 0c          	push   0xc(%esp)
  105964:	ff 74 24 0c          	push   0xc(%esp)
  105968:	6a 00                	push   $0x0
  10596a:	ff 74 24 10          	push   0x10(%esp)
  10596e:	e8 0d ff ff ff       	call   105880 <vfs_read_at>
  105973:	83 c4 10             	add    $0x10,%esp
  105976:	c3                   	ret
  105977:	90                   	nop
  105978:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  10597f:	00 

00105980 <vfs_list>:
  105980:	53                   	push   %ebx
  105981:	83 ec 08             	sub    $0x8,%esp
  105984:	a1 20 f2 12 00       	mov    0x12f220,%eax
  105989:	8b 54 24 10          	mov    0x10(%esp),%edx
  10598d:	80 3a 00             	cmpb   $0x0,(%edx)
  105990:	0f 85 d2 00 00 00    	jne    105a68 <vfs_list+0xe8>
  105996:	85 c0                	test   %eax,%eax
  105998:	0f 84 f2 00 00 00    	je     105a90 <vfs_list+0x110>
  10599e:	83 78 20 01          	cmpl   $0x1,0x20(%eax)
  1059a2:	0f 85 d0 00 00 00    	jne    105a78 <vfs_list+0xf8>
  1059a8:	8b 58 34             	mov    0x34(%eax),%ebx
  1059ab:	85 db                	test   %ebx,%ebx
  1059ad:	75 60                	jne    105a0f <vfs_list+0x8f>
  1059af:	e9 f4 00 00 00       	jmp    105aa8 <vfs_list+0x128>
  1059b4:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  1059b8:	83 ec 0c             	sub    $0xc,%esp
  1059bb:	68 16 69 10 00       	push   $0x106916
  1059c0:	e8 5b af ff ff       	call   100920 <console_puts>
  1059c5:	83 c4 10             	add    $0x10,%esp
  1059c8:	83 ec 0c             	sub    $0xc,%esp
  1059cb:	53                   	push   %ebx
  1059cc:	e8 4f af ff ff       	call   100920 <console_puts>
  1059d1:	8b 4b 20             	mov    0x20(%ebx),%ecx
  1059d4:	83 c4 10             	add    $0x10,%esp
  1059d7:	85 c9                	test   %ecx,%ecx
  1059d9:	74 55                	je     105a30 <vfs_list+0xb0>
  1059db:	83 ec 0c             	sub    $0xc,%esp
  1059de:	68 25 69 10 00       	push   $0x106925
  1059e3:	e8 38 af ff ff       	call   100920 <console_puts>
  1059e8:	58                   	pop    %eax
  1059e9:	ff 73 2c             	push   0x2c(%ebx)
  1059ec:	e8 cf cb ff ff       	call   1025c0 <perm_level_name>
  1059f1:	89 04 24             	mov    %eax,(%esp)
  1059f4:	e8 27 af ff ff       	call   100920 <console_puts>
  1059f9:	c7 04 24 4f 60 10 00 	movl   $0x10604f,(%esp)
  105a00:	e8 1b af ff ff       	call   100920 <console_puts>
  105a05:	8b 5b 38             	mov    0x38(%ebx),%ebx
  105a08:	83 c4 10             	add    $0x10,%esp
  105a0b:	85 db                	test   %ebx,%ebx
  105a0d:	74 51                	je     105a60 <vfs_list+0xe0>
  105a0f:	83 7b 20 01          	cmpl   $0x1,0x20(%ebx)
  105a13:	75 a3                	jne    1059b8 <vfs_list+0x38>
  105a15:	83 ec 0c             	sub    $0xc,%esp
  105a18:	68 0e 69 10 00       	push   $0x10690e
  105a1d:	e8 fe ae ff ff       	call   100920 <console_puts>
  105a22:	83 c4 10             	add    $0x10,%esp
  105a25:	eb a1                	jmp    1059c8 <vfs_list+0x48>
  105a27:	90                   	nop
  105a28:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  105a2f:	00 
  105a30:	83 ec 0c             	sub    $0xc,%esp
  105a33:	68 38 61 10 00       	push   $0x106138
  105a38:	e8 e3 ae ff ff       	call   100920 <console_puts>
  105a3d:	5a                   	pop    %edx
  105a3e:	ff 73 24             	push   0x24(%ebx)
  105a41:	e8 6a af ff ff       	call   1009b0 <console_put_dec>
  105a46:	c7 04 24 1e 69 10 00 	movl   $0x10691e,(%esp)
  105a4d:	e8 ce ae ff ff       	call   100920 <console_puts>
  105a52:	83 c4 10             	add    $0x10,%esp
  105a55:	eb 84                	jmp    1059db <vfs_list+0x5b>
  105a57:	90                   	nop
  105a58:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  105a5f:	00 
  105a60:	83 c4 08             	add    $0x8,%esp
  105a63:	5b                   	pop    %ebx
  105a64:	c3                   	ret
  105a65:	8d 76 00             	lea    0x0(%esi),%esi
  105a68:	52                   	push   %edx
  105a69:	e8 72 f6 ff ff       	call   1050e0 <vfs_resolve>
  105a6e:	5b                   	pop    %ebx
  105a6f:	e9 22 ff ff ff       	jmp    105996 <vfs_list+0x16>
  105a74:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  105a78:	c7 44 24 10 e6 68 10 	movl   $0x1068e6,0x10(%esp)
  105a7f:	00 
  105a80:	83 c4 08             	add    $0x8,%esp
  105a83:	5b                   	pop    %ebx
  105a84:	e9 97 ae ff ff       	jmp    100920 <console_puts>
  105a89:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  105a90:	c7 44 24 10 d2 68 10 	movl   $0x1068d2,0x10(%esp)
  105a97:	00 
  105a98:	83 c4 08             	add    $0x8,%esp
  105a9b:	5b                   	pop    %ebx
  105a9c:	e9 7f ae ff ff       	jmp    100920 <console_puts>
  105aa1:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi
  105aa8:	c7 44 24 10 fb 68 10 	movl   $0x1068fb,0x10(%esp)
  105aaf:	00 
  105ab0:	83 c4 08             	add    $0x8,%esp
  105ab3:	5b                   	pop    %ebx
  105ab4:	e9 67 ae ff ff       	jmp    100920 <console_puts>
  105ab9:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi

00105ac0 <vfs_set_cwd>:
  105ac0:	ff 74 24 04          	push   0x4(%esp)
  105ac4:	e8 17 f6 ff ff       	call   1050e0 <vfs_resolve>
  105ac9:	5a                   	pop    %edx
  105aca:	85 c0                	test   %eax,%eax
  105acc:	74 12                	je     105ae0 <vfs_set_cwd+0x20>
  105ace:	83 78 20 01          	cmpl   $0x1,0x20(%eax)
  105ad2:	75 0c                	jne    105ae0 <vfs_set_cwd+0x20>
  105ad4:	a3 20 f2 12 00       	mov    %eax,0x12f220
  105ad9:	31 c0                	xor    %eax,%eax
  105adb:	c3                   	ret
  105adc:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  105ae0:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  105ae5:	c3                   	ret
  105ae6:	66 90                	xchg   %ax,%ax
  105ae8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  105aef:	00 

00105af0 <vfs_get_cwd_path>:
  105af0:	55                   	push   %ebp
  105af1:	57                   	push   %edi
  105af2:	56                   	push   %esi
  105af3:	53                   	push   %ebx
  105af4:	83 c4 80             	add    $0xffffff80,%esp
  105af7:	8b b4 24 94 00 00 00 	mov    0x94(%esp),%esi
  105afe:	8b 9c 24 98 00 00 00 	mov    0x98(%esp),%ebx
  105b05:	85 f6                	test   %esi,%esi
  105b07:	0f 84 f7 00 00 00    	je     105c04 <vfs_get_cwd_path+0x114>
  105b0d:	85 db                	test   %ebx,%ebx
  105b0f:	0f 84 ef 00 00 00    	je     105c04 <vfs_get_cwd_path+0x114>
  105b15:	a1 20 f2 12 00       	mov    0x12f220,%eax
  105b1a:	85 c0                	test   %eax,%eax
  105b1c:	0f 84 ec 00 00 00    	je     105c0e <vfs_get_cwd_path+0x11e>
  105b22:	8b 0d 24 f2 12 00    	mov    0x12f224,%ecx
  105b28:	31 ff                	xor    %edi,%edi
  105b2a:	eb 21                	jmp    105b4d <vfs_get_cwd_path+0x5d>
  105b2c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  105b30:	83 ff 20             	cmp    $0x20,%edi
  105b33:	0f 84 be 00 00 00    	je     105bf7 <vfs_get_cwd_path+0x107>
  105b39:	8d 57 01             	lea    0x1(%edi),%edx
  105b3c:	89 44 94 fc          	mov    %eax,-0x4(%esp,%edx,4)
  105b40:	8b 40 30             	mov    0x30(%eax),%eax
  105b43:	85 c0                	test   %eax,%eax
  105b45:	0f 84 b1 00 00 00    	je     105bfc <vfs_get_cwd_path+0x10c>
  105b4b:	89 d7                	mov    %edx,%edi
  105b4d:	39 c1                	cmp    %eax,%ecx
  105b4f:	75 df                	jne    105b30 <vfs_get_cwd_path+0x40>
  105b51:	83 ef 01             	sub    $0x1,%edi
  105b54:	c6 06 2f             	movb   $0x2f,(%esi)
  105b57:	83 ff ff             	cmp    $0xffffffff,%edi
  105b5a:	0f 84 b1 00 00 00    	je     105c11 <vfs_get_cwd_path+0x121>
  105b60:	83 eb 01             	sub    $0x1,%ebx
  105b63:	b8 01 00 00 00       	mov    $0x1,%eax
  105b68:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  105b6f:	00 
  105b70:	39 d8                	cmp    %ebx,%eax
  105b72:	73 5d                	jae    105bd1 <vfs_get_cwd_path+0xe1>
  105b74:	8b 2c bc             	mov    (%esp,%edi,4),%ebp
  105b77:	0f b6 55 00          	movzbl 0x0(%ebp),%edx
  105b7b:	84 d2                	test   %dl,%dl
  105b7d:	74 71                	je     105bf0 <vfs_get_cwd_path+0x100>
  105b7f:	29 c5                	sub    %eax,%ebp
  105b81:	eb 21                	jmp    105ba4 <vfs_get_cwd_path+0xb4>
  105b83:	eb 1b                	jmp    105ba0 <vfs_get_cwd_path+0xb0>
  105b85:	8d 76 00             	lea    0x0(%esi),%esi
  105b88:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  105b8f:	00 
  105b90:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  105b97:	00 
  105b98:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  105b9f:	00 
  105ba0:	84 c9                	test   %cl,%cl
  105ba2:	74 15                	je     105bb9 <vfs_get_cwd_path+0xc9>
  105ba4:	83 c0 01             	add    $0x1,%eax
  105ba7:	88 54 06 ff          	mov    %dl,-0x1(%esi,%eax,1)
  105bab:	0f b6 54 05 00       	movzbl 0x0(%ebp,%eax,1),%edx
  105bb0:	39 d8                	cmp    %ebx,%eax
  105bb2:	0f 92 c1             	setb   %cl
  105bb5:	84 d2                	test   %dl,%dl
  105bb7:	75 e7                	jne    105ba0 <vfs_get_cwd_path+0xb0>
  105bb9:	85 ff                	test   %edi,%edi
  105bbb:	74 23                	je     105be0 <vfs_get_cwd_path+0xf0>
  105bbd:	84 c9                	test   %cl,%cl
  105bbf:	74 1f                	je     105be0 <vfs_get_cwd_path+0xf0>
  105bc1:	8d 14 06             	lea    (%esi,%eax,1),%edx
  105bc4:	83 c0 01             	add    $0x1,%eax
  105bc7:	83 ef 01             	sub    $0x1,%edi
  105bca:	c6 02 2f             	movb   $0x2f,(%edx)
  105bcd:	39 d8                	cmp    %ebx,%eax
  105bcf:	72 a3                	jb     105b74 <vfs_get_cwd_path+0x84>
  105bd1:	c6 04 06 00          	movb   $0x0,(%esi,%eax,1)
  105bd5:	83 ec 80             	sub    $0xffffff80,%esp
  105bd8:	5b                   	pop    %ebx
  105bd9:	5e                   	pop    %esi
  105bda:	5f                   	pop    %edi
  105bdb:	5d                   	pop    %ebp
  105bdc:	c3                   	ret
  105bdd:	8d 76 00             	lea    0x0(%esi),%esi
  105be0:	83 ef 01             	sub    $0x1,%edi
  105be3:	72 ec                	jb     105bd1 <vfs_get_cwd_path+0xe1>
  105be5:	eb 89                	jmp    105b70 <vfs_get_cwd_path+0x80>
  105be7:	90                   	nop
  105be8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  105bef:	00 
  105bf0:	b9 01 00 00 00       	mov    $0x1,%ecx
  105bf5:	eb c2                	jmp    105bb9 <vfs_get_cwd_path+0xc9>
  105bf7:	bf 1f 00 00 00       	mov    $0x1f,%edi
  105bfc:	c6 06 2f             	movb   $0x2f,(%esi)
  105bff:	e9 5c ff ff ff       	jmp    105b60 <vfs_get_cwd_path+0x70>
  105c04:	83 ec 80             	sub    $0xffffff80,%esp
  105c07:	31 c0                	xor    %eax,%eax
  105c09:	5b                   	pop    %ebx
  105c0a:	5e                   	pop    %esi
  105c0b:	5f                   	pop    %edi
  105c0c:	5d                   	pop    %ebp
  105c0d:	c3                   	ret
  105c0e:	c6 06 2f             	movb   $0x2f,(%esi)
  105c11:	b8 01 00 00 00       	mov    $0x1,%eax
  105c16:	eb b9                	jmp    105bd1 <vfs_get_cwd_path+0xe1>
  105c18:	66 90                	xchg   %ax,%ax
  105c1a:	66 90                	xchg   %ax,%ax
  105c1c:	66 90                	xchg   %ax,%ax
  105c1e:	66 90                	xchg   %ax,%ax

00105c20 <vmm_init>:
  105c20:	57                   	push   %edi
  105c21:	31 c0                	xor    %eax,%eax
  105c23:	56                   	push   %esi
  105c24:	53                   	push   %ebx
  105c25:	eb 19                	jmp    105c40 <vmm_init+0x20>
  105c27:	90                   	nop
  105c28:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  105c2f:	00 
  105c30:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  105c37:	00 
  105c38:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  105c3f:	00 
  105c40:	c7 04 85 00 00 15 00 	movl   $0x2,0x150000(,%eax,4)
  105c47:	02 00 00 00 
  105c4b:	c7 04 85 04 00 15 00 	movl   $0x2,0x150004(,%eax,4)
  105c52:	02 00 00 00 
  105c56:	83 c0 02             	add    $0x2,%eax
  105c59:	3d 00 04 00 00       	cmp    $0x400,%eax
  105c5e:	75 e0                	jne    105c40 <vmm_init+0x20>
  105c60:	bf 00 00 13 00       	mov    $0x130000,%edi
  105c65:	bb 00 00 40 00       	mov    $0x400000,%ebx
  105c6a:	31 f6                	xor    %esi,%esi
  105c6c:	89 f0                	mov    %esi,%eax
  105c6e:	89 fa                	mov    %edi,%edx
  105c70:	c1 e0 16             	shl    $0x16,%eax
  105c73:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  105c78:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  105c7f:	00 
  105c80:	89 c1                	mov    %eax,%ecx
  105c82:	05 00 10 00 00       	add    $0x1000,%eax
  105c87:	83 c2 04             	add    $0x4,%edx
  105c8a:	83 c9 03             	or     $0x3,%ecx
  105c8d:	89 4a fc             	mov    %ecx,-0x4(%edx)
  105c90:	39 d8                	cmp    %ebx,%eax
  105c92:	75 ec                	jne    105c80 <vmm_init+0x60>
  105c94:	89 fa                	mov    %edi,%edx
  105c96:	8d 98 00 00 40 00    	lea    0x400000(%eax),%ebx
  105c9c:	81 c7 00 10 00 00    	add    $0x1000,%edi
  105ca2:	83 ca 03             	or     $0x3,%edx
  105ca5:	89 14 b5 00 00 15 00 	mov    %edx,0x150000(,%esi,4)
  105cac:	83 c6 01             	add    $0x1,%esi
  105caf:	83 fe 20             	cmp    $0x20,%esi
  105cb2:	75 b8                	jne    105c6c <vmm_init+0x4c>
  105cb4:	b8 00 00 15 00       	mov    $0x150000,%eax
  105cb9:	0f 22 d8             	mov    %eax,%cr3
  105cbc:	0f 20 c0             	mov    %cr0,%eax
  105cbf:	0d 00 00 00 80       	or     $0x80000000,%eax
  105cc4:	0f 22 c0             	mov    %eax,%cr0
  105cc7:	83 ec 0c             	sub    $0xc,%esp
  105cca:	68 a8 75 10 00       	push   $0x1075a8
  105ccf:	e8 4c ac ff ff       	call   100920 <console_puts>
  105cd4:	c7 04 24 80 00 00 00 	movl   $0x80,(%esp)
  105cdb:	e8 d0 ac ff ff       	call   1009b0 <console_put_dec>
  105ce0:	c7 04 24 2e 69 10 00 	movl   $0x10692e,(%esp)
  105ce7:	e8 34 ac ff ff       	call   100920 <console_puts>
  105cec:	83 c4 10             	add    $0x10,%esp
  105cef:	5b                   	pop    %ebx
  105cf0:	5e                   	pop    %esi
  105cf1:	5f                   	pop    %edi
  105cf2:	c3                   	ret
  105cf3:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  105cf8:	2e 8d b4 26 00 00 00 	lea    %cs:0x0(%esi,%eiz,1),%esi
  105cff:	00 

00105d00 <vmm_map_page>:
  105d00:	55                   	push   %ebp
  105d01:	57                   	push   %edi
  105d02:	56                   	push   %esi
  105d03:	53                   	push   %ebx
  105d04:	83 ec 1c             	sub    $0x1c,%esp
  105d07:	8b 7c 24 34          	mov    0x34(%esp),%edi
  105d0b:	8b 5c 24 30          	mov    0x30(%esp),%ebx
  105d0f:	81 e7 ff 0f 00 00    	and    $0xfff,%edi
  105d15:	0f 85 f4 00 00 00    	jne    105e0f <vmm_map_page+0x10f>
  105d1b:	89 de                	mov    %ebx,%esi
  105d1d:	8b 44 24 38          	mov    0x38(%esp),%eax
  105d21:	89 d9                	mov    %ebx,%ecx
  105d23:	c1 ee 0c             	shr    $0xc,%esi
  105d26:	c1 e9 16             	shr    $0x16,%ecx
  105d29:	81 e6 ff 03 00 00    	and    $0x3ff,%esi
  105d2f:	85 c0                	test   %eax,%eax
  105d31:	75 3d                	jne    105d70 <vmm_map_page+0x70>
  105d33:	83 f9 1f             	cmp    $0x1f,%ecx
  105d36:	0f 86 b1 00 00 00    	jbe    105ded <vmm_map_page+0xed>
  105d3c:	8b 2c 8d 00 00 15 00 	mov    0x150000(,%ecx,4),%ebp
  105d43:	f7 c5 01 00 00 00    	test   $0x1,%ebp
  105d49:	74 55                	je     105da0 <vmm_map_page+0xa0>
  105d4b:	8b 44 24 34          	mov    0x34(%esp),%eax
  105d4f:	81 e5 00 f0 ff ff    	and    $0xfffff000,%ebp
  105d55:	09 f8                	or     %edi,%eax
  105d57:	83 c8 03             	or     $0x3,%eax
  105d5a:	89 44 b5 00          	mov    %eax,0x0(%ebp,%esi,4)
  105d5e:	0f 01 3b             	invlpg (%ebx)
  105d61:	31 c0                	xor    %eax,%eax
  105d63:	83 c4 1c             	add    $0x1c,%esp
  105d66:	5b                   	pop    %ebx
  105d67:	5e                   	pop    %esi
  105d68:	5f                   	pop    %edi
  105d69:	5d                   	pop    %ebp
  105d6a:	c3                   	ret
  105d6b:	2e 8d 74 26 00       	lea    %cs:0x0(%esi,%eiz,1),%esi
  105d70:	bf 04 00 00 00       	mov    $0x4,%edi
  105d75:	83 f9 1f             	cmp    $0x1f,%ecx
  105d78:	77 c2                	ja     105d3c <vmm_map_page+0x3c>
  105d7a:	8b 54 24 34          	mov    0x34(%esp),%edx
  105d7e:	89 c8                	mov    %ecx,%eax
  105d80:	83 0c 8d 00 00 15 00 	orl    $0x4,0x150000(,%ecx,4)
  105d87:	04 
  105d88:	c1 e0 0a             	shl    $0xa,%eax
  105d8b:	01 f0                	add    %esi,%eax
  105d8d:	83 ca 07             	or     $0x7,%edx
  105d90:	89 14 85 00 00 13 00 	mov    %edx,0x130000(,%eax,4)
  105d97:	0f 01 3b             	invlpg (%ebx)
  105d9a:	eb c5                	jmp    105d61 <vmm_map_page+0x61>
  105d9c:	8d 74 26 00          	lea    0x0(%esi,%eiz,1),%esi
  105da0:	89 4c 24 0c          	mov    %ecx,0xc(%esp)
  105da4:	e8 27 d1 ff ff       	call   102ed0 <pmm_alloc_page>
  105da9:	89 c5                	mov    %eax,%ebp
  105dab:	85 c0                	test   %eax,%eax
  105dad:	74 60                	je     105e0f <vmm_map_page+0x10f>
  105daf:	3d ff ff ff 07       	cmp    $0x7ffffff,%eax
  105db4:	8b 4c 24 0c          	mov    0xc(%esp),%ecx
  105db8:	77 49                	ja     105e03 <vmm_map_page+0x103>
  105dba:	8d 90 00 10 00 00    	lea    0x1000(%eax),%edx
  105dc0:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  105dc6:	83 c0 08             	add    $0x8,%eax
  105dc9:	c7 40 fc 00 00 00 00 	movl   $0x0,-0x4(%eax)
  105dd0:	39 c2                	cmp    %eax,%edx
  105dd2:	75 ec                	jne    105dc0 <vmm_map_page+0xc0>
  105dd4:	09 fd                	or     %edi,%ebp
  105dd6:	b8 00 00 15 00       	mov    $0x150000,%eax
  105ddb:	83 cd 03             	or     $0x3,%ebp
  105dde:	89 2c 8d 00 00 15 00 	mov    %ebp,0x150000(,%ecx,4)
  105de5:	0f 22 d8             	mov    %eax,%cr3
  105de8:	e9 5e ff ff ff       	jmp    105d4b <vmm_map_page+0x4b>
  105ded:	8b 54 24 34          	mov    0x34(%esp),%edx
  105df1:	c1 e1 0a             	shl    $0xa,%ecx
  105df4:	8d 04 31             	lea    (%ecx,%esi,1),%eax
  105df7:	83 ca 03             	or     $0x3,%edx
  105dfa:	89 14 85 00 00 13 00 	mov    %edx,0x130000(,%eax,4)
  105e01:	eb 94                	jmp    105d97 <vmm_map_page+0x97>
  105e03:	83 ec 0c             	sub    $0xc,%esp
  105e06:	50                   	push   %eax
  105e07:	e8 44 d1 ff ff       	call   102f50 <pmm_free_page>
  105e0c:	83 c4 10             	add    $0x10,%esp
  105e0f:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
  105e14:	e9 4a ff ff ff       	jmp    105d63 <vmm_map_page+0x63>
  105e19:	8d b4 26 00 00 00 00 	lea    0x0(%esi,%eiz,1),%esi

00105e20 <vmm_get_mapped_mb>:
  105e20:	b8 80 00 00 00       	mov    $0x80,%eax
  105e25:	c3                   	ret
