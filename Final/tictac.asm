.model small
.stack 100h
.data
board     db 9 dup(0)    ; 0=空, 1=X, 2=O
prompt    db 'Enter position (1-9): $'
win_msg   db 'Player $'
win_msg2  db ' wins!$'
draw_msg  db 'Draw!$'
invalid_msg db 'Invalid input. Enter 1-9.$'
newline_msg   db 10,13,'$' 
player    db 1            ; 1=X, 2=O

.code
start:
    mov ax, @data
    mov ds, ax
    mov es, ax

    ; 初始化棋盘
    lea si, board
    mov cx, 9
    mov al, 0
init_loop:
    mov [si], al
    inc si
    loop init_loop

    ; 显示初始棋盘
    call display_board

game_loop:
    ; 输入提示
    lea dx, prompt
    mov ah, 9
    int 21h

    ; 读取输入
    mov ah, 1
    int 21h
    cmp al, '1'
    jb invalid_input
    cmp al, '9'
    ja invalid_input

    xor ah, ah

    ; 转换为0-8索引
    sub al, '0'
    dec al

    ; 检查位置
    lea si, board
    add si, ax
    cmp byte ptr [si], 0
    jnz invalid_input

    ; 标记棋盘
    mov bl, player
    mov [si], bl

    ; 显示更新
    call display_board

    ; 检查胜负
    call check_win
    cmp al, 0
    je check_draw
    ; 显示胜利
    lea dx, win_msg
    mov ah, 9
    int 21h
    mov dl, al
    add dl, '0'
    mov ah, 2
    int 21h
    lea dx, win_msg2
    mov ah, 9
    int 21h
    jmp game_end

invalid_input:
    lea dx, invalid_msg
    mov ah, 9
    int 21h
    jmp game_loop

check_draw:
    lea si, board
    mov cx, 9
    mov dx, 0          ; dx = 空格数量

cd_loop:
    cmp byte ptr [si], 0
    jnz cd_not_empty
    inc dx
cd_not_empty:
    inc si
    loop cd_loop

    cmp dx, 0
    je draw            ; 平局：没有空格

    ; 切换玩家
    inc player
    cmp player, 3
    jne game_loop
    mov player, 1
    jmp game_loop


    ; 切换玩家
    inc player
    cmp player, 3
    ja reset_player
    jmp game_loop

reset_player:
    mov player, 1
    jmp game_loop

draw:
    lea dx, draw_msg
    mov ah, 9
    int 21h
    jmp game_end


game_end:
    mov ax, 4C00h
    int 21h

; 显示棋盘 (3x3)
display_board proc
     ; 先打印换行，否则会和输入值在同一行
    lea dx, newline_msg
    mov ah, 9
    int 21h

    lea si, board
    mov cx, 9
    mov di, 0
display_row:
    mov al, [si]
    cmp al, 0
    jz empty_cell
    cmp al, 1
    jz player1
    cmp al, 2
    jz player2
    jmp display_cell

empty_cell:
    mov al, ' '
    jmp display_cell

player1:
    mov al, 'X'
    jmp display_cell

player2:
    mov al, 'O'

display_cell:
    mov dl, al
    mov ah, 2
    int 21h

    ; 每3个格子换行
    inc di
    cmp di, 3
    jz newline
    jmp continue_row

newline:
    lea dx, newline_msg
    mov ah, 9
    int 21h
    mov di, 0

continue_row:
    inc si
    loop display_row
    ret
display_board endp

; 检查胜负 (返回: 0=无, 1=X, 2=O)
check_win proc
    ; 检查行
    lea si, board
    mov cx, 3
check_row:
    mov al, [si]
    cmp al, 0
    jz next_row
    cmp byte ptr [si+1], al
    jnz next_row
    cmp byte ptr [si+2], al
    jnz next_row
    mov al, [si]
    ret
next_row:
    add si, 3
    loop check_row

    ; 检查列
    mov cx, 3
    mov si, 0
check_col:
    mov al, [board+si]
    cmp al, 0
    jz next_col
    cmp byte ptr [board+si+3], al
    jnz next_col
    cmp byte ptr [board+si+6], al
    jnz next_col
    mov al, [board+si]
    ret
next_col:
    inc si
    loop check_col

    ; 检查对角线 (左上→右下)
    mov al, [board]
    cmp al, 0
    jz check_diag2
    cmp byte ptr [board+4], al
    jnz check_diag2
    cmp byte ptr [board+8], al
    jnz check_diag2
    mov al, [board]
    ret

check_diag2:
    ; 检查对角线 (右上→左下)
    mov al, [board+2]
    cmp al, 0
    jz no_win
    cmp byte ptr [board+4], al
    jnz no_win
    cmp byte ptr [board+6], al
    jnz no_win
    mov al, [board+2]
    ret

no_win:
    xor al, al
    ret
check_win endp

end start