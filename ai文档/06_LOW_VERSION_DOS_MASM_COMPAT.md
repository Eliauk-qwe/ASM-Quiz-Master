# 低版本 DOS + MASM 兼容规范

## 汇编模式

必须使用：

```asm
.MODEL SMALL
.STACK 100H
.DATA
.CODE
```

入口：

```asm
MAIN PROC
    mov ax, @data
    mov ds, ax
    mov ah, 4Ch
    int 21h
MAIN ENDP
END MAIN
```

## 禁止使用的内容

禁止 EAX/EBX/ECX/EDX、ESI/EDI/EBP/ESP、`.386`、`.486`、`.MODEL FLAT`、32 位寻址、Windows API、Linux syscall、NASM 的 org 100h COM 风格、中文界面字符串、长文件名。

## 文件名规范

为了低版本 DOS 兼容，使用 8.3 文件名：`QUIZ.ASM`、`QUIZ.OBJ`、`QUIZ.EXE`、`SCORE.TXT`。

## 字符串输出

DOS `int 21h AH=09h` 要求字符串以 `$` 结尾：

```asm
Msg DB 'Hello$'
lea dx, Msg
mov ah, 09h
int 21h
```

换行：

```asm
CRLF DB 13,10,'$'
```

## 单字符输入

```asm
mov ah, 01h
int 21h
```

等待按键但不回显：

```asm
mov ah, 08h
int 21h
```

## 清屏

使用 BIOS `int 10h AH=06h`。

```asm
mov ax, 0600h
mov bh, 07h
mov cx, 0000h
mov dx, 184Fh
int 10h
mov ah, 02h
mov bh, 00h
mov dx, 0000h
int 10h
```

## 彩色输出

使用 BIOS `int 10h AH=09h`：

```asm
mov ah, 09h
mov al, 'A'
mov bh, 00h
mov bl, 0Eh
mov cx, 1
int 10h
```

注意 AH=09h 输出字符后，光标不一定自动移动，所以彩色字符串输出时要手动移动光标。

## 光标控制

获取光标：

```asm
mov ah, 03h
mov bh, 00h
int 10h
```

设置光标：

```asm
mov ah, 02h
mov bh, 00h
int 10h
```

## 数字输出

DOS 没有直接输出十进制数字的功能，需要自己把数字转成 ASCII。成绩范围 0-100，需要额外处理 100。

## 文件创建和写入

创建文件用 AH=3Ch，写文件用 AH=40h，关闭文件用 AH=3Eh。

## 段寄存器

程序开始必须初始化 DS：

```asm
mov ax, @data
mov ds, ax
```

## 栈

使用 `.STACK 100H`。子程序中如果使用寄存器，建议保护现场。

## ASCII 界面

为了低版本兼容，边框使用普通 ASCII，不要使用 Unicode 边框。
