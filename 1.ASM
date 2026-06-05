; ============================================================================
; ASM QUIZ MASTER - DOS Assembly Learning System
; ============================================================================
; Compatible with: MASM 5.0+, TASM, DOSBox, FreeDOS
; Build: MASM QUIZ.ASM; LINK QUIZ.OBJ;
; Run:   QUIZ.EXE
; ============================================================================

.MODEL SMALL
.STACK 100H

; ============================================================================
; DATA SEGMENT
; ============================================================================
.DATA

; Color Attributes
COLOR_NORMAL   EQU 07h
COLOR_TITLE    EQU 0Eh
COLOR_BORDER   EQU 0Bh
COLOR_SUCCESS  EQU 0Ah
COLOR_ERROR    EQU 0Ch
COLOR_INFO     EQU 0Fh
COLOR_HINT     EQU 09h

; Score and Quiz State
TotalQuestions DB 0
CorrectCount   DB 0
WrongCount     DB 0
ScoreValue     DB 0
HasScore       DB 0
CurrentQNum    DB 0
WrongList      DB 20 DUP(0)

; User Input Buffer
UserAnswer     DB 0

; Welcome Screen Strings
WelcomeBorder1 DB '+------------------------------------------------------------+$'
WelcomeBorder2 DB '|                                                            |$'
WelcomeTitle1  DB '|                    ASM QUIZ MASTER                         |$'
WelcomeTitle2  DB '|              DOS Assembly Learning System                  |$'
WelcomeMsg1    DB '  Welcome to ASM Quiz Master.$'
WelcomeMsg2    DB '  Learn 8086 Assembly by answering colorful quiz questions.$'
WelcomeMsg3    DB '  Press any key to enter the main menu...$'

; Main Menu Strings
MenuBorder     DB '+------------------------------------------------------------+$'
MenuTitle      DB '|                         MAIN MENU                          |$'
MenuOpt1       DB '   1. Start Quiz$'
MenuOpt2       DB '   2. Review Knowledge$'
MenuOpt3       DB '   3. View Last Score$'
MenuOpt4       DB '   4. Save Score Report$'
MenuOpt5       DB '   5. Help$'
MenuOpt0       DB '   0. Exit$'
MenuPrompt     DB '  Select an option: $'

; Quiz Category Strings
CategoryTitle  DB '|                      QUIZ CATEGORY                         |$'
CatOpt1        DB '   1. Registers$'
CatOpt2        DB '   2. Interrupts$'
CatOpt3        DB '   3. Instructions$'
CatOpt4        DB '   4. Addressing Modes$'
CatOpt5        DB '   5. Mixed Quiz$'
CatOpt0        DB '   0. Back$'
CategoryPrompt DB '  Select a category: $'

; Question Display Strings
QuestionTitle  DB '|                       QUESTION $'
QuestionBorder DB '+------------------------------------------------------------+$'
AnswerPrompt   DB '  Your answer [A/B/C/D]: $'
InvalidMsg     DB '  Invalid input. Please press A, B, C, or D.$'
CorrectMsg     DB '  Correct!$'
WrongMsg       DB '  Wrong! Correct answer: $'
ExplanationLbl DB '  Explanation: $'
PressKeyMsg    DB '  Press any key to continue...$'

; Result Screen Strings
ResultTitle    DB '|                        QUIZ RESULT                         |$'
ResultTotal    DB '  Total Questions : $'
ResultCorrect  DB '  Correct Answers : $'
ResultWrong    DB '  Wrong Answers   : $'
ResultScore    DB '  Score           : $'
ResultLevel    DB '  Level           : $'
ResultWrongQ   DB '  Wrong Questions : $'
LevelExcellent DB 'Excellent$'
LevelGood      DB 'Good$'
LevelPass      DB 'Pass$'
LevelPractice  DB 'Keep Practicing$'

; Review Menu Strings
ReviewTitle    DB '|                    REVIEW KNOWLEDGE                        |$'
RevOpt1        DB '   1. General Registers$'
RevOpt2        DB '   2. Segment Registers$'
RevOpt3        DB '   3. Common Interrupts$'
RevOpt4        DB '   4. Common Instructions$'
RevOpt5        DB '   5. Addressing Modes$'
ReviewPrompt   DB '  Select a topic: $'

; Help Screen Strings
HelpTitle      DB '|                           HELP                             |$'
HelpLine1      DB '  ASM Quiz Master is a DOS assembly learning system.$'
HelpLine2      DB '  How to use:$'
HelpLine3      DB '    1. Choose Start Quiz from the main menu.$'
HelpLine4      DB '    2. Select a quiz category.$'
HelpLine5      DB '    3. Press A, B, C, or D to answer.$'
HelpLine6      DB '    4. Read the explanation after each question.$'
HelpLine7      DB '    5. View your final score and wrong questions.$'
HelpLine8      DB '  Tips:$'
HelpLine9      DB '    - Correct answers are shown in green.$'
HelpLine10     DB '    - Wrong answers are shown in red.$'
HelpLine11     DB '    - Score reports can be saved to SCORE.TXT.$'

; File Strings
ScoreFileName  DB 'SCORE.TXT',0
FileCreateOK   DB '  Score report saved to SCORE.TXT.$'
FileCreateErr  DB '  Error creating score file.$'
NoScoreMsg     DB '  No quiz has been completed yet.$'
NoScoreSave    DB '  No score to save.$'

; Invalid Option Message
InvalidOption  DB '  Invalid option. Please try again.$'

; Newline
CRLF           DB 13,10,'$'

; File report content
ReportLine1 DB '========================================',13,10
ReportLine2 DB '    ASM QUIZ MASTER - SCORE REPORT     ',13,10
ReportLine3 DB '========================================',13,10
ReportBlank DB 13,10
ReportLine4 DB 'Total Questions: '
ReportBuf4  DB '   ',13,10
ReportLine5 DB 'Correct Answers: '
ReportBuf5  DB '   ',13,10
ReportLine6 DB 'Wrong Answers: '
ReportBuf6  DB '   ',13,10
ReportLine7 DB 'Score: '
ReportBuf7  DB '    ',13,10

; ============================================================================
; REGISTER QUESTIONS (5 questions)
; ============================================================================
Q1Text  DB 'Which register is usually used as the accumulator?$'
Q1A     DB '  A. AX$'
Q1B     DB '  B. BX$'
Q1C     DB '  C. SI$'
Q1D     DB '  D. BP$'
Q1Ans   DB 'A'
Q1Exp   DB 'AX is the accumulator register, used for arithmetic operations.$'

Q2Text  DB 'Which register is typically used as a counter in loops?$'
Q2A     DB '  A. AX$'
Q2B     DB '  B. CX$'
Q2C     DB '  C. DX$'
Q2D     DB '  D. SI$'
Q2Ans   DB 'B'
Q2Exp   DB 'CX is the counter register, used in loop instructions.$'

Q3Text  DB 'Which register points to the top of the stack?$'
Q3A     DB '  A. BP$'
Q3B     DB '  B. SI$'
Q3C     DB '  C. SP$'
Q3D     DB '  D. DI$'
Q3Ans   DB 'C'
Q3Exp   DB 'SP (Stack Pointer) points to the top of the stack.$'

Q4Text  DB 'Which register holds the offset of the next instruction?$'
Q4A     DB '  A. IP$'
Q4B     DB '  B. SP$'
Q4C     DB '  C. BP$'
Q4D     DB '  D. SI$'
Q4Ans   DB 'A'
Q4Exp   DB 'IP (Instruction Pointer) holds the offset of the next instruction.$'

Q5Text  DB 'Which register is commonly used as a base pointer?$'
Q5A     DB '  A. SP$'
Q5B     DB '  B. BP$'
Q5C     DB '  C. SI$'
Q5D     DB '  D. DI$'
Q5Ans   DB 'B'
Q5Exp   DB 'BP (Base Pointer) is used to access parameters and local variables.$'

; ============================================================================
; INTERRUPT QUESTIONS (5 questions)
; ============================================================================
Q6Text  DB 'Which interrupt is mainly used for DOS services?$'
Q6A     DB '  A. INT 10H$'
Q6B     DB '  B. INT 16H$'
Q6C     DB '  C. INT 21H$'
Q6D     DB '  D. INT 13H$'
Q6Ans   DB 'C'
Q6Exp   DB 'INT 21H provides DOS system services like file I/O and output.$'

Q7Text  DB 'Which interrupt provides video services?$'
Q7A     DB '  A. INT 10H$'
Q7B     DB '  B. INT 21H$'
Q7C     DB '  C. INT 16H$'
Q7D     DB '  D. INT 13H$'
Q7Ans   DB 'A'
Q7Exp   DB 'INT 10H provides BIOS video services for display control.$'

Q8Text  DB 'Which interrupt provides keyboard input services?$'
Q8A     DB '  A. INT 21H$'
Q8B     DB '  B. INT 10H$'
Q8C     DB '  C. INT 16H$'
Q8D     DB '  D. INT 13H$'
Q8Ans   DB 'C'
Q8Exp   DB 'INT 16H provides BIOS keyboard input services.$'

Q9Text  DB 'Which function of INT 21H exits a program?$'
Q9A     DB '  A. AH=01H$'
Q9B     DB '  B. AH=09H$'
Q9C     DB '  C. AH=4CH$'
Q9D     DB '  D. AH=3CH$'
Q9Ans   DB 'C'
Q9Exp   DB 'AH=4CH of INT 21H terminates the program and returns to DOS.$'

Q10Text DB 'Which function of INT 21H prints a $ terminated string?$'
Q10A    DB '  A. AH=01H$'
Q10B    DB '  B. AH=02H$'
Q10C    DB '  C. AH=09H$'
Q10D    DB '  D. AH=0AH$'
Q10Ans  DB 'C'
Q10Exp  DB 'AH=09H of INT 21H displays a string terminated by $.$'

