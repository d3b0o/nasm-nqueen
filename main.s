
default rel
global _start

section .bss
  result resb 92*8+1 ; 92 is the total correct solutions for n=8
  frame resb (3*8+1)*8+30
  result_i resb 1;
  current resb 8
  n resb 1

section .text

_start:
jmp main

main:

call init

mov rdi, 0 ; start backtrack with row 0
call backtrack
call print_result
mov rdi, 0 ; exit code
call exit

backtrack:
push rbp
mov rbp, rsp
sub rsp, 16

mov [rbp-16], rdi ; ROW

cmp dil, 8
jne .col_iteration

.store_result:                              ; STORE CORRECT RESULT

xor rax, rax
mov al, byte[result_i]
imul rax, 8

mov rcx, 0

.store_result_loop:
mov bl, byte[current+rcx]
mov byte[result + rax + rcx], bl

cmp rcx, 8
je .store_result_loop_end
inc rcx
jmp .store_result_loop

.store_result_loop_end:
inc byte[result_i]
add rsp, 16
pop rbp
ret                                         ; ----------------------

.col_iteration:                             ; col Iteration "for col in range(n)"

mov [rbp - 8], 0  ; col

.col_loop:

                    ; Arguments for is_valid function
mov rdi, [rbp - 16] ; ROW rdi set with ROW value
mov rsi, [rbp - 8]  ; COL rsi set with COL value
call is_valid

cmp rax, 0        ; Check if is_valid return FALSE
je .col_continue_loop

xor rax, rax
mov rbx, [rbp-8]   ; COL
mov rax, [rbp-16]  ; ROW
mov byte[current+rax], bl ; Add the col into current because is correct

mov rdi, [rbp-16]
inc rdi             ; Next row
call backtrack      ; backtrack(row+1)


.col_continue_loop:
inc [rbp - 8]
mov al, byte[n] ; al = N
cmp al, [rbp - 8]
jne .col_loop

add rsp, 16
pop rbp
ret

is_valid:     ; RDI (ROW)  RSI (COL)
push rbp
mov rbp, rsp
sub rsp, 32

mov [rbp-8], rdi  ; ROW
mov [rbp-16], rsi ; COL

.current_iteration:

mov rcx, 0

.current_loop:

cmp rcx, [rbp-8]
je .valid


xor rdi, rdi
mov dil, byte[current+rcx]
mov [rbp-24], rcx ; x
mov [rbp-32], rdi ; y

mov rax, [rbp-8]          ; abs(x - row) == abs(y - col)
sub rax, [rbp-24]
cmp rax, 0
jge .done_x
neg rax

.done_x:

mov rbx, [rbp-16]
sub rbx, [rbp-32]
cmp rbx, 0
jge .done_y
neg rbx

.done_y:

cmp rax, rbx
je .not_valid             ; -----------------------------

mov rax, [rbp-8]
cmp rax, [rbp-24]  ; x == row
je .not_valid

mov rax, [rbp-16]
cmp rax, [rbp-32] ; y == col
je .not_valid

inc rcx
jmp .current_loop


.not_valid:

mov rax, 0
jmp .is_valid_done        ; return 0 (False)

.valid:                   ; return 0 (True)

mov rax, 1
jmp .is_valid_done



.is_valid_done:

add rsp, 32
pop rbp
ret


print_result:
push rbp
mov rbp, rsp
mov rsi, 0 ; rows
mov rax, 0 ; cols
mov rcx, 0 ; iterates frame
jmp .loop_cols ; start with board 0
dec byte [result_i]

.loop_result:
dec byte [result_i]
cmp byte [result_i], 0
js .loop_result_done
mov rsi, -1 ; rows
mov rax, 0 ; cols
mov rcx, 0 ; iterates frame

.loop_rows:
inc rsi
cmp rsi, 8
je .loop_rows_done
xor rax, rax ; reset col index

.loop_cols:
cmp rax, 8
je .loop_cols_done
xor rbx, rbx
mov bl, byte [result_i]
imul rbx, 8    ; go to the position of the current board
add rbx, rsi
cmp al, byte[result+rbx]
je .loop_cols_queen
jne .loop_cols_blank

.loop_cols_queen:
mov byte[frame+rcx+0], " "
mov byte[frame+rcx+1], "q"
mov byte[frame+rcx+2], " "
add rcx, 3
jmp .loop_cols_next

.loop_cols_blank:
mov byte[frame+rcx+0], " "
mov byte[frame+rcx+1], "*"
mov byte[frame+rcx+2], " "
add rcx, 3
jmp .loop_cols_next

.loop_cols_next:
inc rax
jmp .loop_cols

.loop_cols_done:
add rcx, 1
mov byte[frame+rcx], 0xa
add rcx, 1
jmp .loop_rows

.loop_rows_done:
inc rcx

mov byte[frame+rcx], 0xa
mov rax, 1
mov rdi, 1
lea rsi, frame
mov rdx, 230
syscall

jmp .loop_result


.loop_result_done:

pop rbp
ret


exit:
mov rax, 60
syscall

init:
push rbp
mov rbp, rsp

mov byte [n], 8
mov byte [result_i], 0

pop rbp
ret
