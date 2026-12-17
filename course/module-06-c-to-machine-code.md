# Module 6: How C becomes machine code

**Level:** Intermediate → Advanced · **Full-time:** weeks 11–12 (about 70 h) · **Part-time:** about 7 weeks

## Goals

By the end of this module you can:

- Name every stage from `.c` file to running process, and inspect the output of each
- Read compiler output at `-O0` and `-O2` and explain what the optimizer did
- Recognise how C constructs (locals, pointers, arrays, structs, loops, `switch`, calls) look in machine code
- Explain object files, symbols, relocations, static and dynamic linking, and the loader
- Defuse the CS:APP Bomb Lab using only the binary

---

## Lessons

### 6.1 The pipeline

```
hello.c  --preprocess-->  hello.i  --compile-->  hello.s  --assemble-->  hello.o  --link-->  hello  --load-->  process
         gcc -E                    gcc -S                  gcc -c                  gcc / ld          the kernel + ld.so
```

Try each stage yourself. Every file in between is something you can read:

```bash
gcc -E hello.c | tail
```

```bash
gcc -S -O1 -masm=intel hello.c && cat hello.s
```

```bash
gcc -c hello.c && objdump -d -M intel hello.o
```

### 6.2 What the optimizer does

The examples below are **real output** from GCC 13 on x86-64 (`objdump -d -M intel`). Yours may differ slightly between compiler versions, which is a lesson in itself.

`int sq(int n) { return n * n; }`

At `-O0`, every variable lives in memory on the stack, so it's easy to debug but slow:

```asm
push rbp
mov  rbp, rsp
mov  DWORD PTR [rbp-0x4], edi     ; store n in a stack slot
mov  eax, DWORD PTR [rbp-0x4]     ; load it straight back
imul eax, eax
pop  rbp
ret
```

At `-O2`, values stay in registers:

```asm
imul edi, edi
mov  eax, edi
ret
```

The optimizer can also change *how* something is computed. This `switch` returns 11, 22, 33, 44, 55 or 66 for k = 0…5:

```c
switch (k) { case 0: return 11; case 1: return 22; /* … */ case 5: return 66; default: return -1; }
```

GCC noticed the pattern 11 × (k + 1) and removed the `switch` completely:

```asm
mov  eax, 0xffffffff        ; assume -1
cmp  edi, 5
ja   done                   ; k > 5 (unsigned, so negative k also counts as > 5)
add  edi, 1                 ; k + 1
lea  eax, [rdi+rdi*4]       ; 5(k+1)
lea  eax, [rdi+rax*2]       ; (k+1) + 2·5(k+1) = 11(k+1)
done: ret
```

When the cases call different functions, GCC builds a **jump table** instead: an array of addresses in `.rodata`, indexed by the case number.

```asm
cmp    edi, 4
ja     default
lea    rdx, [rip+table]
movsxd rax, DWORD PTR [rdx+rdi*4]   ; load the table entry for this case
add    rax, rdx
jmp    rax                          ; an indirect jump
```

Recognising jump tables is a core reverse-engineering skill (Module 7).

### 6.3 Data layout

Structs are laid out in order, with padding so each field is aligned to its size:

```c
struct point { char tag; int x; long y; };   // tag @0, (3 bytes padding), x @4, y @8, size 16
long get_y(struct point *p) { return p->y; }
```

```asm
mov rax, QWORD PTR [rdi+0x8]   ; the 8 is offsetof(struct point, y)
ret
```

Arrays are consecutive elements: `a[i]` is `[a + i*sizeof(element)]`, which fits x86's `[base + index*scale]` exactly. A pointer is just an address in a 64-bit register. Globals live in `.data` (initialised), `.bss` (zero-initialised) or `.rodata` (constants and string literals).

### 6.4 Object files, symbols and relocations

A `.o` file is an **ELF** file with sections (`.text`, `.data`, `.bss`, `.rodata`, …), a **symbol table**, and **relocations**: notes saying "put the address of X here once you know it".

```c
extern int counter;
int bump(void) { return ++counter; }
```

```text
$ nm o2.o
                 U counter        ← U = used here but defined elsewhere
0000000000000090 T bump           ← T = defined in .text

$ objdump -d o2.o
  90: mov eax, DWORD PTR [rip+0x0]    ← 0 is a placeholder
$ objdump -r o2.o
  0000000000000092 R_X86_64_PC32  counter-0x4
```

The relocation says: at byte offset `0x92` (inside that `mov`), write the distance from the instruction to `counter`. The **linker** fills in every such placeholder once it has decided where everything goes.

### 6.5 Linking and loading

- **Static linking** copies library code into your executable.
- **Dynamic linking** leaves the library separate (`libc.so.6`). Calls go through the **PLT**, a table of small jump stubs, and data addresses through the **GOT**, a table of pointers. The dynamic loader `ld.so` fills these in at run time.
- **Loading:** the kernel maps the ELF's segments into memory, sets up the stack (argc, argv, environment), and jumps to `_start`. In a C program, `_start` calls `__libc_start_main`, which calls `main`.
- **PIE and ASLR:** modern executables are position-independent, and the system loads them at a random address each run. This is why code uses `rip`-relative addressing everywhere.