; ============================================================================
; INSTRUCTION QUESTIONS (5 questions)
; ============================================================================
Q11Text DB 'Which instruction moves data from source to destination?$'
Q11A    DB '  A. ADD$'
Q11B    DB '  B. MOV$'
Q11C    DB '  C. CMP$'
Q11D    DB '  D. JMP$'
Q11Ans  DB 'B'
Q11Exp  DB 'MOV instruction copies data from source to destination.$'

Q12Text DB 'Which instruction adds two operands?$'
Q12A    DB '  A. MOV$'
Q12B    DB '  B. SUB$'
Q12C    DB '  C. ADD$'
Q12D    DB '  D. MUL$'
Q12Ans  DB 'C'
Q12Exp  DB 'ADD instruction adds the source operand to the destination.$'

Q13Text DB 'Which instruction subtracts the source from destination?$'
Q13A    DB '  A. ADD$'
Q13B    DB '  B. SUB$'
Q13C    DB '  C. CMP$'
Q13D    DB '  D. DEC$'
Q13Ans  DB 'B'
Q13Exp  DB 'SUB instruction subtracts source from destination.$'

Q14Text DB 'Which instruction compares two operands?$'
Q14A    DB '  A. MOV$'
Q14B    DB '  B. TEST$'
Q14C    DB '  C. CMP$'
Q14D    DB '  D. XOR$'
Q14Ans  DB 'C'
Q14Exp  DB 'CMP compares two operands by subtracting without storing result.$'

Q15Text DB 'Which instruction performs an unconditional jump?$'
Q15A    DB '  A. JE$'
Q15B    DB '  B. JNE$'
Q15C    DB '  C. JMP$'
Q15D    DB '  D. CALL$'
Q15Ans  DB 'C'
Q15Exp  DB 'JMP instruction performs an unconditional jump to a label.$'

; ============================================================================
; ADDRESSING MODE QUESTIONS (5 questions)
; ============================================================================
Q16Text DB 'What addressing mode is MOV AX, 5?$'
Q16A    DB '  A. Register$'
Q16B    DB '  B. Immediate$'
Q16C    DB '  C. Direct$'
Q16D    DB '  D. Indexed$'
Q16Ans  DB 'B'
Q16Exp  DB 'Immediate addressing: operand is a constant value.$'

Q17Text DB 'What addressing mode is MOV AX, BX?$'
Q17A    DB '  A. Immediate$'
Q17B    DB '  B. Register$'
Q17C    DB '  C. Direct$'
Q17D    DB '  D. Based$'
Q17Ans  DB 'B'
Q17Exp  DB 'Register addressing: both operands are registers.$'

Q18Text DB 'What addressing mode is MOV AX, [1234H]?$'
Q18A    DB '  A. Register$'
Q18B    DB '  B. Immediate$'
Q18C    DB '  C. Direct$'
Q18D    DB '  D. Indexed$'
Q18Ans  DB 'C'
Q18Exp  DB 'Direct addressing: operand is at a fixed memory address.$'

Q19Text DB 'What addressing mode is MOV AX, [BX]?$'
Q19A    DB '  A. Direct$'
Q19B    DB '  B. Register indirect$'
Q19C    DB '  C. Immediate$'
Q19D    DB '  D. Based indexed$'
Q19Ans  DB 'B'
Q19Exp  DB 'Register indirect: address is in a register (BX, BP, SI, DI).$'

Q20Text DB 'What addressing mode is MOV AX, [BX+SI]?$'
Q20A    DB '  A. Direct$'
Q20B    DB '  B. Register indirect$'
Q20C    DB '  C. Based indexed$'
Q20D    DB '  D. Immediate$'
Q20Ans  DB 'C'
Q20Exp  DB 'Based indexed: address is sum of base and index registers.$'

; ============================================================================
; KNOWLEDGE REVIEW CONTENT
; ============================================================================
ReviewReg1     DB '  General Registers in 8086:$'
ReviewReg2     DB '    AX - Accumulator (arithmetic operations)$'
ReviewReg3     DB '    BX - Base register (addressing)$'
ReviewReg4     DB '    CX - Counter (loop operations)$'
ReviewReg5     DB '    DX - Data register (I/O operations)$'
ReviewReg6     DB '    SI - Source index$'
ReviewReg7     DB '    DI - Destination index$'
ReviewReg8     DB '    BP - Base pointer$'
ReviewReg9     DB '    SP - Stack pointer$'

ReviewSeg1     DB '  Segment Registers:$'
ReviewSeg2     DB '    CS - Code Segment (holds program code)$'
ReviewSeg3     DB '    DS - Data Segment (holds data)$'
ReviewSeg4     DB '    SS - Stack Segment (holds stack)$'
ReviewSeg5     DB '    ES - Extra Segment (additional data)$'

ReviewInt1     DB '  Common Interrupts:$'
ReviewInt2     DB '    INT 10H - BIOS video services$'
ReviewInt3     DB '    INT 16H - BIOS keyboard services$'
ReviewInt4     DB '    INT 21H - DOS system services$'
ReviewInt5     DB '    INT 13H - BIOS disk services$'

ReviewIns1     DB '  Common Instructions:$'
ReviewIns2     DB '    MOV - Move data$'
ReviewIns3     DB '    ADD/SUB - Arithmetic operations$'
ReviewIns4     DB '    CMP - Compare operands$'
ReviewIns5     DB '    JMP - Jump to label$'
ReviewIns6     DB '    CALL/RET - Subroutine call and return$'
ReviewIns7     DB '    PUSH/POP - Stack operations$'

ReviewAddr1    DB '  Addressing Modes:$'
ReviewAddr2    DB '    Immediate - MOV AX, 5$'
ReviewAddr3    DB '    Register - MOV AX, BX$'
ReviewAddr4    DB '    Direct - MOV AX, [1234H]$'
ReviewAddr5    DB '    Register Indirect - MOV AX, [BX]$'
ReviewAddr6    DB '    Based Indexed - MOV AX, [BX+SI]$'

; ============================================================================
; MULTIMEDIA - Sound Frequencies and Animation Data
; ============================================================================
; Musical note frequencies (Hz values)
NOTE_C4   EQU 262   ; C (Do)
NOTE_D4   EQU 294   ; D (Re)
NOTE_E4   EQU 330   ; E (Mi)
NOTE_F4   EQU 349   ; F (Fa)
NOTE_G4   EQU 392   ; G (Sol)
NOTE_A4   EQU 440   ; A (La)
NOTE_B4   EQU 494   ; B (Si)
NOTE_C5   EQU 523   ; C5 (High Do)

; Note durations (longer for clearer sound)
DURATION_SHORT  EQU 8
DURATION_MEDIUM EQU 12
DURATION_LONG   EQU 18

; Melody data - Welcome melody (C-E-G-C5)
WelcomeMelody  DB 4              ; Number of notes
               DW NOTE_C4, DURATION_MEDIUM
               DW NOTE_E4, DURATION_MEDIUM
               DW NOTE_G4, DURATION_MEDIUM
               DW NOTE_C5, DURATION_LONG

; Success melody (G-C5-G-C5)
SuccessMelody  DB 4
               DW NOTE_G4, DURATION_SHORT
               DW NOTE_C5, DURATION_SHORT
               DW NOTE_G4, DURATION_SHORT
               DW NOTE_C5, DURATION_MEDIUM

; Error melody (C-A-F-D descending)
ErrorMelody    DB 4
               DW NOTE_C4, DURATION_SHORT
               DW NOTE_A4, DURATION_SHORT
               DW NOTE_F4, DURATION_SHORT
               DW NOTE_D4, DURATION_MEDIUM

; Click sound (single quick note)
ClickMelody    DB 1
               DW NOTE_G4, DURATION_SHORT

; Animation delay counter
AnimDelay      DB 0

; ============================================================================
; ENHANCED FEATURES DATA
; ============================================================================

; Timer and countdown
TimeRemaining  DB 15           ; Seconds remaining for current question
TimerEnabled   DB 1            ; 1 = timer on, 0 = timer off

; Progress tracking
CurrentProgress DB 0           ; Current question in quiz (1-5)
QuestionStatus  DB 10 DUP(0)  ; 0=not answered, 1=correct, 2=wrong

; Achievement tracking
Achievement1   DB 0            ; Perfect Score (100)
Achievement2   DB 0            ; Quick Learner (5 in a row)
Achievement3   DB 0            ; All Categories
ConsecutiveCorrect DB 0       ; Track consecutive correct answers
CategoriesCompleted DB 0       ; Bit flags for categories

; History/Statistics (last 5 scores)
HistoryCount   DB 0            ; Number of history entries
History1       DB 0            ; Score 1
History2       DB 0            ; Score 2  
History3       DB 0            ; Score 3
History4       DB 0            ; Score 4
History5       DB 0            ; Score 5
HistoryDate1   DB 'Test 1$'
HistoryDate2   DB 'Test 2$'
HistoryDate3   DB 'Test 3$'
HistoryDate4   DB 'Test 4$'
HistoryDate5   DB 'Test 5$'

; Animation symbols
CheckMark      DB ' ', 1Bh, '$'    ; ✓ symbol (use arrow)
CrossMark      DB ' X $'            ; ✗ symbol
SpinChars      DB '|/-\$'          ; Spinning animation
ProgressFull   DB 219, '$'         ; █ full block
ProgressEmpty  DB 176, '$'         ; ░ light block

; New menu strings
MenuOpt6       DB '   6. Review Wrong Questions$'
MenuOpt7       DB '   7. View Achievements$'
MenuOpt8       DB '   8. View Statistics$'

