; add.asm: the "5 + 3" program from the explainer, as a real Linux x86-64 program.
; The answer (8) is returned as the program's exit code.
;
; Build and run (Linux or WSL):
;   nasm -f elf64 add.asm -o add.o
;   ld add.o -o add
;   ./add ; echo $?          # prints 8
;
; See the machine code bytes:
;   objdump -d -M intel add

global _start
section .text
_start:
    mov  eax, 5        ; A = 5
    add  eax, 3        ; A = A + 3
    mov  edi, eax      ; exit code = A
    mov  eax, 60       ; 60 = Linux "exit" system call number
    syscall            ; ask the operating system to end the program
