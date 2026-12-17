; hello.asm: print a line of text using only machine instructions and Linux system calls.
;
; Build and run (Linux or WSL):
;   nasm -f elf64 hello.asm -o hello.o
;   ld hello.o -o hello
;   ./hello
;
; Step through it one instruction at a time:
;   gdb ./hello
;   (gdb) starti
;   (gdb) layout asm      # shows the instructions
;   (gdb) stepi           # run one instruction
;   (gdb) info registers  # see what changed

global _start
section .data
msg:    db  "Hello from machine code!", 10   ; 10 = newline
len:    equ $ - msg

section .text
_start:
    mov  eax, 1        ; system call 1 = write
    mov  edi, 1        ; to file 1 = the screen (stdout)
    lea  rsi, [rel msg]; address of the text
    mov  edx, len      ; how many bytes
    syscall

    mov  eax, 60       ; system call 60 = exit
    xor  edi, edi      ; exit code 0
    syscall