; Achievement messages
AchieveTitle   DB '|                       ACHIEVEMENTS                         |$'
Achieve1Msg    DB '  [ ] Perfect Score - Get 100 points$'
Achieve1Got    DB '  [', 1Bh, '] Perfect Score - Get 100 points$'
Achieve2Msg    DB '  [ ] Quick Learner - 5 correct in a row$'
Achieve2Got    DB '  [', 1Bh, '] Quick Learner - 5 correct in a row$'
Achieve3Msg    DB '  [ ] Category Master - Complete all categories$'
Achieve3Got    DB '  [', 1Bh, '] Category Master - Complete all categories$'
NewAchieveMsg  DB '  *** NEW ACHIEVEMENT UNLOCKED! ***$'

; Statistics strings
StatsTitle     DB '|                       STATISTICS                           |$'
StatsTotalTests DB '  Total Tests Completed : $'
StatsBestScore  DB '  Best Score            : $'
StatsAvgScore   DB '  Average Score         : $'

; Progress bar strings
ProgressLabel  DB '  Progress: [$'
ProgressEnd    DB '] $'

; Timer strings
TimerLabel     DB '  Time: $'
TimerSec       DB ' sec$'

; Wrong questions review
ReviewWrongTitle DB '|                   REVIEW WRONG QUESTIONS                   |$'
NoWrongMsg      DB '  Great! No wrong questions to review.$'

; ============================================================================
; CODE SEGMENT
; ============================================================================
.CODE

MAIN PROC
    ; Initialize data segment
    mov ax, @data
    mov ds, ax
    
    ; Show welcome screen
    call ShowWelcome
    
MainLoop:
    ; Show main menu
    call MainMenu
    
    ; Get user choice
    mov ah, 01h
    int 21h
    
    ; Beep on keypress
    call Beep
    
    ; Process choice
    cmp al, '1'
    jne CheckOpt2
    call ShowQuizCategory
    jmp MainLoop
    
CheckOpt2:
    cmp al, '2'
    jne CheckOpt3
    call ShowReviewMenu
    jmp MainLoop
    
CheckOpt3:
    cmp al, '3'
    jne CheckOpt4
    call ViewLastScore
    jmp MainLoop
    
CheckOpt4:
    cmp al, '4'
    jne CheckOpt5
    call SaveScoreReport
    jmp MainLoop
    
CheckOpt5:
CheckOpt5:
    cmp al, '5'
    jne CheckOpt6
    call ShowHelp
    jmp MainLoop
    
CheckOpt6:
    cmp al, '6'
    jne CheckOpt7
    call ReviewWrongQuestions
    jmp MainLoop
    
CheckOpt7:
    cmp al, '7'
    jne CheckOpt8
    call ShowAchievements
    jmp MainLoop
    
CheckOpt8:
    cmp al, '8'
    jne CheckOpt0
    call ShowStatistics
    jmp MainLoop
    
CheckOpt0:
    cmp al, '0'
    jne InvalidMain
    jmp ExitProgram
    
InvalidMain:
    ; Invalid option
    call NewLine
    call NewLine
    lea dx, InvalidOption
    mov bl, COLOR_ERROR
    call PrintColorLine
    call WaitKey
    jmp MainLoop
    
ExitProgram:
    mov ah, 4Ch
    int 21h
MAIN ENDP

; ============================================================================
; ShowWelcome - Display welcome screen with animation and sound
; ============================================================================
ShowWelcome PROC
    call ClearScreen
    call NewLine
    
    ; Play welcome melody
    call WelcomeSound
    
    ; Top border with animation
    lea dx, WelcomeBorder1
    mov bl, COLOR_BORDER
    call PrintColorLine
    call ShortDelay
    call NewLine
    
    lea dx, WelcomeBorder2
    mov bl, COLOR_BORDER
    call PrintColorLine
    call ShortDelay
    call NewLine
    
    ; Title with animation - blink effect
    mov cx, 3
BlinkTitle:
    push cx
    
    ; Show title
    lea dx, WelcomeTitle1
    mov bl, COLOR_TITLE
    call PrintColorLine
    call NewLine
    
    lea dx, WelcomeTitle2
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    call ShortDelay
    
    ; Move cursor back up 2 lines and clear
    mov ah, 03h
    mov bh, 0
    int 10h
    sub dh, 2
    mov ah, 02h
    int 10h
    
    ; Print spaces to clear
    mov cx, 60
    mov ah, 09h
    mov al, ' '
    mov bh, 0
    mov bl, 07h
    int 10h
    
    ; Next line
    mov ah, 03h
    mov bh, 0
    int 10h
    inc dh
    mov dl, 0
    mov ah, 02h
    int 10h
    
    mov cx, 60
    mov ah, 09h
    mov al, ' '
    mov bh, 0
    mov bl, 07h
    int 10h
    
    ; Move cursor back
    mov ah, 03h
    mov bh, 0
    int 10h
    sub dh, 1
    mov dl, 0
    mov ah, 02h
    int 10h
    
    call ShortDelay
    
    pop cx
    loop BlinkTitle
    
    ; Final display
    lea dx, WelcomeTitle1
    mov bl, COLOR_TITLE
    call PrintColorLine
    call NewLine
    
    lea dx, WelcomeTitle2
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, WelcomeBorder2
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    ; Bottom border
    lea dx, WelcomeBorder1
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    call NewLine
    
    ; Welcome message
    lea dx, WelcomeMsg1
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, WelcomeMsg2
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, WelcomeMsg3
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    
    call WaitKey
    call Beep
    ret
ShowWelcome ENDP

; ============================================================================
; MainMenu - Display main menu
; ============================================================================
MainMenu PROC
    call ClearScreen
    call NewLine
    
    ; Top border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    ; Title
    lea dx, MenuTitle
    mov bl, COLOR_TITLE
    call PrintColorLine
    call NewLine
    
    ; Bottom border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    call NewLine
    
    ; Menu options
    lea dx, MenuOpt1
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, MenuOpt2
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, MenuOpt3
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, MenuOpt4
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, MenuOpt5
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, MenuOpt6
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, MenuOpt7
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, MenuOpt8
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, MenuOpt0
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    call NewLine
    
    ; Bottom border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    ; Prompt
    lea dx, MenuPrompt
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    
    ret
MainMenu ENDP

; ============================================================================
; ShowQuizCategory - Display quiz category menu and start quiz
; ============================================================================
ShowQuizCategory PROC
CategoryLoop:
    call ClearScreen
    call NewLine
    
    ; Top border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    ; Title
    lea dx, CategoryTitle
    mov bl, COLOR_TITLE
    call PrintColorLine
    call NewLine
    
    ; Bottom border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    call NewLine
    
    ; Category options
    lea dx, CatOpt1
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, CatOpt2
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, CatOpt3
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, CatOpt4
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, CatOpt5
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, CatOpt0
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    call NewLine
    
    ; Bottom border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    ; Prompt
    lea dx, CategoryPrompt
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    
    ; Get choice
    mov ah, 01h
    int 21h
    
    cmp al, '1'
    jne Cat2
    call StartRegisterQuiz
    ret
Cat2:
    cmp al, '2'
    jne Cat3
    call StartInterruptQuiz
    ret
Cat3:
    cmp al, '3'
    jne Cat4
    call StartInstructionQuiz
    ret
Cat4:
    cmp al, '4'
    jne Cat5
    call StartAddressQuiz
    ret
Cat5:
    cmp al, '5'
    jne Cat0
    call StartMixedQuiz
    ret
Cat0:
    cmp al, '0'
    jne CatInvalid
    ret
    
CatInvalid:
    ; Invalid
    call NewLine
    call NewLine
    lea dx, InvalidOption
    mov bl, COLOR_ERROR
    call PrintColorLine
    call WaitKey
    jmp CategoryLoop
ShowQuizCategory ENDP

; ============================================================================
; InitQuiz - Initialize quiz variables
; ============================================================================
InitQuiz PROC
    mov TotalQuestions, 5
    mov CorrectCount, 0
    mov WrongCount, 0
    mov CurrentQNum, 0
    mov CurrentProgress, 0
    
    ; Clear wrong list
    push cx
    push si
    mov cx, 20
    lea si, WrongList
ClearWrongLoop:
    mov byte ptr [si], 0
    inc si
    loop ClearWrongLoop
    
    ; Clear question status
    mov cx, 10
    lea si, QuestionStatus
ClearStatusLoop:
    mov byte ptr [si], 0
    inc si
    loop ClearStatusLoop
    
    pop si
    pop cx
    ret
InitQuiz ENDP

; ============================================================================
; StartRegisterQuiz - Register questions (Q1-Q5)
; ============================================================================
StartRegisterQuiz PROC
    call InitQuiz
    
    mov CurrentProgress, 1
    mov CurrentQNum, 1
    mov al, 1
    call AskQuestion
    
    mov CurrentProgress, 2
    mov CurrentQNum, 2
    mov al, 2
    call AskQuestion
    
    mov CurrentProgress, 3
    mov CurrentQNum, 3
    mov al, 3
    call AskQuestion
    
    mov CurrentProgress, 4
    mov CurrentQNum, 4
    mov al, 4
    call AskQuestion
    
    mov CurrentProgress, 5
    mov CurrentQNum, 5
    mov al, 5
    call AskQuestion
    
    ; Mark category as completed (bit 0)
    mov al, CategoriesCompleted
    or al, 00000001b
    mov CategoriesCompleted, al
    
    call ShowResult
    ret
StartRegisterQuiz ENDP

; ============================================================================
; StartInterruptQuiz - Interrupt questions (Q6-Q10)
; ============================================================================
StartInterruptQuiz PROC
    call InitQuiz
    
    mov CurrentQNum, 6
    mov al, 6
    call AskQuestion
    
    mov CurrentQNum, 7
    mov al, 7
    call AskQuestion
    
    mov CurrentQNum, 8
    mov al, 8
    call AskQuestion
    
    mov CurrentQNum, 9
    mov al, 9
    call AskQuestion
    
    mov CurrentQNum, 10
    mov al, 10
    call AskQuestion
    
    ; Mark category as completed (bit 1)
    mov al, CategoriesCompleted
    or al, 00000010b
    mov CategoriesCompleted, al
    
    call ShowResult
    ret
