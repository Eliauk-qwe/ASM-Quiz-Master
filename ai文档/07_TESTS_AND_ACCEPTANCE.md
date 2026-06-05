# 测试与验收标准

## 编译验收

必须能在 DOSBox 中执行：

```dos
MASM QUIZ.ASM;
LINK QUIZ.OBJ;
QUIZ.EXE
```

不能出现 Undefined symbol、Syntax error、Phase error、Segment error、32 位寄存器错误、无法链接。

## 启动界面验收

运行 `QUIZ.EXE` 后必须出现彩色欢迎页、ASM QUIZ MASTER 标题、DOS Assembly Learning System 副标题、整齐边框、Press any key 提示。

## 主菜单验收

主菜单必须包含 Start Quiz、Review Knowledge、View Last Score、Save Score Report、Help、Exit。输入非法选项时不能死机，必须提示错误并返回菜单。

## Start Quiz 验收

选择 Start Quiz 后出现分类菜单：Registers、Interrupts、Instructions、Addressing Modes、Mixed Quiz、Back。每个分类至少能进入并答题。

## 答题验收

每道题必须显示题号、题干、A/B/C/D 四个选项、Your answer 提示。输入大写或小写均可。输入非法字符必须提示 `Invalid input. Please press A, B, C, or D.`。

## 正误反馈验收

答对显示 `Correct!`，颜色亮绿色。答错显示 `Wrong! Correct answer: X`，颜色亮红色。每题必须显示解析。

## 成绩页验收

一轮答题结束后必须显示 Total Questions、Correct Answers、Wrong Answers、Score、Level、Wrong Questions。成绩计算正确：Score = Correct * 100 / Total。

## View Last Score 验收

如果没有答题，显示 `No quiz has been completed yet.`。答题后能显示最近成绩。

## Save Score Report 验收

如果没有答题，显示 `No score to save.`。答题后选择 Save Score Report，必须生成 `SCORE.TXT`，文件中包含成绩信息。

## Review Knowledge 验收

Review Knowledge 至少包含 General Registers、Segment Registers、Common Interrupts、Common Instructions、Addressing Modes，每项能显示对应说明。

## Help 验收

Help 页必须说明如何开始答题、如何输入答案、颜色含义、如何保存成绩。

## Exit 验收

选择 0 后正常返回 DOS，不能卡死。

## 界面美观验收

必须满足：页面之间会清屏，每页有标题，每页有边框，题目和选项之间有空行，菜单项排列整齐，不把文字挤成一行，有颜色区分标题、边框、正确、错误、提示。

## 兼容性验收

源码中不能出现 EAX、EBX、ECX、EDX、.386、.MODEL FLAT、org 100h、int 80h、Windows API、中文字符串、Unicode 边框。

## 推荐测试流程

1. 启动程序
2. 查看欢迎页
3. 进入主菜单
4. 打开 Help
5. 返回主菜单
6. 打开 Review Knowledge
7. 查看 General Registers
8. 返回主菜单
9. Start Quiz
10. 选择 Registers
11. 故意答对几题
12. 故意答错几题
13. 查看最终成绩
14. View Last Score
15. Save Score Report
16. 退出程序
17. 在 DOSBox 中 dir 查看 SCORE.TXT
