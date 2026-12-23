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
  opinput resb 1
  n1input resb 1
  n2input resb 1
section .text
  global _start
_start:
  mov rax, 1 ;syscall code 1 is write
  mov rdi, 1 ;stdout
  mov rsi, opprompt ;output to be written
  mov rdx, opbuf ;length of output
  syscall

  mov rax, 0 ;syscall code 0 is read
  mov rdi, 0 ;stdin
  mov rsi, opinput ;input buffer
  mov rdx, 1 ;max length of input
  syscall

  cmp byte [opinput], '+'
  je _add
  mov r8, -1
  jmp _exit
_add:
  jmp _exit
_exit:
  mov rax, 60 ;syscall code 60 is exit
  mov rdi, r8 ;return value as answer
  syscall