StartInterruptQuiz ENDP

; ============================================================================
; StartInstructionQuiz - Instruction questions (Q11-Q15)
; ============================================================================
StartInstructionQuiz PROC
    call InitQuiz
    
    mov CurrentQNum, 11
    mov al, 11
    call AskQuestion
    
    mov CurrentQNum, 12
    mov al, 12
    call AskQuestion
    
    mov CurrentQNum, 13
    mov al, 13
    call AskQuestion
    
    mov CurrentQNum, 14
    mov al, 14
    call AskQuestion
    
    mov CurrentQNum, 15
    mov al, 15
    call AskQuestion
    
    ; Mark category as completed (bit 2)
    mov al, CategoriesCompleted
    or al, 00000100b
    mov CategoriesCompleted, al
    
    call ShowResult
    ret
StartInstructionQuiz ENDP

; ============================================================================
; StartAddressQuiz - Addressing mode questions (Q16-Q20)
; ============================================================================
StartAddressQuiz PROC
    call InitQuiz
    
    mov CurrentQNum, 16
    mov al, 16
    call AskQuestion
    
    mov CurrentQNum, 17
    mov al, 17
    call AskQuestion
    
    mov CurrentQNum, 18
    mov al, 18
    call AskQuestion
    
    mov CurrentQNum, 19
    mov al, 19
    call AskQuestion
    
    mov CurrentQNum, 20
    mov al, 20
    call AskQuestion
    
    ; Mark category as completed (bit 3)
    mov al, CategoriesCompleted
    or al, 00001000b
    mov CategoriesCompleted, al
    
    call ShowResult
    ret
StartAddressQuiz ENDP

; ============================================================================
; StartMixedQuiz - Mixed questions (Q1, Q6, Q11, Q16, Q2)
; ============================================================================
StartMixedQuiz PROC
    call InitQuiz
    
    mov CurrentQNum, 1
    mov al, 1
    call AskQuestion
    
    mov CurrentQNum, 6
    mov al, 6
    call AskQuestion
    
    mov CurrentQNum, 11
    mov al, 11
    call AskQuestion
    
    mov CurrentQNum, 16
    mov al, 16
    call AskQuestion
    
    mov CurrentQNum, 2
    mov al, 2
    call AskQuestion
    
    ; Mark category as completed (bit 4)
    mov al, CategoriesCompleted
    or al, 00010000b
    mov CategoriesCompleted, al
    
    call ShowResult
    ret
StartMixedQuiz ENDP

; ============================================================================
; AskQuestion - Display and process a single question
; Input: AL = question number (1-20)
; ============================================================================
AskQuestion PROC
    push ax
    
    call ClearScreen
    call NewLine
    
    ; Top border
    lea dx, QuestionBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    ; Question title with number
    mov ah, 09h
    lea dx, QuestionTitle
    int 21h
    
    ; Print question number (2 digits)
    pop ax
    push ax
    call PrintTwoDigit
    
    ; Close title bar - print spaces and closing |
    mov cx, 25
SpaceLoop:
    mov ah, 02h
    mov dl, ' '
    int 21h
    loop SpaceLoop
    
    mov ah, 02h
    mov dl, '|'
    int 21h
    
    call NewLine
    
    ; Bottom border
    lea dx, QuestionBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    ; Show progress bar
    pop ax
    push ax
    mov bl, TotalQuestions
    call ShowProgressBar
    
    ; Show question status
    call ShowQuestionStatus
    call NewLine
    
    ; Get question number and display appropriate question
    pop ax
    push ax
    
    ; Use table jump approach to avoid long jumps
    cmp al, 1
    jne TryQ2
    call DisplayQ1
    jmp AskForInput
TryQ2:
    cmp al, 2
    jne TryQ3
    call DisplayQ2
    jmp AskForInput
TryQ3:
    cmp al, 3
    jne TryQ4
    call DisplayQ3
    jmp AskForInput
TryQ4:
    cmp al, 4
    jne TryQ5
    call DisplayQ4
    jmp AskForInput
TryQ5:
    cmp al, 5
    jne TryQ6
    call DisplayQ5
    jmp AskForInput
TryQ6:
    cmp al, 6
    jne TryQ7
    call DisplayQ6
    jmp AskForInput
TryQ7:
    cmp al, 7
    jne TryQ8
    call DisplayQ7
    jmp AskForInput
TryQ8:
    cmp al, 8
    jne TryQ9
    call DisplayQ8
    jmp AskForInput
TryQ9:
    cmp al, 9
    jne TryQ10
    call DisplayQ9
    jmp AskForInput
TryQ10:
    cmp al, 10
    jne TryQ11
    call DisplayQ10
    jmp AskForInput
TryQ11:
    cmp al, 11
    jne TryQ12
    call DisplayQ11
    jmp AskForInput
TryQ12:
    cmp al, 12
    jne TryQ13
    call DisplayQ12
    jmp AskForInput
TryQ13:
    cmp al, 13
    jne TryQ14
    call DisplayQ13
    jmp AskForInput
TryQ14:
    cmp al, 14
    jne TryQ15
    call DisplayQ14
    jmp AskForInput
TryQ15:
    cmp al, 15
    jne TryQ16
    call DisplayQ15
    jmp AskForInput
TryQ16:
    cmp al, 16
    jne TryQ17
    call DisplayQ16
    jmp AskForInput
TryQ17:
    cmp al, 17
    jne TryQ18
    call DisplayQ17
    jmp AskForInput
TryQ18:
    cmp al, 18
    jne TryQ19
    call DisplayQ18
    jmp AskForInput
TryQ19:
    cmp al, 19
    jne TryQ20
    call DisplayQ19
    jmp AskForInput
TryQ20:
    call DisplayQ20
    
AskForInput:
    call NewLine
    call NewLine
    
    ; Bottom border
    lea dx, QuestionBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    ; Prompt for answer
    lea dx, AnswerPrompt
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    
    ; Get question number again for answer checking
    pop ax
    push ax
    
GetAnswerInput:
    ; Get user input
    mov ah, 01h
    int 21h
    
    ; Convert to uppercase
    cmp al, 'a'
    jb CheckValidAnswer
    cmp al, 'z'
    ja CheckValidAnswer
    sub al, 20h
    
CheckValidAnswer:
    cmp al, 'A'
    jb InvalidAnswer
    cmp al, 'D'
    ja InvalidAnswer
    
    ; Valid input - save answer
    mov UserAnswer, al
    
    ; Get question number
    pop ax
    call CheckAnswer
    ret
    
InvalidAnswer:
    call NewLine
    call NewLine
    lea dx, InvalidMsg
    mov bl, COLOR_ERROR
    call PrintColorLine
    call NewLine
    
    lea dx, AnswerPrompt
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    jmp GetAnswerInput
AskQuestion ENDP

; ============================================================================
; Display Question Procedures (Q1-Q20)
; ============================================================================
DisplayQ1 PROC
    lea dx, Q1Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q1A
    call PrintString
    call NewLine
    lea dx, Q1B
    call PrintString
    call NewLine
    lea dx, Q1C
    call PrintString
    call NewLine
    lea dx, Q1D
    call PrintString
    ret
DisplayQ1 ENDP

DisplayQ2 PROC
    lea dx, Q2Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q2A
    call PrintString
    call NewLine
    lea dx, Q2B
    call PrintString
    call NewLine
    lea dx, Q2C
    call PrintString
    call NewLine
    lea dx, Q2D
    call PrintString
    ret
DisplayQ2 ENDP

DisplayQ3 PROC
    lea dx, Q3Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q3A
    call PrintString
    call NewLine
    lea dx, Q3B
    call PrintString
    call NewLine
    lea dx, Q3C
    call PrintString
    call NewLine
    lea dx, Q3D
    call PrintString
    ret
DisplayQ3 ENDP

DisplayQ4 PROC
    lea dx, Q4Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q4A
    call PrintString
    call NewLine
    lea dx, Q4B
    call PrintString
    call NewLine
    lea dx, Q4C
    call PrintString
    call NewLine
    lea dx, Q4D
    call PrintString
    ret
DisplayQ4 ENDP

DisplayQ5 PROC
    lea dx, Q5Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q5A
    call PrintString
    call NewLine
    lea dx, Q5B
    call PrintString
    call NewLine
    lea dx, Q5C
    call PrintString
    call NewLine
    lea dx, Q5D
    call PrintString
    ret
DisplayQ5 ENDP

DisplayQ6 PROC
    lea dx, Q6Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q6A
    call PrintString
    call NewLine
    lea dx, Q6B
    call PrintString
    call NewLine
    lea dx, Q6C
    call PrintString
    call NewLine
    lea dx, Q6D
    call PrintString
    ret
DisplayQ6 ENDP

DisplayQ7 PROC
    lea dx, Q7Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q7A
    call PrintString
    call NewLine
    lea dx, Q7B
    call PrintString
    call NewLine
    lea dx, Q7C
    call PrintString
    call NewLine
    lea dx, Q7D
    call PrintString
    ret
DisplayQ7 ENDP

DisplayQ8 PROC
    lea dx, Q8Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q8A
    call PrintString
    call NewLine
    lea dx, Q8B
    call PrintString
    call NewLine
    lea dx, Q8C
    call PrintString
    call NewLine
    lea dx, Q8D
    call PrintString
    ret
DisplayQ8 ENDP

DisplayQ9 PROC
    lea dx, Q9Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q9A
    call PrintString
    call NewLine
    lea dx, Q9B
    call PrintString
    call NewLine
    lea dx, Q9C
    call PrintString
    call NewLine
    lea dx, Q9D
    call PrintString
    ret
DisplayQ9 ENDP

DisplayQ10 PROC
    lea dx, Q10Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q10A
    call PrintString
    call NewLine
    lea dx, Q10B
    call PrintString
    call NewLine
    lea dx, Q10C
    call PrintString
    call NewLine
    lea dx, Q10D
    call PrintString
    ret
