# MASM + DOSBox 构建运行说明

## 项目文件结构

推荐目录：

```text
asm-quiz-master/
├── QUIZ.ASM
├── MASM.EXE
├── LINK.EXE
├── README.md
└── SCORE.TXT
```

## Linux 安装 DOSBox

Ubuntu：

```bash
sudo apt update
sudo apt install dosbox
```

启动：

```bash
dosbox
```

## 挂载项目目录

假设项目目录是 `/home/wly/asm-quiz-master`，进入 DOSBox 后执行：

```dos
mount c /home/wly/asm-quiz-master
c:
dir
```

## MASM 编译

```dos
MASM QUIZ.ASM;
```

成功后生成 `QUIZ.OBJ`。

## LINK 链接

```dos
LINK QUIZ.OBJ;
```

成功后生成 `QUIZ.EXE`。

## 运行程序

```dos
QUIZ.EXE
```

## 一次完整命令

```dos
mount c /home/wly/asm-quiz-master
c:
MASM QUIZ.ASM;
LINK QUIZ.OBJ;
QUIZ.EXE
```

## 如果使用 TASM

```dos
TASM QUIZ.ASM
TLINK QUIZ.OBJ
QUIZ.EXE
```

## 常见问题

### Bad command or file name

说明当前目录没有 MASM.EXE 或 LINK.EXE。执行 `dir` 检查文件是否存在。

### Cannot open file

检查文件名是否为 8.3 格式。建议使用 `QUIZ.ASM` 和 `SCORE.TXT`。

### 中文乱码

程序界面不要使用中文。所有 DOS 程序界面字符串使用英文 ASCII。

### 屏幕显示挤在一起

通常是少了 CR LF。在字符串中使用 `DB 13,10,'text$'` 或调用 `NewLine` 子程序。

### 彩色字符重叠

如果使用 BIOS `int 10h AH=09h` 输出彩色字符，每输出一个字符后要手动移动光标。