These tools show each part:

- `readelf -h -l -S`: the ELF header, segments and sections
- `ldd`: which shared libraries a program needs
- `strace ./prog`: every system call a program makes
- `cat /proc/<pid>/maps`: a running process's memory layout

---

## Study

| Do | Time |
|---|---|
| CS:APP **chapter 3** (rest of it: procedures, arrays, structs, buffer overflows) or the matching [15-213 lecture slides](https://www.cs.cmu.edu/~213/schedule.html) | 15 h |
| CS:APP **chapter 7** (Linking) or its 15-213 lecture | 8 h |
| [Compiler Explorer](https://godbolt.org): for every lab below, compare GCC and Clang, and `-O0`, `-O1`, `-O2` and `-O3` | ongoing |
| Read `man 5 elf` with `readelf` open beside it on a real binary | 3 h |

---

## Labs

**6.1** Run every stage of lesson 6.1 on [`../examples/add.c`](../examples/add.c). At `-O1`, why does `add()` contain `mov eax, 8` and no addition at all?

**6.2** Write `int sum_to(int n)` (sum 1…n with a `for` loop). Compare GCC `-O2` with Clang `-O2` on Compiler Explorer. One of them typically replaces the loop with a formula. Find the multiply and shift and work out the formula.

**6.3** Write a struct with fields `char a; double b; char c; int d;`. Predict each field's offset and the total size, then check with `offsetof` and `sizeof`, and in the assembly. Reorder the fields to make the struct as small as possible.

**6.4** Make two files: `main.c`, which calls `helper()`, and `helper.c`, which defines it. Compile both with `-c`. Use `nm` and `objdump -r` on `main.o` to find the relocation for `helper`. Link them, then find the final `call` in `objdump -d` and check its target.

**6.5** Run `strace ./a.out` on a hello-world C program and on [`../examples/hello.asm`](../examples/hello.asm). Count the system calls. Where do the C program's extra calls come from?

**6.6** Compile a hello-world with `-static` and without. Compare the file sizes (`ls -l`) and `ldd` output. Then find `puts` in each with `objdump -d`.

---

## Project: the Bomb Lab

Download the **self-study handout** of the Bomb Lab from the [CS:APP labs page](https://csapp.cs.cmu.edu/3e/labs.html). The "bomb" is a program with six phases. Each phase reads a line, and the wrong input "explodes" it. You get only the executable, so you must work out each answer by reading its machine code in GDB and `objdump`.

- Set a breakpoint on `explode_bomb` first, so mistakes cost nothing.
- Keep notes for each phase: what the code does, in C-like pseudocode, and how you worked it out.
- The phases use exactly this module's topics: comparisons, loops, arrays, a `switch` jump table, recursion and linked structures.

**Stretch:** do the [CS:APP Data Lab](https://csapp.cs.cmu.edu/3e/labs.html) (bit-manipulation puzzles). It's excellent practice for lesson 1.3.

---

## Quiz

1. What does each of `gcc -E`, `-S` and `-c` produce?
2. Why is `-O0` code full of loads and stores to `[rbp-…]`?
3. What is a relocation, and who resolves it?
4. What is a jump table, and when does a compiler use one?
5. What's the difference between the PLT and the GOT?
6. `struct { char c; long l; }`: what are its size and alignment, and why?
7. What runs before `main`?

<details>
<summary><strong>Answers</strong></summary>

**Labs**

- 6.1: The compiler worked out 5 + 3 while compiling ("constant folding")
- 6.2: Clang typically turns it into n(n+1)/2, computed in a way that avoids overflow in the intermediate value. GCC 13 keeps a loop, unrolled by 2
- 6.3: a@0, b@8, c@16, d@20, size 24. Reordered as b, d, a, c: size 16

**Quiz**

1. Preprocessed C; assembly text; an object file
2. At `-O0`, each variable gets its own stack slot and every statement reloads it, so a debugger can always find and change it
3. A note in an object file saying "patch this location with the address of symbol X". The linker resolves it, or the dynamic loader for shared libraries
4. An array of code addresses indexed by a value, followed by an indirect jump. Compilers use one for `switch` statements with many fairly dense cases
5. The PLT holds small code stubs that calls go through; the GOT holds the actual addresses, which the dynamic loader fills in
6. Size 16, alignment 8: `l` must start at a multiple of 8, so 7 bytes of padding follow `c`
7. `_start` (from the C runtime), which sets up the environment and calls `__libc_start_main`. That runs the initialisers (constructors) and then calls `main`

</details>

---

## Checkpoint

- [ ] Bomb Lab: all six phases defused, with notes
- [ ] Given a short function's `-O2` assembly, you can write equivalent C
- [ ] You can explain what `R_X86_64_PC32 counter-0x4` means

**Next:** [Module 7: Reverse engineering and security](module-07-reverse-engineering.md)