DisplayQ10 ENDP

DisplayQ11 PROC
    lea dx, Q11Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q11A
    call PrintString
    call NewLine
    lea dx, Q11B
    call PrintString
    call NewLine
    lea dx, Q11C
    call PrintString
    call NewLine
    lea dx, Q11D
    call PrintString
    ret
DisplayQ11 ENDP

DisplayQ12 PROC
    lea dx, Q12Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q12A
    call PrintString
    call NewLine
    lea dx, Q12B
    call PrintString
    call NewLine
    lea dx, Q12C
    call PrintString
    call NewLine
    lea dx, Q12D
    call PrintString
    ret
DisplayQ12 ENDP

DisplayQ13 PROC
    lea dx, Q13Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q13A
    call PrintString
    call NewLine
    lea dx, Q13B
    call PrintString
    call NewLine
    lea dx, Q13C
    call PrintString
    call NewLine
    lea dx, Q13D
    call PrintString
    ret
DisplayQ13 ENDP

DisplayQ14 PROC
    lea dx, Q14Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q14A
    call PrintString
    call NewLine
    lea dx, Q14B
    call PrintString
    call NewLine
    lea dx, Q14C
    call PrintString
    call NewLine
    lea dx, Q14D
    call PrintString
    ret
DisplayQ14 ENDP

DisplayQ15 PROC
    lea dx, Q15Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q15A
    call PrintString
    call NewLine
    lea dx, Q15B
    call PrintString
    call NewLine
    lea dx, Q15C
    call PrintString
    call NewLine
    lea dx, Q15D
    call PrintString
    ret
DisplayQ15 ENDP

DisplayQ16 PROC
    lea dx, Q16Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q16A
    call PrintString
    call NewLine
    lea dx, Q16B
    call PrintString
    call NewLine
    lea dx, Q16C
    call PrintString
    call NewLine
    lea dx, Q16D
    call PrintString
    ret
DisplayQ16 ENDP

DisplayQ17 PROC
    lea dx, Q17Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q17A
    call PrintString
    call NewLine
    lea dx, Q17B
    call PrintString
    call NewLine
    lea dx, Q17C
    call PrintString
    call NewLine
    lea dx, Q17D
    call PrintString
    ret
DisplayQ17 ENDP

DisplayQ18 PROC
    lea dx, Q18Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q18A
    call PrintString
    call NewLine
    lea dx, Q18B
    call PrintString
    call NewLine
    lea dx, Q18C
    call PrintString
    call NewLine
    lea dx, Q18D
    call PrintString
    ret
DisplayQ18 ENDP

DisplayQ19 PROC
    lea dx, Q19Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q19A
    call PrintString
    call NewLine
    lea dx, Q19B
    call PrintString
    call NewLine
    lea dx, Q19C
    call PrintString
    call NewLine
    lea dx, Q19D
    call PrintString
    ret
DisplayQ19 ENDP

DisplayQ20 PROC
    lea dx, Q20Text
    call PrintString
    call NewLine
    call NewLine
    lea dx, Q20A
    call PrintString
    call NewLine
    lea dx, Q20B
    call PrintString
    call NewLine
    lea dx, Q20C
    call PrintString
    call NewLine
    lea dx, Q20D
    call PrintString
    ret
DisplayQ20 ENDP

; ============================================================================
; CheckAnswer - Check if answer is correct and display result
; Input: AL = question number, UserAnswer = user's answer
; ============================================================================
CheckAnswer PROC
    push ax
    
    ; Determine correct answer based on question number
    cmp al, 1
    jne ChkQ2
    lea si, Q1Ans
    lea di, Q1Exp
    jmp DoCheck
ChkQ2:
    cmp al, 2
    jne ChkQ3
    lea si, Q2Ans
    lea di, Q2Exp
    jmp DoCheck
ChkQ3:
    cmp al, 3
    jne ChkQ4
    lea si, Q3Ans
    lea di, Q3Exp
    jmp DoCheck
ChkQ4:
    cmp al, 4
    jne ChkQ5
    lea si, Q4Ans
    lea di, Q4Exp
    jmp DoCheck
ChkQ5:
    cmp al, 5
    jne ChkQ6
    lea si, Q5Ans
    lea di, Q5Exp
    jmp DoCheck
ChkQ6:
    cmp al, 6
    jne ChkQ7
    lea si, Q6Ans
    lea di, Q6Exp
    jmp DoCheck
ChkQ7:
    cmp al, 7
    jne ChkQ8
    lea si, Q7Ans
    lea di, Q7Exp
    jmp DoCheck
ChkQ8:
    cmp al, 8
    jne ChkQ9
    lea si, Q8Ans
    lea di, Q8Exp
    jmp DoCheck
ChkQ9:
    cmp al, 9
    jne ChkQ10
    lea si, Q9Ans
    lea di, Q9Exp
    jmp DoCheck
ChkQ10:
    cmp al, 10
    jne ChkQ11
    lea si, Q10Ans
    lea di, Q10Exp
    jmp DoCheck
ChkQ11:
    cmp al, 11
    jne ChkQ12
    lea si, Q11Ans
    lea di, Q11Exp
    jmp DoCheck
ChkQ12:
    cmp al, 12
    jne ChkQ13
    lea si, Q12Ans
    lea di, Q12Exp
    jmp DoCheck
ChkQ13:
    cmp al, 13
    jne ChkQ14
    lea si, Q13Ans
    lea di, Q13Exp
    jmp DoCheck
ChkQ14:
    cmp al, 14
    jne ChkQ15
    lea si, Q14Ans
    lea di, Q14Exp
    jmp DoCheck
ChkQ15:
    cmp al, 15
    jne ChkQ16
    lea si, Q15Ans
    lea di, Q15Exp
    jmp DoCheck
ChkQ16:
    cmp al, 16
    jne ChkQ17
    lea si, Q16Ans
    lea di, Q16Exp
    jmp DoCheck
ChkQ17:
    cmp al, 17
    jne ChkQ18
    lea si, Q17Ans
    lea di, Q17Exp
    jmp DoCheck
ChkQ18:
    cmp al, 18
    jne ChkQ19
    lea si, Q18Ans
    lea di, Q18Exp
    jmp DoCheck
ChkQ19:
    cmp al, 19
    jne ChkQ20
    lea si, Q19Ans
    lea di, Q19Exp
    jmp DoCheck
ChkQ20:
    lea si, Q20Ans
    lea di, Q20Exp
    
DoCheck:
    ; SI = correct answer pointer, DI = explanation pointer
    mov al, UserAnswer
    mov bl, [si]
    cmp al, bl
    jne WrongAnswer
    
    ; Correct answer
    call SuccessSound
    
    ; Update consecutive correct count
    inc ConsecutiveCorrect
    
    ; Update question status (mark as correct)
    pop ax
    push ax
    dec al  ; Convert to 0-based index
    mov ah, 0
    lea bx, QuestionStatus
    add bx, ax
    mov byte ptr [bx], 1
    
    call NewLine
    call NewLine
    lea dx, CorrectMsg
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    call NewLine
    
    inc CorrectCount
    jmp ShowExplanation
    
WrongAnswer:
    ; Wrong answer
    call ErrorSound
    
    ; Reset consecutive correct count
    mov ConsecutiveCorrect, 0
    
    ; Update question status (mark as wrong)
    pop ax
    push ax
    dec al
    mov ah, 0
    lea bx, QuestionStatus
    add bx, ax
    mov byte ptr [bx], 2
    pop ax
    inc al
    push ax
    
    call NewLine
    call NewLine
    lea dx, WrongMsg
    mov bl, COLOR_ERROR
    call PrintColorLine
    
    ; Show correct answer
    mov ah, 02h
    mov dl, [si]
    int 21h
    
    call NewLine
    
    ; Record wrong question
    pop ax
    push ax
    mov bl, WrongCount
    mov bh, 0
    push si
    lea si, WrongList
    add si, bx
    mov [si], al
    pop si
    inc WrongCount
    
ShowExplanation:
    ; Show explanation
    call NewLine
    lea dx, ExplanationLbl
    mov bl, COLOR_HINT
    call PrintColorLine
    
    push di
    pop dx
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, PressKeyMsg
    mov bl, COLOR_INFO
    call PrintColorLine
    call WaitKey
    
    pop ax
    ret
CheckAnswer ENDP

; ============================================================================
; ShowResult - Display quiz results
; ============================================================================
ShowResult PROC
    ; Calculate score
    mov al, CorrectCount
    mov ah, 0
    mov bl, 100
    mul bl
    mov bl, TotalQuestions
    div bl
    mov ScoreValue, al
    
    ; Mark that we have a score
    mov HasScore, 1
    
    call ClearScreen
    call NewLine
    
    ; Top border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    ; Title
    lea dx, ResultTitle
    mov bl, COLOR_TITLE
    call PrintColorLine
    call NewLine
    
    ; Bottom border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    call NewLine
    
    ; Total questions
    lea dx, ResultTotal
    mov bl, COLOR_INFO
    call PrintColorLine
    mov al, TotalQuestions
    call PrintNumber
    call NewLine
    
    ; Correct answers
    lea dx, ResultCorrect
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    mov al, CorrectCount
    call PrintNumber
    call NewLine
    
    ; Wrong answers
    lea dx, ResultWrong
    mov bl, COLOR_ERROR
    call PrintColorLine
    mov al, WrongCount
    call PrintNumber
    call NewLine
    
    ; Score
    lea dx, ResultScore
    mov bl, COLOR_INFO
    call PrintColorLine
    mov al, ScoreValue
    call PrintNumber
    call NewLine
    
    ; Level
    lea dx, ResultLevel
    mov bl, COLOR_INFO
    call PrintColorLine
    
    mov al, ScoreValue
    cmp al, 90
    jb TryGood
    lea dx, LevelExcellent
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    jmp ShowWrongQuestions
    
