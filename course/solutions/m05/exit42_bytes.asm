; exit42_bytes.asm: a program written as raw machine-code bytes, no mnemonics.
; NASM only packages the bytes into an ELF file; every instruction is typed by hand.
;
;   nasm -f elf64 exit42_bytes.asm -o e.o && ld e.o -o e && ./e; echo $?    # 42
;   objdump -d -M intel e      # see the CPU's reading of your bytes

global _start
section .text
_start:
    db 0xBF, 0x2A, 0x00, 0x00, 0x00   ; mov edi, 42   (BF = "mov edi, imm32"; 42 = 0x2A, little-endian)
    db 0xB8, 0x3C, 0x00, 0x00, 0x00   ; mov eax, 60   (B8 = "mov eax, imm32"; 60 = exit)
    db 0x0F, 0x05                     ; syscall

section .note.GNU-stack noalloc noexec nowrite progbits
