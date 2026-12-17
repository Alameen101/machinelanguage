; Module 5 solutions: x86-64, NASM syntax, System V ABI (Linux / WSL).
; Arguments arrive in rdi, rsi, rdx, rcx, r8, r9; the result goes in rax (eax for int).
; Build:  nasm -f elf64 exercises.asm -o exercises.o

default rel
section .text

; int sum_array(const int *a, int n)
global sum_array
sum_array:
    xor  eax, eax               ; total = 0
    test esi, esi
    jle  .done
.loop:
    add  eax, [rdi]             ; total += *a
    add  rdi, 4                 ; a++
    dec  esi                    ; n--
    jnz  .loop
.done:
    ret

; int max_array(const int *a, int n)   (n >= 1)
global max_array
max_array:
    mov  eax, [rdi]             ; best = a[0]
.loop:
    dec  esi
    jz   .done
    add  rdi, 4
    mov  ecx, [rdi]
    cmp  ecx, eax
    cmovg eax, ecx              ; conditional move: no branch needed
    jmp  .loop
.done:
    ret

; long my_strlen(const char *s)
global my_strlen
my_strlen:
    mov  rax, rdi
.loop:
    cmp  byte [rax], 0
    je   .done
    inc  rax
    jmp  .loop
.done:
    sub  rax, rdi
    ret

; long factorial(long n)   recursive, with a proper stack frame
global factorial
factorial:
    cmp  rdi, 1
    jg   .recurse
    mov  eax, 1
    ret
.recurse:
    push rbx                    ; rbx is callee-saved: we must restore it
    mov  rbx, rdi               ; keep n across the call
    dec  rdi
    call factorial              ; rax = factorial(n - 1)
    imul rax, rbx               ; rax *= n
    pop  rbx
    ret

; void bubble_sort(int *a, int n)
global bubble_sort
bubble_sort:
    dec  esi                    ; passes = n - 1
.pass:
    jle  .done                  ; flags from dec above / below
    mov  rcx, rdi               ; p = a
    mov  edx, esi               ; comparisons this pass
.cmp:
    mov  r8d, [rcx]
    mov  r9d, [rcx + 4]
    cmp  r8d, r9d
    jle  .next
    mov  [rcx], r9d             ; swap
    mov  [rcx + 4], r8d
.next:
    add  rcx, 4
    dec  edx
    jnz  .cmp
    dec  esi
    jmp  .pass
.done:
    ret

; Tell the linker this code does not need an executable stack (a security default).
section .note.GNU-stack noalloc noexec nowrite progbits
