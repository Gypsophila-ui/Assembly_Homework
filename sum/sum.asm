.MODEL SMALL
.STACK 100h

.DATA
    msg_input   DB 'input a number between 1 and 100 :$'
    msg_output  DB 0Dh,0Ah,'The sum is : $'
    num         DW ?
    sum         DW 0
    result      DB 6 DUP('$')

.CODE
START:
    MOV AX, @DATA
    MOV DS, AX

    MOV DX, OFFSET msg_input
    MOV AH, 09h
    INT 21H

    XOR CX, CX       ; 清空CX用于结果
    
READ_LOOP:
    MOV AH, 01H      ; 读键盘字符
    INT 21H
    CMP AL, 0DH      ; 回车键结束
    JE  INPUT_DONE
    SUB AL, '0'      ; 转换为数值
    CMP AL, '9'
    JA  READ_LOOP    ; 忽略非数字
    MOV BL, AL       ; 保存当前数字
    MOV AX, CX
    MOV CX, 10
    MUL CX
    ADD AX, BX       ; AX += 当前数字
    MOV CX, AX     
    JMP READ_LOOP

 INPUT_DONE:
    MOV AX, CX
    MOV num, AX
    MOV CX, AX
    MOV BX, 1
    XOR AX, AX

SUM_LOOP:
    ADD AX, BX
    INC BX
    LOOP SUM_LOOP
    MOV sum, AX
    LEA DX, msg_output
    MOV AH, 09h
    INT 21h
    MOV AX, sum
    CALL PRINT_DECIMAL
    MOV AH, 4Ch
    INT 21h

PRINT_DECIMAL PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    XOR CX, CX
    MOV BX, 10

CONVERT_LOOP:
    XOR DX, DX
    DIV BX
    PUSH DX
    INC CX
    CMP AX, 0
    JNE CONVERT_LOOP

PRINT_LOOP:
    POP DX
    ADD DL, '0'
    MOV AH, 02h
    INT 21h
    LOOP PRINT_LOOP
    POP DX
    POP CX
    POP BX
    POP AX
    RET

PRINT_DECIMAL ENDP

END START















