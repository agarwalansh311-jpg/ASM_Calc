section .data
  opprompt db "Enter operator: "
  opbuf equ $-opprompt
  n1prompt db "Enter first number: "
  n1buf equ $-n1prompt
  n2prompt db "Enter second number: "
  n2buf equ $-n2prompt
  loopprompt db "Calculate again?(y/n):"
  loopbuf equ $-loopprompt
  err db "Error, invalid input"
  errbuf equ $-err ;strings for prompting input
section .bss
  opinput resb 10
  n1input resb 10
  n2input resb 10 ;input buffers
  result resb 30 ;output buffer (final answer)
section .text
  global _start
_print:
  mov rax, 1 ;sys_write
  mov rdi, 1 ;stdout
  syscall ;call linux for syscall 1
  ret ;go back
_read:
  mov rax, 0 ;sys_read
  mov rdi, 0 ;stdin
  syscall  ;call the sys_read command
  sub rax, 1 ;subtract the newline char
  ret ;go back
_start:
  mov rsi, opprompt ;output to be written
  mov rdx, opbuf ;length of output
  call _print ;ask for operator

  mov rsi, opinput ;input buffer
  mov rdx, 10 ;max length of input
  call _read

  mov rsi, n1prompt 
  mov rdx, n1buf ;ask for first number
  call _print

  mov rsi, n1input
  mov rdx, 10 ;check for input
  call _read
  call _input1_to_number ;convert to integer
  mov r14, r15 ;move into r14 (r14 for first number, r15 for second)

  mov rsi, n2prompt
  mov rdx, n2buf
  call _print
  
  mov rsi, n2input
  mov rdx, 10
  call _read
  call _input2_to_number ;repeat for second number

  mov r8, 1 ;error code for no matching operator
  cmp byte [opinput], '+'
  je _add ;add if + sign
  cmp byte [opinput], '-'
  je _minus ;subtract if - sign
  cmp byte [opinput], '*'
  je _multiply ;multiply if * sign
  cmp byte [opinput], '/'
  je _divide ;divide (integer division) if / sign
  jne _exit ;if it couldnt find a operator, exit the loop with code 1

_done_calc: ;jumping point for the operation loops
  call _number_to_string ;turn number back into a string
  mov rsi, result
  mov rdx, r11 ;length of string
  call _print ;print out the number

  mov rsi, loopprompt
  mov rdx, loopbuf
  call _print
  mov rsi, opinput
  mov rdx, 10
  call _read ;prompt user for an input for calculating again

  cmp byte [opinput], 'y' ;if they say yes
  je _start ;return to the start
  cmp byte [opinput], 'Y' ;check capital y too
  je _start
  mov r8, 0 ;if they didnt say yes, go back to default error code
  jne _exit ;end


_input1_to_number: ;string to integer conversion
  mov r11, 0
  mov r15, 0 ;reset registers
  mov r8, 1 ;default positive
  cmp byte [n1input], '-' ;check for minus sign
  je .negate
  jmp .check1 ;start looping through the numbers
.check1:
  cmp byte [n1input+r11], 13 ;check for /r char
  je .done
  cmp byte [n1input+r11], 10 ;check for /n char
  je .done ;if its one of those stop
  imul r15, 10 ;multiply existing digits by 10 for base 10
  movzx rcx, byte [n1input+r11] ;mov the next number
  sub rcx, '0' ;convert ascii digit to actual digit
  add r15, rcx ;add it
  add r11, 1 ;move to next index
  jmp .check1 ;repeat
.done:
  imul r15, r8 ;multipies by 1 if the number is positive and -1 if its negative
  ret
.negate: ;function for minus sign
  add r11, 1 ;skip the negative sign
  mov r8, -1 ;make value negative
  jmp .check1 ;go to the loop
_input2_to_number: ;same loop but for second input
  mov r11, 0
  mov r15, 0 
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


_number_to_string: ;converting the answer back into a string
  mov r13, r14
  mov r11, 0
  mov rcx, 0 ;reset registers
  cmp r13, 0 ;check if negative
  jl .negate 
  jmp .push_digits ;loop
.negate:
  mov byte [result], '-' ;add a negative sign
  add r11, 1 ;increment length
  imul r13, -1 ;make it the absolute value so it doesnt show with two's complement
.push_digits:
  mov rax, r13 ;mov to correct register
  cqo ;extend to 128 bit (required for division)
  mov rbx, 10 ;base 10
  idiv rbx ;divide by 10
  cmp rax, 0 ;check if anything's left
  je .pop_digits ;if there's nothing go to next step
  push rdx ;move the remainder into stack memory
  mov r13, rax ;move the rest back
  add rcx, 1 ;increment counter for retrieving the numbers
  jmp .push_digits ;repeat
.pop_digits:
  add rdx, '0' ;turn raw number into ascii
  mov byte [result+r11], dl ;move the number into the result buffer
  cmp rcx, 0 ;check if any numbers left
  je .done ;if no more finish
  add r11, 1 ;add to length counter
  sub rcx, 1 ;subtract from 'amount of digits left' counter
  pop rdx ;get the number that was last put in the stack into rdx
  jmp .pop_digits ;repeat
.done:
  add r11, 1 ;add space for the final number (add r11, 1 is before pop rdx)
  mov byte [result+r11], 10 ;add /n
  add r11, 1 ;add space for /n
  ret
_add:
  add r14, r15 ;add the two numbers
  jmp _done_calc
_minus:
  sub r14, r15 ;subtract them
  jmp _done_calc
_multiply:
  imul r14, r15 ;multiply them
  jmp _done_calc
_divide:
  cmp r15, 0 ;check for division by 0
  je _error ;if the divisor is zero show an error
  mov rax, r14 ;move into correct register
  cqo ;extend to 128 bit (needed for division)
  idiv r15 ;divide by second number
  mov r14, rax ;move answer back
  jmp _done_calc


_error:
  mov r8, -1 ;-1 (255) is error code here for division by 0
_exit:
  mov rax, 60 ;syscall code 60 is exit
  mov rdi, r8 ;return error code
  syscall