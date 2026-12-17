; print_number.asm: a complete program with no C library.
; Converts a number to decimal text by hand and prints it with the write system call.
;
;   nasm -f elf64 print_number.asm -o print_number.o && ld print_number.o -o print_number
;   ./print_number          # prints 1234567

default rel
section .bss
buf:    resb 32

section .text
global _start
_start:
    mov  rax, 1234567           ; the number to print
    lea  rsi, [buf + 31]        ; fill the buffer from the end
    mov  byte [rsi], 10         ; newline
    mov  rcx, 10
.digit:
    xor  edx, edx
    div  rcx                    ; rax = rax / 10, rdx = remainder
    add  dl, '0'                ; 0..9 -> '0'..'9'
    dec  rsi
    mov  [rsi], dl
    test rax, rax
    jnz  .digit

    lea  rdx, [buf + 32]
    sub  rdx, rsi               ; length = end - start
    mov  eax, 1                 ; write(
    mov  edi, 1                 ;   stdout,
    syscall                     ;   rsi, rdx)

    mov  eax, 60                ; exit(0)
    xor  edi, edi
    syscall
