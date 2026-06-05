# 界面与颜色设计规范

## 总原则

ASM Quiz Master 的界面是重点。它必须看起来像一个完整的 DOS 应用，而不是普通作业程序。

界面设计目标：清晰、彩色、有边框、有层次、不拥挤、不满屏乱堆文字、每个页面都有标题、每个功能页之间风格统一。

## 为什么不用中文界面

为了兼容低版本 DOS、DOSBox、FreeDOS 和英文 DOS 环境，程序界面必须使用英文 ASCII。普通 DOS 默认不支持中文显示，中文需要中文 DOS、中文字库或特殊代码页。报告和答辩可以用中文解释，但程序内部字符串使用英文。

## 推荐颜色表

| 用途 | 颜色属性 | 效果 |
|---|---:|---|
| 普通文字 | 07h | 黑底浅灰 |
| 主标题 | 0Eh | 黑底亮黄 |
| 边框 | 0Bh | 黑底亮青 |
| 成功提示 | 0Ah | 黑底亮绿 |
| 错误提示 | 0Ch | 黑底亮红 |
| 菜单文字 | 0Fh | 黑底亮白 |
| 提示信息 | 09h | 黑底亮蓝 |
| 解析说明 | 0Bh | 黑底亮青 |

## 页面宽度

建议所有主要边框宽度为 60 个字符左右，统一使用：

```text
+------------------------------------------------------------+
```

## 欢迎页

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

颜色：边框亮青，主标题亮黄，副标题亮白，Press any key 亮绿。

## 主菜单页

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

颜色：边框亮青，MAIN MENU 亮黄，菜单项亮白，Select an option 亮绿。

## 答题页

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

排版要求：题目标题单独一行，题干和选项之间留空行，选项缩进 4 个空格，输入提示在底部，不要把题目和选项写在同一行。

## 答题反馈页

答对：`Correct!`，颜色亮绿。答错：`Wrong! Correct answer: A`，颜色亮红。解析使用亮青或亮白。

## 成绩页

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

## Help 页

```text
+------------------------------------------------------------+
|                           HELP                             |
+------------------------------------------------------------+

  ASM Quiz Master is a DOS assembly learning system.

  How to use:
    1. Choose Start Quiz from the main menu.
    2. Select a quiz category.
    3. Press A, B, C, or D to answer.
    4. Read the explanation after each question.
    5. View your final score and wrong questions.

  Tips:
    - Correct answers are shown in green.
    - Wrong answers are shown in red.
    - Score reports can be saved to SCORE.TXT.

+------------------------------------------------------------+
  Press any key to return...
```

## 不允许的界面

不要这样写：

```text
ASM QUIZ MASTER 1.Start 2.Review 3.Score 4.Save 5.Help 0.Exit Select:
```

不要这样写：

```text
Q1 Which register is accumulator? A AX B BX C SI D BP Your answer:
```

必须有标题、空行、缩进、边框、颜色、清晰输入提示。
