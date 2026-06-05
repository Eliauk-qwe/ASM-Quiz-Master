# ASM Quiz Master 项目总说明

## 项目名称

**ASM Quiz Master：基于 MASM 的 DOS 汇编学习测验系统**

## 项目定位

本项目是一个运行在低版本 DOS 环境下的 16 位汇编学习测验系统。程序使用 **MASM 语法** 编写，面向 **8086 / 16 位实模式 / DOS int 21h / BIOS int 10h** 环境，要求能够在 DOSBox、FreeDOS 或真实低版本 DOS 环境中运行。

项目不是简单菜单程序，而是一个完整的学习测验系统，包含：

- 彩色文本界面
- 美观的 ASCII 边框
- 分类题库
- 选择题答题
- 自动判分
- 错题记录
- 每题解析
- 成绩等级评价
- 知识点复习
- 成绩保存到文件

## 运行环境要求

推荐环境：Ubuntu / Linux 主机 + DOSBox 或 DOSBox-X + MASM.EXE + LINK.EXE。

程序本身需要兼容低版本 DOS，因此必须遵守：

- 使用 `.MODEL SMALL`
- 使用 `.STACK 100H`
- 使用 `.DATA` 和 `.CODE`
- 只使用 AX、BX、CX、DX、SI、DI、BP、SP
- 不使用 EAX、EBX、ECX、EDX
- 不使用 `.386`、`.MODEL FLAT`、Windows API
- 不使用中文界面字符串
- 所有界面文字使用英文 ASCII

## 项目核心目标

本项目的核心目标不是追求算法复杂，而是追求汇编基础扎实、DOS 中断使用规范、界面美观、程序结构清晰、功能完整、演示稳定。

## 程序入口界面效果要求

```text
+------------------------------------------------------------+
|                                                            |
|                    ASM QUIZ MASTER                         |
|              DOS Assembly Learning System                  |
|                                                            |
+------------------------------------------------------------+

  Welcome to ASM Quiz Master.
  Learn 8086 Assembly by answering colorful quiz questions.

  Press any key to enter the main menu...
```

注意：不要把所有内容挤在一行。标题页要有空行，主标题居中，边框整齐，并使用颜色区分标题、边框、提示信息。

## 主菜单效果要求

```text
+------------------------------------------------------------+
|                         MAIN MENU                          |
+------------------------------------------------------------+

   1. Start Quiz
   2. Review Knowledge
   3. View Last Score
   4. Save Score Report
   5. Help
   0. Exit

+------------------------------------------------------------+
  Select an option:
```

## 题目界面效果要求

```text
+------------------------------------------------------------+
|                       QUESTION 01                          |
+------------------------------------------------------------+

  Which interrupt is mainly used for DOS services?

    A. INT 10H
    B. INT 16H
    C. INT 21H
    D. INT 13H

+------------------------------------------------------------+
  Your answer [A/B/C/D]:
```

## 结果界面效果要求

```text
+------------------------------------------------------------+
|                        QUIZ RESULT                         |
+------------------------------------------------------------+

  Total Questions : 10
  Correct Answers : 8
  Wrong Answers   : 2
  Score           : 80
  Level           : Good

  Wrong Questions : 03 07

+------------------------------------------------------------+
  Press any key to return to main menu...
```

## 程序功能总览

### 彩色界面系统

清屏、设置光标、彩色字符串输出、ASCII 边框、彩色标题、彩色 Correct / Wrong 提示、彩色结果页。

### 题库系统

题库分类包括 Register Questions、Interrupt Questions、Instruction Questions、Addressing Mode Questions、Mixed Questions。

### 答题系统

显示题目和 A/B/C/D 选项，接收用户输入，只接受 A/B/C/D 或 a/b/c/d，自动判断正误，统计正确题数和错误题数，记录错题编号，显示每题解析。

### 成绩系统

显示总题数、正确数量、错误数量、百分制成绩和等级评价。

等级标准：

```text
90 - 100 : Excellent
75 - 89  : Good
60 - 74  : Pass
0  - 59  : Keep Practicing
```

### 知识点复习系统

提供 General Registers、Segment Registers、Common Interrupts、Common Instructions、Addressing Modes。

### 文件保存系统

支持保存成绩报告到 `SCORE.TXT`。

## 编码风格要求

Codex 生成代码时必须使用 MASM 兼容语法，文件名为 `QUIZ.ASM`，主过程命名为 `MAIN PROC`，用子程序拆分功能，不要把所有逻辑堆在 MAIN 中。字符串全部以 `$` 结尾，方便 DOS `int 21h AH=09h` 输出。输入使用 DOS `int 21h AH=01h` 或 `AH=0Ah`，彩色输出使用 BIOS `int 10h`，文件保存使用 DOS `int 21h AH=3Ch / 40h / 3Eh`。

## 不允许出现的问题

不要生成 32 位汇编、Linux 汇编、NASM 语法、Windows API 程序、中文 DOS 界面字符串、一屏挤满文字的界面、无颜色的纯黑白界面、没有注释的大段代码、只能在高版本 DOS 跑的代码。
