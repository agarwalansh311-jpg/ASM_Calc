# The code is a calculator written solely in linux x86-64 assembly.
# image
![alt text](<Screenshot 2026-12-29 221547.png>)
# how to use
Use linux_VM_installer.bat for the first time running the code to install wsl, then after it is installed follow the Restart command given by the terminal. Once you have wsl, run run_calc.bat to run the code and compile.bat if you make any changes to the code. Ignore this if you have the linux OS or wsl installed these steps are only for windows.
# how it works
It first asks for an operator, then for the 2 numbers and stores all the numbers and the operator in input buffers in RAM, it compares the operator against +, -, *, and /, turns the string input for the numbers into integers using a loop, stores it into registers (r14 and r15), performs the corresponding calculation and prints the answer by turning the number back into a string.
# error codes
The exit codes are 0 for a success, 1 for an invalid operator error, and 255 for a division by 0 error. In the case of a non-zero error code, ignore the answer.
# functions
The functions are _error for an error, _exit to end the code, _add, _minus, _multiply, and _divide for the 4 operators it currently accepts, _start for, well, the start of the code, _input1_to_number and _input2_to_number for converting the ascii input from stdin to an integer for math, and lastly _number_to_string to turn the integer back into ascii for stdout.
# keep in mind while using
The code does not currently accept decimal values and may crash the program or lead to undefined behavior. Also a number cannot be over 9 digits (8 for a negative number) and for the calculate again loop any answer that does not start with 'y' or 'Y' is considered to be no.
# AI usage
Slight usage in help installing and using WSL.