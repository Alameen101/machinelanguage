# Module 5: x86-64 assembly on a real computer

**Level:** Intermediate · **Full-time:** weeks 8–10 (about 105 h) · **Part-time:** about 10 weeks

## Goals

By the end of this module you can:

- Write x86-64 programs and functions in NASM that follow the System V calling convention
- Make Linux system calls directly, with no C library
- Step through any program one instruction at a time in GDB and inspect registers, flags and memory
- Decode x86-64 machine code by hand: prefixes, REX, opcode, ModRM, SIB, displacement, immediate
- Write a working program as raw bytes

> **Apple Silicon Mac?** Your CPU runs ARM64, not x86-64. You have three options: do this module in a Linux x86-64 virtual machine or cloud machine; use [Compiler Explorer](https://godbolt.org) for reading; or take this module's ideas to ARM64 assembly (the concepts map one-to-one, and the encoding is fixed-width like RISC-V). **Windows:** use WSL. Native Windows uses a different calling convention.

---

## Lessons

### 5.1 Registers

Sixteen 64-bit general-purpose registers: `rax rbx rcx rdx rsi rdi rbp rsp r8`–`r15`. Each has smaller views of its low bits:

```
rax (64 bits)
          eax (low 32)
                ax (low 16)
                ah | al (8 + 8)
```

**Important:** writing a 32-bit register (`mov eax, 5`) **zeroes** the top 32 bits of `rax`. Writing `ax` or `al` doesn't touch the rest. Also: `rip` is the instruction pointer (x86's PC), and `rflags` holds the status flags: **ZF** (zero), **SF** (sign), **CF** (carry, for unsigned overflow) and **OF** (overflow, for signed overflow).

### 5.2 Flags and conditional jumps

Unlike RISC-V, x86 compares by setting flags and then branching on them:

```asm
cmp  eax, ebx       ; computes eax - ebx, sets flags, throws the result away
jl   less          ; signed:   jl jle jg jge
jb   below         ; unsigned: jb jbe ja jae
je   equal         ; je / jz are the same instruction
```

Choosing `jl` instead of `jb` is how *you* decide whether the bits are signed (lesson 1.3 again). `cmovCC` moves conditionally without branching, and `setCC` writes 0 or 1 into a byte register.

### 5.3 Addressing modes

x86 lets most instructions read or write memory directly, with a rich address form:

```
[base + index*scale + displacement]      scale = 1, 2, 4 or 8
mov eax, [rdi + rsi*4 + 8]                ; eax = a[i + 2] when rdi = a, rsi = i, ints are 4 bytes
lea rax, [rdi + rsi*4 + 8]                ; same address arithmetic, but no memory access: rax = the address
```

`lea` is often used just for fast arithmetic: `lea eax, [rdi + rsi]` adds two registers into a third.

### 5.4 Calling convention (System V AMD64: Linux, macOS, BSD)

| | |
|---|---|
| Integer arguments | `rdi, rsi, rdx, rcx, r8, r9`, then the stack |
| Return value | `rax` (and `rdx` for 128-bit) |
| Callee-saved (restore before returning) | `rbx, rbp, r12–r15, rsp` |
| Caller-saved (any call may change them) | `rax, rcx, rdx, rsi, rdi, r8–r11` |
| Stack | grows down; `rsp` must be 16-byte aligned at each `call` instruction; `call` pushes the 8-byte return address |

### 5.5 Linux system calls

Put the call number in `rax` and the arguments in `rdi, rsi, rdx, r10, r8, r9`, then run `syscall`. The result comes back in `rax` (a negative value means an error). `syscall` overwrites `rcx` and `r11`. Common numbers: 0 = read, 1 = write, 60 = exit. The full list is in the Linux kernel's syscall table, or `man 2 syscalls`.

### 5.6 How x86-64 instructions are encoded

x86 instructions are 1–15 bytes long, built from optional parts in this order:

```
[prefixes] [REX] opcode (1–3 bytes) [ModRM] [SIB] [displacement] [immediate]
```

- **REX** (`0x40`–`0x4F`): needed for 64-bit operand size (`REX.W` = `0x48`) and for registers r8–r15.
- **ModRM** byte = `mod(2 bits) reg(3) rm(3)`: `mod = 11` means `rm` is a register; other values mean memory, with 0, 1 or 4 bytes of displacement.
- **SIB** byte = `scale(2) index(3) base(3)`, used when `rm = 100`.
- Register numbers: `rax=0 rcx=1 rdx=2 rbx=3 rsp=4 rbp=5 rsi=6 rdi=7`.

Worked examples (checked with NASM):

| Bytes | Instruction | Why |
|---|---|---|
| `01 D8` | `add eax, ebx` | opcode `01` = ADD r/m32, r32 · ModRM `D8` = `11 011 000`: register mode, reg = ebx (3), rm = eax (0) |
| `48 01 D8` | `add rax, rbx` | the same, plus REX.W for 64-bit |
| `8B 44 B7 08` | `mov eax, [rdi+rsi*4+8]` | `8B` = MOV r32, r/m32 · ModRM `44` = `01 000 100`: 1-byte displacement, reg = eax, rm = SIB · SIB `B7` = `10 110 111`: scale 4, index rsi, base rdi · disp `08` |
| `B8 05 00 00 00` | `mov eax, 5` | `B8`+register number, then a 4-byte little-endian immediate |
| `EB FE` | `jmp $` | short jump, offset −2: jumps to itself (an infinite loop) |
| `C3` | `ret` | |
| `0F 05` | `syscall` | two-byte opcode |

### 5.7 GDB cheat sheet

```
gdb ./prog
starti                 stop before the first instruction
layout asm / layout regs   split-screen views (Ctrl-x a to leave)
stepi  (si)            run one instruction, entering calls
nexti  (ni)            run one instruction, stepping over calls
info registers         all registers; p $rax, p/x $rax, p $eflags
x/16xb $rsp            examine 16 bytes at rsp in hex
x/4i $rip              the next 4 instructions
break *0x401000        breakpoint at an address
disassemble            the current function
```

---

## Study

