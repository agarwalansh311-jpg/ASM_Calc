section .data
  opprompt db "Enter operator: "
  opbuf equ $-opprompt
  n1prompt db "Enter first number: "
  n1buf equ $-n1prompt
  n2prompt db "Enter second number: "
  n2buf equ $-n2prompt
  err db "Error, invalid input"
  errbuf equ $-err
section .bss
  opinput resb 10
  n1input resb 10
  n2input resb 10
  result resb 30
section .text
  global _start
_print:
  mov rax, 1
  mov rdi, 1
  syscall
  ret
_read:
  mov rax, 0
  mov rdi, 0
  syscall 
  sub rax, 1
  mov r11, 0
  mov r15, 0
  ret
_start:
  mov rsi, opprompt ;output to be written
  mov rdx, opbuf ;length of output
  call _print

  mov rsi, opinput ;input buffer
  mov rdx, 3 ;max length of input
  call _read

  mov rsi, n1prompt
  mov rdx, n1buf
  call _print

  mov rsi, n1input
  mov rdx, 10
  call _read
  call _input1_to_number
  mov r14, r15

  mov rsi, n2prompt
  mov rdx, n2buf
  call _print
  
  mov rsi, n2input
  mov rdx, 10
  call _read
  call _input2_to_number

  cmp byte [opinput], '+'
  je _add
  cmp byte [opinput], '-'
  je _minus
  cmp byte [opinput], '*'
  je _multiply
  cmp byte [opinput], '/'
  je _divide
  mov r8, 1
  jne _exit
_done_calc:
  call _number_to_string
  mov rsi, result
  mov rdx, r11
  call _print

  jmp _exit


_input1_to_number:
  mov r8, 1
  cmp byte [n1input], '-'
  je .negate
  jmp .check1
.check1:
  cmp byte [n1input+r11], 13
  je .done
  cmp byte [n1input+r11], 10
  je .done
  imul r15, 10
  movzx rcx, byte [n1input+r11]
  sub rcx, '0'
  add r15, rcx
  add r11, 1
  jmp .check1
.done:
  imul r15, r8
  ret
.negate:
  add r11, 1
  mov r8, -1
  jmp .check1
_input2_to_number:
  mov r8, 1
  cmp byte [n2input], '-'
  je .negate
  jmp .check2
.check2:
  cmp byte [n2input+r11], 13
  je .done
  cmp byte [n2input+r11], 10
  je .done
  imul r15, 10
  movzx rcx, byte [n2input+r11]
  sub rcx, '0'
  add r15, rcx
  add r11, 1
  jmp .check2
.done:
  imul r15, r8
  ret
.negate:
  add r11, 1
  mov r8, -1
  jmp .check2


_number_to_string:
  mov r13, r14
  mov r11, 0
  mov rcx, 0
  cmp r13, 0
  jl .negate
  jmp .push_digits
.negate:
  mov byte [result], '-'
  add r11, 1
  imul r13, -1
.push_digits:
  mov rax, r13
  cqo
  mov rbx, 10
  idiv rbx
  cmp rax, 0
  je .pop_digits
  push rdx
  mov r13, rax
  add rcx, 1
  jmp .push_digits
.pop_digits:
  add rdx, '0'
  mov byte [result+r11], dl
  cmp rcx, 0
  je .done
  add r11, 1
  sub rcx, 1
  pop rdx
  jmp .pop_digits
.done:
  add r11, 1
  mov byte [result+r11], 10
  add r11, 1
  ret
_add:
  mov r8, 0
  add r14, r15
  jmp _done_calc
_minus:
  mov r8, 0
  sub r14, r15
  jmp _done_calc
_multiply:
  mov r8, 0
  imul r14, r15
  jmp _done_calc
_divide:
  mov r8, 0
  cmp r15, 0
  je _error
  mov rax, r14
  cqo
  idiv r15
  mov r14, rax
  jmp _done_calc


_error:
  mov r8, -1
_exit:
  mov rax, 60 ;syscall code 60 is exit
  mov rdi, r8 ;return error code
  syscall