TryGood:
    cmp al, 75
    jb TryPass
    lea dx, LevelGood
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    jmp ShowWrongQuestions
    
TryPass:
    cmp al, 60
    jb ShowPracticing
    lea dx, LevelPass
    mov bl, COLOR_HINT
    call PrintColorLine
    jmp ShowWrongQuestions
    
ShowPracticing:
    lea dx, LevelPractice
    mov bl, COLOR_ERROR
    call PrintColorLine
    
ShowWrongQuestions:
    call NewLine
    call NewLine
    
    ; Show wrong question numbers if any
    cmp WrongCount, 0
    je NoWrongQuestions
    
    lea dx, ResultWrongQ
    mov bl, COLOR_ERROR
    call PrintColorLine
    
    mov cl, WrongCount
    mov ch, 0
    lea si, WrongList
    
PrintWrongNumbers:
    mov al, [si]
    cmp al, 0
    je NextWrongNum
    
    call PrintTwoDigit
    
    mov ah, 02h
    mov dl, ' '
    int 21h
    
NextWrongNum:
    inc si
    loop PrintWrongNumbers
    
    call NewLine
    
NoWrongQuestions:
    call NewLine
    
    ; Save to history
    call SaveToHistory
    
    ; Check for achievements
    call CheckAchievements
    
    ; Bottom border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, PressKeyMsg
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    call WaitKey
    
    ret
ShowResult ENDP

; ============================================================================
; ShowReviewMenu - Display review knowledge menu
; ============================================================================
ShowReviewMenu PROC
ReviewLoop:
    call ClearScreen
    call NewLine
    
    ; Top border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    ; Title
    lea dx, ReviewTitle
    mov bl, COLOR_TITLE
    call PrintColorLine
    call NewLine
    
    ; Bottom border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    call NewLine
    
    ; Review options
    lea dx, RevOpt1
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, RevOpt2
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, RevOpt3
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, RevOpt4
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, RevOpt5
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, CatOpt0
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    call NewLine
    
    ; Bottom border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    ; Prompt
    lea dx, ReviewPrompt
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    
    ; Get choice
    mov ah, 01h
    int 21h
    
    cmp al, '1'
    jne Rev2
    call DisplayGeneralRegisters
    jmp ReviewLoop
Rev2:
    cmp al, '2'
    jne Rev3
    call DisplaySegmentRegisters
    jmp ReviewLoop
Rev3:
    cmp al, '3'
    jne Rev4
    call DisplayInterrupts
    jmp ReviewLoop
Rev4:
    cmp al, '4'
    jne Rev5
    call DisplayInstructions
    jmp ReviewLoop
Rev5:
    cmp al, '5'
    jne Rev0
    call DisplayAddressingModes
    jmp ReviewLoop
Rev0:
    cmp al, '0'
    jne RevInvalid
    ret
    
RevInvalid:
    ; Invalid
    call NewLine
    call NewLine
    lea dx, InvalidOption
    mov bl, COLOR_ERROR
    call PrintColorLine
    call WaitKey
    jmp ReviewLoop
ShowReviewMenu ENDP

; ============================================================================
; DisplayGeneralRegisters - Show general register info
; ============================================================================
DisplayGeneralRegisters PROC
    call ClearScreen
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, RevOpt1
    mov bl, COLOR_TITLE
    call PrintColorLine
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, ReviewReg1
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewReg2
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewReg3
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewReg4
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewReg5
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewReg6
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewReg7
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewReg8
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewReg9
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, PressKeyMsg
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    call WaitKey
    ret
DisplayGeneralRegisters ENDP

; ============================================================================
; DisplaySegmentRegisters - Show segment register info
; ============================================================================
DisplaySegmentRegisters PROC
    call ClearScreen
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, RevOpt2
    mov bl, COLOR_TITLE
    call PrintColorLine
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, ReviewSeg1
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewSeg2
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewSeg3
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewSeg4
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewSeg5
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, PressKeyMsg
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    call WaitKey
    ret
DisplaySegmentRegisters ENDP

; ============================================================================
; DisplayInterrupts - Show interrupt info
; ============================================================================
DisplayInterrupts PROC
    call ClearScreen
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, RevOpt3
    mov bl, COLOR_TITLE
    call PrintColorLine
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, ReviewInt1
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewInt2
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewInt3
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewInt4
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewInt5
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, PressKeyMsg
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    call WaitKey
    ret
DisplayInterrupts ENDP

; ============================================================================
; DisplayInstructions - Show instruction info
; ============================================================================
DisplayInstructions PROC
    call ClearScreen
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, RevOpt4
    mov bl, COLOR_TITLE
    call PrintColorLine
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, ReviewIns1
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewIns2
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewIns3
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewIns4
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewIns5
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewIns6
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewIns7
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, PressKeyMsg
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    call WaitKey
    ret
DisplayInstructions ENDP

; ============================================================================
; DisplayAddressingModes - Show addressing mode info
; ============================================================================
DisplayAddressingModes PROC
    call ClearScreen
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, RevOpt5
    mov bl, COLOR_TITLE
    call PrintColorLine
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, ReviewAddr1
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewAddr2
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewAddr3
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewAddr4
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewAddr5
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewAddr6
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, PressKeyMsg
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    call WaitKey
    ret
DisplayAddressingModes ENDP

; ============================================================================
; ShowHelp - Display help screen
; ============================================================================
ShowHelp PROC
    call ClearScreen
    call NewLine
    
    ; Top border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    ; Title
    lea dx, HelpTitle
    mov bl, COLOR_TITLE
    call PrintColorLine
    call NewLine
    
    ; Bottom border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    call NewLine
    
    ; Help content
    lea dx, HelpLine1
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, HelpLine2
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, HelpLine3
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, HelpLine4
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, HelpLine5
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, HelpLine6
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, HelpLine7
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, HelpLine8
    mov bl, COLOR_INFO
    call PrintColorLine
    call NewLine
    
    lea dx, HelpLine9
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, HelpLine10
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
    lea dx, HelpLine11
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    call NewLine
    
    ; Bottom border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, PressKeyMsg
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    call WaitKey
    ret
ShowHelp ENDP

; ============================================================================
; ViewLastScore - Display last quiz score
; ============================================================================
ViewLastScore PROC
    call ClearScreen
    call NewLine
    
    ; Check if score exists
    cmp HasScore, 0
    jne DisplayScore
    
    lea dx, NoScoreMsg
    mov bl, COLOR_ERROR
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, PressKeyMsg
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    call WaitKey
    ret
    
DisplayScore:
    ; Top border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    ; Title
    lea dx, ResultTitle
    mov bl, COLOR_TITLE
    call PrintColorLine
    call NewLine
    
    ; Bottom border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    call NewLine
    
    ; Total questions
    lea dx, ResultTotal
    mov bl, COLOR_INFO
    call PrintColorLine
    mov al, TotalQuestions
    call PrintNumber
    call NewLine
    
    ; Correct answers
    lea dx, ResultCorrect
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    mov al, CorrectCount
    call PrintNumber
    call NewLine
    
    ; Wrong answers
    lea dx, ResultWrong
    mov bl, COLOR_ERROR
    call PrintColorLine
    mov al, WrongCount
    call PrintNumber
    call NewLine
    
    ; Score
    lea dx, ResultScore
    mov bl, COLOR_INFO
    call PrintColorLine
    mov al, ScoreValue
    call PrintNumber
    call NewLine
    call NewLine
    
    ; Bottom border
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, PressKeyMsg
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    call WaitKey
    ret
ViewLastScore ENDP

; ============================================================================
; SaveScoreReport - Save score to SCORE.TXT
; ============================================================================
SaveScoreReport PROC
    call ClearScreen
    call NewLine
    
    ; Check if score exists
    cmp HasScore, 0
    jne DoSave
    
    lea dx, NoScoreSave
    mov bl, COLOR_ERROR
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, PressKeyMsg
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    call WaitKey
    ret
    
DoSave:
    ; Prepare report buffers with actual numbers
    ; Convert TotalQuestions to string
    mov al, TotalQuestions
    lea di, ReportBuf4
    call ByteToStr
    
    ; Convert CorrectCount to string
    mov al, CorrectCount
    lea di, ReportBuf5
    call ByteToStr
    
    ; Convert WrongCount to string
    mov al, WrongCount
    lea di, ReportBuf6
    call ByteToStr
    
    ; Convert ScoreValue to string
    mov al, ScoreValue
    lea di, ReportBuf7
    call ByteToStr
    
    ; Create file
    mov ah, 3Ch
    mov cx, 0
    lea dx, ScoreFileName
    int 21h
    jc SaveError
    
    ; File handle in AX, save to BX
    mov bx, ax
    
    ; Write header line 1
    mov ah, 40h
    mov cx, 42
    lea dx, ReportLine1
    int 21h
    
    ; Write header line 2
    mov ah, 40h
    mov cx, 42
    lea dx, ReportLine2
    int 21h
    
    ; Write header line 3
    mov ah, 40h
    mov cx, 42
    lea dx, ReportLine3
    int 21h
    
    ; Write blank line
    mov ah, 40h
    mov cx, 2
    lea dx, ReportBlank
    int 21h
    
    ; Write Total Questions
    mov ah, 40h
    mov cx, 22
    lea dx, ReportLine4
    int 21h
    
    ; Write Correct Answers
    mov ah, 40h
    mov cx, 22
    lea dx, ReportLine5
    int 21h
    
    ; Write Wrong Answers
    mov ah, 40h
    mov cx, 20
    lea dx, ReportLine6
    int 21h
    
    ; Write Score
    mov ah, 40h
    mov cx, 17
    lea dx, ReportLine7
    int 21h
    
    ; Close file
    mov ah, 3Eh
    int 21h
    
    ; Success message
    lea dx, FileCreateOK
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, PressKeyMsg
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    call WaitKey
    ret
    