| Do | Time |
|---|---|
| [OpenSecurityTraining2: Architecture 1001, x86-64 Assembly](https://ost2.fyi) (free account). Do all of it, including the debugger exercises. **This is the core of the module** | 40 h |
| Build, run, `objdump` and `gdb`-step every file in [`../examples/`](../examples/) | 3 h |
| CS:APP chapter 3 (sections 3.1–3.7) if you have the book, or the CMU 15-213 lecture slides on "Machine-Level Programming I–III" from the [schedule page](https://www.cs.cmu.edu/~213/schedule.html) | 12 h |
| Intel® 64 and IA-32 Architectures Software Developer's Manual, Volume 2, chapter 2 ("Instruction Format"). Search the title on intel.com. Skim the rest; it's a reference, not reading | 4 h |
| [Compiler Explorer](https://godbolt.org): paste each of your C functions in and compare its assembly with yours | ongoing |

---

## Labs

**5.1–5.5:** write `sum_array`, `max_array` (use `cmovg`), `my_strlen`, a recursive `factorial` (save a callee-saved register) and `bubble_sort` in NASM. They're the same functions as Module 4, so compare the two instruction sets side by side.

Test them against the C harness:

```bash
nasm -f elf64 my_solutions.asm -o my.o && gcc -no-pie course/tests/harness.c my.o -o t && ./t
```

Solutions: [`solutions/m05/exercises.asm`](solutions/m05/exercises.asm)

**5.6** Write `print_number.asm`: print a number in decimal using only `div` and the `write` syscall. Solution: [`print_number.asm`](solutions/m05/print_number.asm)

**5.7 Decode by hand**, then check with `ndisasm -b 64` or `objdump`: `48 01 D8`, `8B 07`, `53`, `E8 00 00 00 00`, `90`.

**5.8 GDB flag lab.** In GDB, step through `mov al, 0x7F` / `add al, 1`, then `mov al, 0xFF` / `add al, 1`. After each `add`, record ZF, SF, CF and OF, and explain each one using lesson 1.3.

**5.9 Calling-convention bug.** Delete `push rbx`/`pop rbx` from your factorial and keep using `rbx`. Does the harness still pass? Whatever happens, explain why this is a bug, and why bugs like it appear and disappear in bigger programs.

---

## Project

**A. Raw bytes.** Write a program that exits with code 42, using only `db` lines: no instruction names at all. Work out each byte from the tables in lesson 5.6. Confirm with `objdump` that the CPU reads your bytes the way you meant. Solution: [`exit42_bytes.asm`](solutions/m05/exit42_bytes.asm)

**B. A real tool.** Write `upper.asm`: read standard input in a loop, convert a–z to A–Z, write to standard output, and exit cleanly at end of input. It must work on input larger than its buffer:

```bash
cat big.txt | ./upper > out.txt
```

Solution: [`upper.asm`](solutions/m05/upper.asm)

**Stretch:** add a `-l` mode that lowercases instead. You'll need to read the command line, which Linux puts on the stack at `_start`: `[rsp]` = argc, `[rsp+8]` = argv[0], and so on.

---

## Quiz

1. After `mov rax, -1` then `mov eax, 1`, what is `rax`? And after `mov al, 1` instead?
2. Which jump would you use after `cmp` on two unsigned sizes, `jl` or `jb`? Why?
3. Name the six integer argument registers in order.
4. Why must `rsp` be 16-byte aligned at a `call`?
5. What does the `48` byte mean at the start of `48 01 D8`?
6. What's the difference between `mov rax, [rdi+8]` and `lea rax, [rdi+8]`?
7. Why is x86 harder to disassemble than RISC-V?

<details>
<summary><strong>Answers</strong></summary>

**Labs**

- 5.7: `add rax, rbx` · `mov eax, [rdi]` · `push rbx` · `call` the next instruction (offset 0) · `nop`
- 5.8: `0x7F + 1` → `0x80`: ZF=0, SF=1, CF=0, OF=1 (127 + 1 overflows as signed). `0xFF + 1` → `0x00`: ZF=1, SF=0, CF=1, OF=0 (255 + 1 wraps as unsigned, but −1 + 1 = 0 is correct as signed)
- 5.9: `rbx` belongs to the caller. In the harness, `main` (compiled C) may keep a value in `rbx` across the call, and your function corrupts it. Whether that shows up depends on what the compiler happened to keep in `rbx`, which is why such bugs can appear and disappear when unrelated code changes

**Quiz**

1. `0x0000000000000001` (a 32-bit write zero-extends). With `mov al, 1`: `0xFFFFFFFFFFFFFF01`
2. `jb`: `jl` reads the values as signed, so a huge unsigned size would look negative
3. `rdi, rsi, rdx, rcx, r8, r9`
4. The ABI promises it, so functions (and SSE instructions that need aligned memory) can rely on it without checking
5. The REX prefix with W = 1: use 64-bit operands
6. `mov` loads the 8 bytes stored at `rdi+8`; `lea` puts the address `rdi+8` itself into `rax` and doesn't touch memory
7. Instructions vary from 1 to 15 bytes, so you have to know where one starts to decode the next. Starting in the wrong place gives plausible-looking garbage. RISC-V instructions are all 4 bytes and aligned

</details>

---

## Checkpoint

- [ ] All five functions pass the harness; `print_number` and `upper` work
- [ ] OST2 Architecture 1001 completed
- [ ] You can decode `8B 44 B7 08` by hand and explain every bit of the ModRM and SIB bytes
- [ ] You use GDB comfortably: you can find a bug by stepping instructions, not by guessing

**Next:** [Module 6: How C becomes machine code](module-06-c-to-machine-code.md)
