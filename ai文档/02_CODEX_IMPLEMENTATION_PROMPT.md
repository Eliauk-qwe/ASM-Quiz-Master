# 给 Codex 的完整实现提示词

请按下面要求实现完整项目。

## 角色

你现在是一个熟悉 **MASM、8086、16 位 DOS 汇编、DOS int 21h、BIOS int 10h** 的工程师。请生成一个真实可编译、真实可运行的 DOS 汇编程序。

## 项目名称

**ASM Quiz Master**

## 最终目标

实现一个运行在低版本 DOS 环境下的彩色汇编学习测验系统。程序必须使用 MASM 语法，文件名为：

```text
QUIZ.ASM
```

编译方式：

```dos
MASM QUIZ.ASM;
LINK QUIZ.OBJ;
QUIZ.EXE
```

如果使用 TASM，也应该尽量兼容：

```dos
TASM QUIZ.ASM
TLINK QUIZ.OBJ
QUIZ.EXE
```

## 绝对约束

必须遵守：

```asm
.MODEL SMALL
.STACK 100H
.DATA
.CODE
```

禁止使用 EAX/EBX/ECX/EDX、`.386`、`.MODEL FLAT`、32 位保护模式、Windows API、NASM 专用语法、Linux 系统调用、DOS 界面中文字符串。

程序界面文字必须使用英文 ASCII。

## 重点要求：界面必须美观

这是重点。请不要写成一堆文字挤在一起。

必须实现：

1. 清屏
2. 彩色标题
3. 彩色边框
4. 统一宽度的 ASCII 框
5. 标题居中
6. 菜单项之间有合理空行
7. 题目和选项之间有空行
8. 答题结果单独占一行
9. 结果页排版整齐
10. Correct 使用亮绿色
11. Wrong 使用亮红色
12. 标题使用亮黄色
13. 边框使用亮青色
14. 普通菜单文字使用亮白色

推荐颜色属性：

```text
COLOR_NORMAL   = 07h
COLOR_TITLE    = 0Eh
COLOR_BORDER   = 0Bh
COLOR_SUCCESS  = 0Ah
COLOR_ERROR    = 0Ch
COLOR_INFO     = 0Fh
COLOR_HINT     = 09h
```

## 彩色输出要求

请实现以下子程序：

```asm
PrintString PROC
    ; 使用 DOS int 21h AH=09h 输出 DS:DX 指向的 $ 结尾字符串
PrintString ENDP

PrintColorString PROC
    ; 输入：DS:SI 指向 $ 结尾字符串，BL 为颜色属性
    ; 使用 BIOS int 10h AH=09h 逐字符彩色输出
PrintColorString ENDP

NewLine PROC
    ; 输出 CR LF
NewLine ENDP

ClearScreen PROC
    ; 使用 BIOS int 10h AH=06h 清屏
ClearScreen ENDP

WaitKey PROC
    ; 使用 DOS int 21h AH=08h 等待按键
WaitKey ENDP
```

`PrintColorString` 必须能够正确移动光标，不能把所有字符打印到同一个位置。

## 主界面要求

启动后显示欢迎页：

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

然后进入主菜单：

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

## 功能要求

### 1. Start Quiz

显示题库分类菜单：

```text
+------------------------------------------------------------+
|                      QUIZ CATEGORY                         |
+------------------------------------------------------------+

   1. Registers
   2. Interrupts
   3. Instructions
   4. Addressing Modes
   5. Mixed Quiz
   0. Back

+------------------------------------------------------------+
  Select a category:
```

每类至少 5 道题。总共至少 20 道题。每道题包括题干、A/B/C/D 选项、正确答案、简短解析。

### 2. Review Knowledge

显示知识点复习菜单：

```text
+------------------------------------------------------------+
|                    REVIEW KNOWLEDGE                        |
+------------------------------------------------------------+

   1. General Registers
   2. Segment Registers
   3. Common Interrupts
   4. Common Instructions
   5. Addressing Modes
   0. Back

+------------------------------------------------------------+
  Select a topic:
```

每个主题显示一段简短英文说明。

### 3. View Last Score

显示最近一次答题成绩。如果还没有答题，显示：

```text
  No quiz has been completed yet.
```

### 4. Save Score Report

将最近一次成绩保存到 `SCORE.TXT`。如果还没有成绩，提示 `No score to save.`。如果保存成功，提示 `Score report saved to SCORE.TXT.`。

### 5. Help

显示帮助界面，说明如何使用程序。

### 0. Exit

正常退出 DOS：

```asm
mov ah, 4Ch
int 21h
```

## 答题逻辑要求

每道题显示格式：

```text
+------------------------------------------------------------+
|                       QUESTION 01                          |
+------------------------------------------------------------+

  Which register is usually used as the accumulator?

    A. AX
    B. BX
    C. SI
    D. BP

+------------------------------------------------------------+
  Your answer [A/B/C/D]:
```

用户输入 A/B/C/D 或 a/b/c/d 都可以。非法输入时提示：

```text
  Invalid input. Please press A, B, C, or D.
```

答对使用亮绿色显示 `Correct!`。答错使用亮红色显示 `Wrong! Correct answer: A`。随后显示解析，并按任意键进入下一题。

## 结果统计要求

一轮答题结束后显示总题数、正确数、错误数、分数、等级、错题编号。成绩计算：

```text
Score = CorrectAnswers * 100 / TotalQuestions
```

等级：

```text
90 - 100 : Excellent
75 - 89  : Good
60 - 74  : Pass
0  - 59  : Keep Practicing
```

## 错题记录要求

用数组记录本轮错题编号，例如：

```asm
WrongList DB 10 DUP(0)
WrongCount DB 0
```

## 文件保存要求

保存 `SCORE.TXT`。使用 DOS 文件中断：AH=3Ch 创建文件，AH=40h 写文件，AH=3Eh 关闭文件。必须能真实创建文件。

## 题库建议

Registers：AX accumulator、CX counter、SP stack pointer、IP next instruction offset、BP base pointer。

Interrupts：INT 21H DOS services、INT 10H video services、INT 16H keyboard input、AH=4CH exits program、AH=09H prints `$` terminated string。

Instructions：MOV、ADD、SUB、CMP、JMP。

Addressing Modes：immediate、register、direct、based、indexed。

## 数据结构建议

低版本 MASM 下不建议使用复杂结构体。可以这样写：

```asm
Q1Text DB 'Which register is usually used as the accumulator?$'
Q1A    DB 'A. AX$'
Q1B    DB 'B. BX$'
Q1C    DB 'C. SI$'
Q1D    DB 'D. BP$'
Q1Ans  DB 'A'
Q1Exp  DB 'AX is the accumulator register.$'
```

## 程序结构建议

请至少拆分以下子程序：

```asm
MAIN
ShowWelcome
MainMenu
ShowQuizCategory
StartRegisterQuiz
StartInterruptQuiz
StartInstructionQuiz
StartAddressQuiz
StartMixedQuiz
AskQuestion
CheckAnswer
ShowResult
ShowReviewMenu
ShowHelp
ViewLastScore
SaveScoreReport
ClearScreen
PrintString
PrintColorString
NewLine
WaitKey
PrintNumber
PrintTwoDigit
```

## 输出要求

请直接生成完整 `QUIZ.ASM` 源码。源码必须尽量完整，能通过 MASM 编译。如果由于篇幅无法一次生成全部 20 道题，请至少完整实现 10 道题，并保留清楚的扩展位置。但程序结构必须支持后续扩展到 20 道题。
