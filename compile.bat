wsl bash -c "nasm -f elf64 Calc.asm -o calc.o && ld calc.o -o calc"
run_calc.bat