SaveError:
    lea dx, FileCreateErr
    mov bl, COLOR_ERROR
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, PressKeyMsg
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    call WaitKey
    ret
SaveScoreReport ENDP

; ============================================================================
; ByteToStr - Convert byte to string (for file output)
; Input: AL = number (0-255), DI = buffer address
; Output: buffer filled with ASCII digits (space padded, 3 chars)
; ============================================================================
ByteToStr PROC
    push ax
    push bx
    push cx
    push dx
    push di
    
    ; Initialize buffer with spaces
    mov byte ptr [di], ' '
    mov byte ptr [di+1], ' '
    mov byte ptr [di+2], ' '
    
    ; Convert number to string
    mov ah, 0
    mov cx, 0
    
    ; Special case for 0
    cmp ax, 0
    jne ByteDiv
    mov byte ptr [di+2], '0'
    jmp ByteDone
    
ByteDiv:
    cmp ax, 0
    je ByteStore
    mov dx, 0
    mov bx, 10
    div bx
    push dx
    inc cx
    jmp ByteDiv
    
ByteStore:
    ; Store digits right-aligned
    ; Start from position 2 (rightmost)
    add di, 2
ByteStoreLoop:
    cmp cx, 0
    je ByteDone
    pop dx
    add dl, '0'
    mov [di], dl
    dec di
    dec cx
    jmp ByteStoreLoop
    
ByteDone:
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret
ByteToStr ENDP

; ============================================================================
; UTILITY PROCEDURES
; ============================================================================

; ============================================================================
; PlaySound - Play a single tone through PC speaker
; Input: BX = frequency (Hz), CX = duration (in loops)
; ============================================================================
PlaySound PROC
    push ax
    push bx
    push cx
    push dx
    
    ; Check if frequency is 0 (rest/silence)
    cmp bx, 0
    je SoundEnd
    
    ; Turn on speaker
    in al, 61h
    or al, 03h
    out 61h, al
    
    ; Set up timer chip (8253/8254)
    mov al, 0B6h
    out 43h, al
    
    ; Calculate divisor = 1193180 / frequency
    ; Save CX (duration)
    push cx
    
    mov dx, 12h      ; High word of 1193180
    mov ax, 34DCh    ; Low word
    div bx           ; DX:AX / BX -> AX = quotient
    
    ; Send divisor to timer
    out 42h, al      ; Low byte
    mov al, ah
    out 42h, al      ; High byte
    
    ; Restore duration
    pop cx
    
    ; Delay based on CX - make it longer for audible notes
SoundDelay:
    push cx
    mov cx, 0FFFFh   ; Longer delay for each tick
InnerDelay:
    nop
    loop InnerDelay
    pop cx
    dec cx
    cmp cx, 0
    jne SoundDelay
    
SoundEnd:
    ; Turn off speaker
    in al, 61h
    and al, 0FCh
    out 61h, al
    
    pop dx
    pop cx
    pop bx
    pop ax
    ret
PlaySound ENDP

; ============================================================================
; PlayMelody - Play a sequence of notes
; Input: SI = pointer to melody data
; Melody format: BYTE count, then count pairs of WORD frequency, WORD duration
; ============================================================================
PlayMelody PROC
    push ax
    push bx
    push cx
    push si
    
    ; Get number of notes
    mov cl, [si]
    mov ch, 0
    inc si
    
PlayNextNote:
    cmp cx, 0
    je MelodyDone
    
    ; Get frequency (WORD)
    mov bx, [si]
    inc si
    inc si
    
    ; Get duration (WORD)
    push cx
    mov cx, [si]
    inc si
    inc si
    
    ; Play the note
    call PlaySound
    
    ; Longer pause between notes for clarity
    push cx
    mov cx, 3
    mov bx, 0  ; Silence
    call PlaySound
    pop cx
    
    pop cx
    dec cx
    jmp PlayNextNote
    
MelodyDone:
    pop si
    pop cx
    pop bx
    pop ax
    ret
PlayMelody ENDP

; ============================================================================
; Beep - Quick beep sound (single note)
; ============================================================================
Beep PROC
    push si
    lea si, ClickMelody
    call PlayMelody
    pop si
    ret
Beep ENDP

; ============================================================================
; SuccessSound - Play success melody
; ============================================================================
SuccessSound PROC
    push si
    lea si, SuccessMelody
    call PlayMelody
    pop si
    ret
SuccessSound ENDP

; ============================================================================
; ErrorSound - Play error melody
; ============================================================================
ErrorSound PROC
    push si
    lea si, ErrorMelody
    call PlayMelody
    pop si
    ret
ErrorSound ENDP

; ============================================================================
; WelcomeSound - Play welcome melody
; ============================================================================
WelcomeSound PROC
    push si
    lea si, WelcomeMelody
    call PlayMelody
    pop si
    ret
WelcomeSound ENDP

; ============================================================================
; ShortDelay - Short delay for animation
; ============================================================================
ShortDelay PROC
    push cx
    mov cx, 0FFFFh
DelayLoop:
    nop
    loop DelayLoop
    pop cx
    ret
ShortDelay ENDP

; ============================================================================
; ClearScreen - Clear screen and reset cursor
; ============================================================================
ClearScreen PROC
    push ax
    push bx
    push cx
    push dx
    
    ; Scroll up entire window
    mov ax, 0600h
    mov bh, 07h
    mov cx, 0000h
    mov dx, 184Fh
    int 10h
    
    ; Set cursor to top-left
    mov ah, 02h
    mov bh, 00h
    mov dx, 0000h
    int 10h
    
    pop dx
    pop cx
    pop bx
    pop ax
    ret
ClearScreen ENDP

; ============================================================================
; PrintString - Print $ terminated string using DOS
; Input: DX = offset of string
; ============================================================================
PrintString PROC
    push ax
    mov ah, 09h
    int 21h
    pop ax
    ret
PrintString ENDP

; ============================================================================
; PrintColorLine - Print $ terminated string with color using BIOS
; Input: DX = offset of string, BL = color attribute
; ============================================================================
PrintColorLine PROC
    push ax
    push bx
    push cx
    push dx
    push si
    
    mov si, dx
    
PrintColorLoop:
    mov al, [si]
    cmp al, '$'
    je PrintColorDone
    
    ; Print character with color
    mov ah, 09h
    mov bh, 00h
    mov cx, 1
    int 10h
    
    ; Move cursor right
    mov ah, 03h
    mov bh, 00h
    int 10h
    inc dl
    mov ah, 02h
    mov bh, 00h
    int 10h
    
    inc si
    jmp PrintColorLoop
    
PrintColorDone:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
PrintColorLine ENDP

; ============================================================================
; NewLine - Print carriage return and line feed
; ============================================================================
NewLine PROC
    push ax
    push dx
    
    mov ah, 02h
    mov dl, 13
    int 21h
    
    mov ah, 02h
    mov dl, 10
    int 21h
    
    pop dx
    pop ax
    ret
NewLine ENDP

; ============================================================================
; WaitKey - Wait for any key press
; ============================================================================
WaitKey PROC
    push ax
    mov ah, 08h
    int 21h
    pop ax
    ret
WaitKey ENDP

; ============================================================================
; PrintNumber - Print a byte value (0-255) as decimal
; Input: AL = number to print
; ============================================================================
PrintNumber PROC
    push ax
    push bx
    push cx
    push dx
    
    mov ah, 0
    mov cx, 0
    
    ; Handle zero special case
    cmp ax, 0
    jne DivLoop
    mov ah, 02h
    mov dl, '0'
    int 21h
    jmp PrintDone
    
DivLoop:
    cmp ax, 0
    je PrintDigits
    
    mov dx, 0
    mov bx, 10
    div bx
    push dx
    inc cx
    jmp DivLoop
    
PrintDigits:
    cmp cx, 0
    je PrintDone
    
    pop dx
    add dl, '0'
    mov ah, 02h
    int 21h
    dec cx
    jmp PrintDigits
    
PrintDone:
    pop dx
    pop cx
    pop bx
    pop ax
    ret
PrintNumber ENDP

; ============================================================================
; PrintTwoDigit - Print a byte value as 2-digit decimal (01, 02, etc.)
; Input: AL = number to print (0-99)
; ============================================================================
PrintTwoDigit PROC
    push ax
    push bx
    push dx
    
    mov ah, 0
    mov bl, 10
    div bl
    
    ; Print tens digit
    push ax
    mov dl, al
    add dl, '0'
    mov ah, 02h
    int 21h
    
    ; Print ones digit
    pop ax
    mov dl, ah
    add dl, '0'
    mov ah, 02h
    int 21h
    
    pop dx
    pop bx
    pop ax
    ret
PrintTwoDigit ENDP

; ============================================================================
; ENHANCED FEATURES PROCEDURES
; ============================================================================

; ============================================================================
; ShowProgressBar - Display progress bar
; Input: AL = current, BL = total
; ============================================================================
ShowProgressBar PROC
    push ax
    push bx
    push cx
    push dx
    
    lea dx, ProgressLabel
    push bx
    mov bl, COLOR_HINT
    call PrintColorLine
    pop bx
    
    ; Calculate filled blocks = (current * 10) / total
    push bx
    mov ah, 0
    mov bl, 10
    mul bl
    pop bx
    div bl
    mov cl, al  ; CL = filled blocks
    
    ; Draw filled part
    mov ch, 0
DrawFilled:
    cmp cx, 0
    je DrawEmpty
    push cx
    mov ah, 02h
    mov dl, 219  ; █
    int 21h
    pop cx
    dec cx
    jmp DrawFilled
    
DrawEmpty:
    ; Draw empty part (10 - filled)
    mov cl, 10
    sub cl, al
    mov ch, 0
DrawEmptyLoop:
    cmp cx, 0
    je ProgressDone
    push cx
    mov ah, 02h
    mov dl, 176  ; ░
    int 21h
    pop cx
    dec cx
    jmp DrawEmptyLoop
    
