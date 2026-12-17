# Module 4: RISC-V assembly

**Level:** Intermediate · **Full-time:** weeks 6–7 (about 70 h) · **Part-time:** about 7 weeks

## Goals

By the end of this module you can:

- Write RISC-V programs with loops, arrays, strings and functions
- Follow the RISC-V calling convention, including saving registers on the stack for recursion
- Encode and decode RV32I instructions by hand in all six formats
- Write a program that decodes RISC-V machine code

RISC-V is a real, open instruction set used in microcontrollers, phones and servers. It's small and regular, which makes it the best first "real" machine language before x86.

---

## Lessons

### 4.1 Registers

RISC-V has 32 integer registers, `x0`–`x31`, each 32 bits (RV32) or 64 bits (RV64). `x0` is wired to zero: reading it always gives 0, and writing to it does nothing. The **ABI names** say how each register is used by convention:

| Register | ABI name | Use | Saved by |
|---|---|---|---|
| x0 | zero | always 0 | — |
| x1 | ra | return address | caller |
| x2 | sp | stack pointer | callee |
| x5–7, x28–31 | t0–t6 | temporaries | caller (may be overwritten by any call) |
| x8–9, x18–27 | s0–s11 | saved values | callee (a function must restore them) |
| x10–17 | a0–a7 | arguments; a0–a1 also return values | caller |

### 4.2 Load/store architecture

Arithmetic works only on registers. Memory is accessed only by loads and stores:

```asm
lw   t1, 8(a0)      # t1 = the 4-byte word at address a0 + 8
add  t1, t1, t2     # registers only
sw   t1, 8(a0)      # store it back
```

`lb`/`lbu` load a byte (signed / unsigned), `lh`/`lhu` 2 bytes, `lw` 4 bytes, and `ld` 8 bytes on RV64.

### 4.3 Control flow

Branches compare two registers and jump: `beq`, `bne`, `blt`, `bge` (signed) and `bltu`, `bgeu` (unsigned). There are no flags like x86's. `jal` (jump and link) jumps and saves the return address in `ra`; `jalr` jumps to an address held in a register.

**Pseudo-instructions** are shorthands the assembler expands: `li t0, 5` → `addi t0, zero, 5`; `mv a0, t0` → `addi a0, t0, 0`; `j label` → `jal zero, label`; `ret` → `jalr zero, 0(ra)`; `beqz a0, L` → `beq a0, zero, L`.

### 4.4 Functions and the stack

A call: arguments go in `a0`…, then `call f` (a `jal ra, f`); the result comes back in `a0`. If a function calls another function, the inner `call` overwrites `ra`, so the outer function must **save `ra` on the stack** first:

```asm
factorial:
    li   t0, 1
    bgt  a0, t0, 1f        # n > 1? then recurse
    li   a0, 1
    ret
1:  addi sp, sp, -16       # make room (sp stays 16-byte aligned)
    sw   ra, 12(sp)        # save return address
    sw   a0, 8(sp)         # save n
    addi a0, a0, -1
    call factorial         # a0 = factorial(n-1)
    lw   t1, 8(sp)
    mul  a0, a0, t1        # needs the M extension (RV32IM)
    lw   ra, 12(sp)
    addi sp, sp, 16
    ret
```

The stack grows *down*: subtracting from `sp` allocates space.

### 4.5 Encoding: six formats, all 32 bits

Every instruction is 32 bits, and the lowest 7 bits are always the **opcode**. Register fields are always in the same place, which keeps the decoder hardware simple.

```
R-type  funct7[31:25] rs2[24:20] rs1[19:15] funct3[14:12] rd[11:7]  opcode[6:0]   add, sub, and…
I-type  imm[11:0]           rs1         funct3        rd        opcode        addi, lw, jalr
S-type  imm[11:5]     rs2   rs1         funct3        imm[4:0]  opcode        sw, sb
B-type  like S, with the immediate bits shuffled; offsets in multiples of 2           beq, bne…
U-type  imm[31:12]                                    rd        opcode        lui, auipc
J-type  imm[20|10:1|11|19:12] shuffled                rd        opcode        jal
```

Worked example: `add x1, x2, x3`

```
funct7   rs2   rs1   funct3 rd    opcode
0000000 00011 00010  000   00001 0110011   = 0x003100B3
```

You can check this yourself:

```bash
echo 'add x1, x2, x3' > t.s && riscv64-linux-gnu-as t.s -o t.o && riscv64-linux-gnu-objdump -d t.o
```

### 4.6 System calls

To print or exit, a program asks the environment with `ecall`, with the call number in `a7`. **RARS** uses its own numbers (1 = print integer, 4 = print string, 10 = exit). **Linux** uses different ones (64 = write, 93 = exit). Always check which environment you're in.

---

