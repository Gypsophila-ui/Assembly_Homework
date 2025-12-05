.MODEL small
.STACK 100h
.DATA
MSG DB 'Press keys, press SHIFT to exit...', 0Dh,0Ah, '$'

.CODE
START:
    MOV AX, @DATA
    MOV DS, AX

    LEA SI, MSG
PRINT_MSG:
    LODSB                  ; AL = [SI], SI++
    CMP AL, '$'
    JE MAIN_LOOP
    MOV AH, 0Eh
    MOV BH, 0
    MOV BL, 7
    INT 10h
    JMP PRINT_MSG

;====================================
; 主循环：读取按键 → 显示 → 判断是否 SHIFT
;====================================
MAIN_LOOP:

WAIT_KEY:
    MOV AH, 00h
    INT 16h             ; AL = ASCII, AH = Scan code

    ; 判断是否按下左或右 Shift
    ; 左 Shift 扫描码 = 2Ah
    ; 右 Shift 扫描码 = 36h
    CMP AH, 2Ah
    JE EXIT_PROGRAM
    CMP AH, 36h
    JE EXIT_PROGRAM

    ; 显示按下的字符（如果 AL 不为 0）
    CMP AL, 0
    JE MAIN_LOOP        ; 无 ASCII（功能键）则忽略

    MOV AH, 0Eh
    MOV BH, 0
    MOV BL, 7
    INT 10h

    JMP MAIN_LOOP


;====================================
; 程序结束
;====================================
EXIT_PROGRAM:
    ; 正常退出（不能用 INT 21h，直接停机）
    HLT
    JMP EXIT_PROGRAM     ; 防止继续执行

END START