ProgressDone:
    lea dx, ProgressEnd
    push bx
    mov bl, COLOR_HINT
    call PrintColorLine
    pop bx
    
    ; Show percentage
    pop dx
    push dx
    mov al, dl  ; current
    mov ah, 0
    mov bl, 100
    mul bl
    pop bx
    push bx
    div bl
    call PrintNumber
    
    mov ah, 02h
    mov dl, '%'
    int 21h
    
    call NewLine
    
    pop dx
    pop cx
    pop bx
    pop ax
    ret
ShowProgressBar ENDP

; ============================================================================
; ShowQuestionStatus - Display question status indicators
; ============================================================================
ShowQuestionStatus PROC
    push ax
    push bx
    push cx
    push si
    
    mov ah, 02h
    mov dl, ' '
    int 21h
    mov dl, ' '
    int 21h
    
    ; Show status for each question
    lea si, QuestionStatus
    mov cl, TotalQuestions
    mov ch, 0
    
ShowStatusLoop:
    cmp cx, 0
    je StatusDone
    
    mov al, [si]
    cmp al, 0
    je ShowNotAnswered
    cmp al, 1
    je ShowCorrect
    
ShowWrong:
    mov ah, 02h
    mov dl, 'X'
    int 21h
    jmp NextStatus
    
ShowCorrect:
    mov ah, 02h
    mov dl, 1Bh  ; →
    int 21h
    jmp NextStatus
    
ShowNotAnswered:
    mov ah, 02h
    mov dl, 'O'
    int 21h
    
NextStatus:
    inc si
    dec cx
    jmp ShowStatusLoop
    
StatusDone:
    call NewLine
    
    pop si
    pop cx
    pop bx
    pop ax
    ret
ShowQuestionStatus ENDP

; ============================================================================
; ReviewWrongQuestions - Review all wrong questions
; ============================================================================
ReviewWrongQuestions PROC
    call ClearScreen
    call NewLine
    
    ; Check if there are wrong questions
    cmp WrongCount, 0
    jne HasWrong
    
    ; No wrong questions
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, ReviewWrongTitle
    mov bl, COLOR_TITLE
    call PrintColorLine
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, NoWrongMsg
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    call NewLine
    call NewLine
    
    lea dx, PressKeyMsg
    mov bl, COLOR_INFO
    call PrintColorLine
    call WaitKey
    ret
    
HasWrong:
    ; Review each wrong question
    mov cl, WrongCount
    mov ch, 0
    lea si, WrongList
    
ReviewWrongLoop:
    cmp cx, 0
    je ReviewWrongDone
    
    push cx
    push si
    
    mov al, [si]
    cmp al, 0
    je SkipThisWrong
    
    ; Ask this question again
    call AskQuestion
    
SkipThisWrong:
    pop si
    pop cx
    inc si
    dec cx
    jmp ReviewWrongLoop
    
ReviewWrongDone:
    ret
ReviewWrongQuestions ENDP

; ============================================================================
; ShowAchievements - Display achievement status
; ============================================================================
ShowAchievements PROC
    call ClearScreen
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, AchieveTitle
    mov bl, COLOR_TITLE
    call PrintColorLine
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    call NewLine
    
    ; Achievement 1 - Perfect Score
    cmp Achievement1, 0
    je ShowAch1Empty
    lea dx, Achieve1Got
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    jmp Ach2
ShowAch1Empty:
    lea dx, Achieve1Msg
    mov bl, COLOR_INFO
    call PrintColorLine
    
Ach2:
    call NewLine
    
    ; Achievement 2 - Quick Learner
    cmp Achievement2, 0
    je ShowAch2Empty
    lea dx, Achieve2Got
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    jmp Ach3
ShowAch2Empty:
    lea dx, Achieve2Msg
    mov bl, COLOR_INFO
    call PrintColorLine
    
Ach3:
    call NewLine
    
    ; Achievement 3 - Category Master
    cmp Achievement3, 0
    je ShowAch3Empty
    lea dx, Achieve3Got
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    jmp AchDone
ShowAch3Empty:
    lea dx, Achieve3Msg
    mov bl, COLOR_INFO
    call PrintColorLine
    
AchDone:
    call NewLine
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, PressKeyMsg
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    call WaitKey
    ret
ShowAchievements ENDP

; ============================================================================
; ShowStatistics - Display quiz statistics
; ============================================================================
ShowStatistics PROC
    call ClearScreen
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, StatsTitle
    mov bl, COLOR_TITLE
    call PrintColorLine
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    call NewLine
    
    ; Total tests
    lea dx, StatsTotalTests
    mov bl, COLOR_INFO
    call PrintColorLine
    mov al, HistoryCount
    call PrintNumber
    call NewLine
    
    ; Best score
    lea dx, StatsBestScore
    mov bl, COLOR_INFO
    call PrintColorLine
    call FindBestScore
    call PrintNumber
    call NewLine
    
    ; Average score
    lea dx, StatsAvgScore
    mov bl, COLOR_INFO
    call PrintColorLine
    call CalculateAverage
    call PrintNumber
    call NewLine
    call NewLine
    
    ; Show history
    cmp HistoryCount, 0
    je NoHistory
    
    mov cl, HistoryCount
    mov ch, 0
    lea si, History1
    
ShowHistoryLoop:
    cmp cx, 0
    je HistoryDone
    
    push cx
    push si
    
    mov ah, 02h
    mov dl, ' '
    int 21h
    mov dl, ' '
    int 21h
    
    mov al, [si]
    call PrintNumber
    
    mov ah, 02h
    mov dl, ' '
    int 21h
    mov dl, 'p'
    int 21h
    mov dl, 't'
    int 21h
    mov dl, 's'
    int 21h
    
    call NewLine
    
    pop si
    pop cx
    inc si
    dec cx
    jmp ShowHistoryLoop
    
NoHistory:
    lea dx, NoScoreMsg
    mov bl, COLOR_HINT
    call PrintColorLine
    call NewLine
    
HistoryDone:
    call NewLine
    
    lea dx, MenuBorder
    mov bl, COLOR_BORDER
    call PrintColorLine
    call NewLine
    
    lea dx, PressKeyMsg
    mov bl, COLOR_SUCCESS
    call PrintColorLine
    call WaitKey
    ret
ShowStatistics ENDP

; ============================================================================
; FindBestScore - Find best score in history
; Output: AL = best score
; ============================================================================
FindBestScore PROC
    push bx
    push cx
    
    mov al, 0
    cmp HistoryCount, 0
    je BestDone
    
    mov cl, HistoryCount
    mov ch, 0
    lea bx, History1
    
FindBestLoop:
    cmp [bx], al
    jbe NotBetter
    mov al, [bx]
NotBetter:
    inc bx
    loop FindBestLoop
    
BestDone:
    pop cx
    pop bx
    ret
FindBestScore ENDP

; ============================================================================
; CalculateAverage - Calculate average score
; Output: AL = average
; ============================================================================
CalculateAverage PROC
    push bx
    push cx
    push dx
    
    mov ax, 0
    cmp HistoryCount, 0
    je AvgDone
    
    ; Sum all scores
    mov cl, HistoryCount
    mov ch, 0
    lea bx, History1
    
SumLoop:
    mov dl, [bx]
    add al, dl
    inc bx
    loop SumLoop
    
    ; Divide by count
    mov ah, 0
    mov bl, HistoryCount
    div bl
    
AvgDone:
    pop dx
    pop cx
    pop bx
    ret
CalculateAverage ENDP

; ============================================================================
; SaveToHistory - Save current score to history
; ============================================================================
SaveToHistory PROC
    push ax
    push bx
    
    ; Shift history if full
    cmp HistoryCount, 5
    jb AddToHistory
    
    ; Shift entries
    mov al, History2
    mov History1, al
    mov al, History3
    mov History2, al
    mov al, History4
    mov History3, al
    mov al, History5
    mov History4, al
    
    ; Add new score
    mov al, ScoreValue
    mov History5, al
    jmp HistorySaved
    
AddToHistory:
    ; Find position to add
    mov bl, HistoryCount
    mov bh, 0
    lea si, History1
    add si, bx
    
    mov al, ScoreValue
    mov [si], al
    
    inc HistoryCount
    
HistorySaved:
    pop bx
    pop ax
    ret
SaveToHistory ENDP

; ============================================================================
; CheckAchievements - Check and unlock achievements
; ============================================================================
CheckAchievements PROC
    push ax
    
    ; Check Achievement 1 - Perfect Score
    cmp ScoreValue, 100
    jne CheckAch2
    cmp Achievement1, 0
    jne CheckAch2
    mov Achievement1, 1
    call DisplayNewAchievement
    
CheckAch2:
    ; Check Achievement 2 - Quick Learner (5 in a row)
    cmp ConsecutiveCorrect, 5
    jb CheckAch3
    cmp Achievement2, 0
    jne CheckAch3
    mov Achievement2, 1
    call DisplayNewAchievement
    
CheckAch3:
    ; Check Achievement 3 - All Categories
    mov al, CategoriesCompleted
    cmp al, 00011111b  ; All 5 categories
    jne AchieveDone
    cmp Achievement3, 0
    jne AchieveDone
    mov Achievement3, 1
    call DisplayNewAchievement
    
AchieveDone:
    pop ax
    ret
CheckAchievements ENDP

; ============================================================================
; DisplayNewAchievement - Show achievement unlock message
; ============================================================================
DisplayNewAchievement PROC
    push ax
    push bx
    push dx
    
    call NewLine
    lea dx, NewAchieveMsg
    mov bl, COLOR_TITLE
    call PrintColorLine
    call NewLine
    call SuccessSound
    call ShortDelay
    call ShortDelay
    
    pop dx
    pop bx
    pop ax
    ret
DisplayNewAchievement ENDP

; ============================================================================
; END OF PROGRAM
; ============================================================================
END MAIN
