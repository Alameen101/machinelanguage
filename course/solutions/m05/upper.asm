; upper.asm: read standard input, convert a-z to A-Z, write to standard output.
; A complete, useful program using only Linux system calls.
;
;   nasm -f elf64 upper.asm -o upper.o && ld upper.o -o upper
;   echo "hello, machine" | ./upper        # HELLO, MACHINE

default rel
BUFSIZE equ 4096

section .bss
buf:    resb BUFSIZE

section .text
global _start
_start:
.read:
    xor  eax, eax               ; syscall 0 = read
    xor  edi, edi               ; fd 0 = stdin
    lea  rsi, [buf]
    mov  edx, BUFSIZE
    syscall                     ; rax = bytes read, 0 at end of input, < 0 on error
    test rax, rax
    jle  .exit
    mov  rdx, rax               ; keep the count for write

    xor  ecx, ecx               ; i = 0
.loop:
    mov  al, [buf + rcx]
    cmp  al, 'a'
    jb   .next
    cmp  al, 'z'
    ja   .next
    sub  al, 32                 ; 'a' (0x61) - 32 = 'A' (0x41)
    mov  [buf + rcx], al
.next:
    inc  rcx
    cmp  rcx, rdx
    jb   .loop

    mov  eax, 1                 ; syscall 1 = write
    mov  edi, 1                 ; fd 1 = stdout
    lea  rsi, [buf]             ; rdx still holds the count
    syscall
    jmp  .read

.exit:
    mov  eax, 60
    xor  edi, edi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