## Study

| Do | Time |
|---|---|
| Install [RARS](https://github.com/TheThirdOne/rars) (needs Java) and open [Ripes](https://ripes.me) in your browser. Run a hello-world in each | 3 h |
| The RISC-V ISA manual, volume I ("Unprivileged"), from [riscv.org](https://riscv.org/specifications/ratified/): the RV32I chapter. It's very readable for a spec | 8 h |
| Print a "RISC-V reference card" (search for that phrase; many universities publish one) and keep it beside you | — |
| Optional book: Patterson & Hennessy, *Computer Organization and Design: RISC-V Edition*, chapter 2 | 10 h |
| In Ripes, choose the 5-stage pipeline processor, run your factorial, and watch instructions flow through the stages. Keep this in mind for Module 8 | 3 h |

---

## Labs

Write each function in its own file, test it in RARS or Ripes, and then (if you installed the toolchain) with the course harness.

| Lab | Function | Practises |
|---|---|---|
| 4.1 | `int sum_array(int *a, int n)` | loops, `lw`, pointer arithmetic |
| 4.2 | `int max_array(int *a, int n)` | signed branches |
| 4.3 | `long my_strlen(const char *s)` | bytes, `lbu` |
| 4.4 | `long factorial(long n)`, recursive | the stack, saving `ra` |
| 4.5 | `void bubble_sort(int *a, int n)` | nested loops, stores |
| 4.6 | Hand-encode `sub x10, x11, x12`, `addi x2, x2, -16`, `sw x1, 12(x2)` | R, I and S formats |
| 4.7 | Hand-decode `0x00052303` and `0xfe029ae3` | I and B formats |

Solutions: [`solutions/m04/exercises.s`](solutions/m04/exercises.s) (RV64 for the Linux harness; see its header for RARS). Run all checks with:

```bash
bash course/tests/run_all.sh
```

To test only your own file on Linux/WSL with the toolchain:

```bash
riscv64-linux-gnu-gcc -static course/tests/harness.c my_solutions.s -o rv && qemu-riscv64 ./rv
```

---

## Project: a RISC-V disassembler

Write `rvdis.py` (or another language), which reads 32-bit words in hex and prints RV32I assembly for at least `add sub and or xor sll slt addi andi slli lw lbu sw beq bne blt bge lui auipc jal jalr ecall`.

- Test it against [`solutions/m04/decoder-tests.tsv`](solutions/m04/decoder-tests.tsv): 26 real encodings with the expected output, made with the GNU tools. Your output should match every line.
- The tricky part is the **B and J immediates**: the bits are shuffled and the offset is in multiples of 2. Get the sign extension right; several test vectors are negative.
- **Stretch:** read an actual ELF file's `.text` section (Python's built-in `struct` module is enough), and compare your output with `riscv64-linux-gnu-objdump -d -M no-aliases,numeric`.

Keep this decoder. It becomes the front half of the RISC-V emulator capstone in Module 9.

---

## Quiz

1. What does `x0` always contain, and why is that useful? Give two pseudo-instructions that rely on it.
2. Why must a non-leaf function save `ra`?
3. Which registers may a function overwrite without restoring them?
4. Why are the B-type immediate bits shuffled instead of stored in order?
5. What's the difference between `lb` and `lbu`?
6. `addi x2, x2, -16` encodes as `0xff010113`. Where does `-16` appear in those bits?

<details>
<summary><strong>Answers</strong></summary>

**Labs**

- 4.6: `0x40c58533` · `0xff010113` · `0x00112623`
- 4.7: `lw x6, 0(x10)` · `bne x5, x0, -12`

**Quiz**

1. 0. Without it you'd need extra instructions to get a zero. `li t0, 5` = `addi t0, zero, 5`; `mv` = `addi rd, rs, 0`; `j` = `jal zero, …` (the link is thrown away); `beqz` = `beq rs, zero, …`
2. Its own `call` overwrites `ra`, and without the saved copy it couldn't return to its caller
3. `t0`–`t6`, `a0`–`a7` and `ra` (caller-saved). `s0`–`s11` and `sp` must be restored
4. So that each immediate bit sits in the same position across the S, B, I, U and J formats. This makes the hardware simpler and faster, at the cost of harder hand-decoding
5. `lb` sign-extends the byte (`0xFF` → −1); `lbu` zero-extends it (`0xFF` → 255)
6. In the top 12 bits: `0xff0` = `1111 1111 0000` = −16 in 12-bit two's complement

</details>

---

## Checkpoint

- [ ] All five functions pass the harness (or work in RARS)
- [ ] Your disassembler matches all 26 test vectors
- [ ] You can explain from memory why factorial needs the stack

**Next:** [Module 5: x86-64 assembly on a real computer](module-05-x86-64.md)
