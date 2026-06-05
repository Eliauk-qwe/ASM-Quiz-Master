# 功能设计文档

## 主菜单功能

主菜单包含：Start Quiz、Review Knowledge、View Last Score、Save Score Report、Help、Exit。用户输入单个字符选择功能。如果输入非法，提示 `Invalid option. Please try again.`，然后返回主菜单。

## Start Quiz

Start Quiz 进入题库分类菜单：Registers、Interrupts、Instructions、Addressing Modes、Mixed Quiz、Back。每个分类调用不同题库子程序。

推荐过程：

```asm
StartRegisterQuiz PROC
StartInterruptQuiz PROC
StartInstructionQuiz PROC
StartAddressQuiz PROC
StartMixedQuiz PROC
```

## 题目数据设计

低版本 MASM 下不建议使用复杂结构体。推荐每道题用多个字符串变量：

```asm
Q1Text DB 'Which register is usually used as the accumulator?$'
Q1A    DB 'A. AX$'
Q1B    DB 'B. BX$'
Q1C    DB 'C. SI$'
Q1D    DB 'D. BP$'
Q1Ans  DB 'A'
Q1Exp  DB 'AX is the accumulator register.$'
```

## 答案判断

用户可以输入大写或小写。处理方式：

```asm
cmp al, 'a'
jb NotLower
cmp al, 'z'
ja NotLower
sub al, 20h
NotLower:
```

然后与正确答案比较。

## 错题记录

数据区：

```asm
TotalQuestions DB 0
CorrectCount   DB 0
WrongCount     DB 0
ScoreValue     DB 0
WrongList      DB 20 DUP(0)
```

记录错题：

```asm
mov bl, WrongCount
mov bh, 0
mov si, OFFSET WrongList
add si, bx
mov al, CurrentQuestionNumber
mov [si], al
inc WrongCount
```

## 成绩计算

成绩：

```text
Score = CorrectCount * 100 / TotalQuestions
```

汇编逻辑：

```asm
mov al, CorrectCount
mov ah, 0
mov bl, 100
mul bl
mov bl, TotalQuestions
div bl
mov ScoreValue, al
```

## 成绩等级

```text
90 - 100 : Excellent
75 - 89  : Good
60 - 74  : Pass
0  - 59  : Keep Practicing
```

判断：

```asm
cmp ScoreValue, 90
jae Excellent
cmp ScoreValue, 75
jae Good
cmp ScoreValue, 60
jae Pass
jmp KeepPracticing
```

## View Last Score

如果还没有完成答题，则显示 `No quiz has been completed yet.`。可以用变量 `HasScore DB 0`。答题结束后设置 `mov HasScore, 1`。

## Save Score Report

文件名：

```asm
ScoreFileName DB 'SCORE.TXT',0
```

使用 DOS 文件功能创建、写入、关闭文件。低版本实现可先保存固定报告模板和主要数字。

## Review Knowledge

复习模式包括 General Registers、Segment Registers、Common Interrupts、Common Instructions、Addressing Modes。

## Help

Help 页说明如何开始答题、如何选择分类、如何输入答案、颜色含义、如何保存成绩。

## Exit

正常退出：

```asm
mov ah, 4Ch
int 21h
```
