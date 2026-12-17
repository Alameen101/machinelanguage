# Module 3: Machine language and your first assembler

**Level:** Beginner → Intermediate · **Full-time:** weeks 4–5 (about 70 h) · **Part-time:** about 7 weeks

## Goals

By the end of this module you can:

- Read and write Hack machine language (Nand2Tetris's 16-bit computer) in binary and in assembly
- Explain how a CPU's design decides its instruction format
- Build a complete computer (CPU + memory) from the chips you made in Module 2
- Write a **two-pass assembler** with labels, for Hack and for the toy CPU

---

## Lessons

### 3.1 An instruction set is a contract

The **instruction set architecture (ISA)** is the agreement between hardware and software: which bit patterns mean which operations. Software only needs to know the ISA; the hardware can be built in many ways as long as it keeps that agreement. That's how Intel and AMD build very different chips that run the same programs.

### 3.2 Hack's two instruction types

Hack instructions are 16 bits. Hack has two registers, **A** and **D**, and **M** means "the memory word at address A".

**A-instruction:** `0vvv vvvv vvvv vvvv` puts a 15-bit number into A. In assembly: `@value`.

```
@2        0000 0000 0000 0010
```

**C-instruction:** `111a cccc ccdd djjj` computes something, optionally stores it, and optionally jumps.

| Field | Meaning |
|---|---|
| `a` + `cccccc` (comp) | What the ALU computes. These 6 bits go straight to the ALU you built in Project 2, and `a` picks A or M as its second input |
| `ddd` (dest) | Where to store the result: A, D, M, in any combination |
| `jjj` (jump) | Jump to the address in A if the result is < 0, = 0, > 0, in any combination (`111` = always) |

```
D=M       111 1 110000 010 000   comp M (a=1), dest D, no jump
D=D+M     111 1 000010 010 000
M=D       111 0 001100 001 000
D;JGT     111 0 001100 000 001   jump if D > 0
0;JMP     111 0 101010 000 111   always jump
```

Look at how the comp bits are *literally* the ALU's control pins from Project 2. This is lesson 2.5 made concrete: machine code bits are control signals.

A complete program that adds RAM[0] and RAM[1] into RAM[2]:

```
@0       // A = 0
D=M      // D = RAM[0]
@1
D=D+M    // D = D + RAM[1]
@2
M=D      // RAM[2] = D
(END)
@END
0;JMP    // loop forever: Hack has no "halt"
```

### 3.3 Labels and symbols

Writing `@17` for a jump target is fragile: insert one instruction and every address shifts. Assembly languages let you name addresses with **labels**, like `(END)` above. Programs also name variables (`@sum`), and the assembler gives each new name the next free RAM address.

### 3.4 How an assembler works: two passes

A label can be used before it's defined (jumping forward), so an assembler reads the source twice:

1. **Pass 1:** walk the lines counting addresses. When you see a label, record `name → current address` in a **symbol table**. Emit nothing.
2. **Pass 2:** walk again. Look up each symbol in the table and turn each instruction into bits using lookup tables for comp, dest and jump.

Every real assembler (NASM, GNU `as`) still works on this idea, with more instruction formats and more directives.

### 3.5 The CPU you'll build

In Project 5 you'll wire your ALU, registers, PC and some muxes into the Hack CPU. Then you'll add memory (RAM + screen + keyboard) to make a complete computer that runs your machine code. When your `Pong` or `Fill` program runs on hardware you built from NAND gates, the whole stack from Module 2 to here is yours.

---

## Study

| Do | Time |
|---|---|
| Nand2Tetris Unit 4 lectures + book chapter 4, then **Project 4**: `Mult.asm` and `Fill.asm` in Hack assembly. Run them in the CPU Emulator | 16 h |
| Nand2Tetris Unit 5 + chapter 5, then **Project 5**: Memory, CPU, Computer | 20 h |
| Nand2Tetris Unit 6 + chapter 6, then **Project 6**: the Hack assembler, written in Python (or any language) | 20 h |
| Read [`solutions/m03/toyasm.py`](solutions/m03/toyasm.py) *after* finishing Project 6, and compare it with your design | 2 h |

---

## Labs

**3.1** Translate to binary by hand: `@100`, `D=A`, `M=M+1`, `D;JEQ`. Check them with the Nand2Tetris Assembler tool.

**3.2** Translate to assembly by hand: `0000 0000 0000 0111`, `1110 1100 0001 0000`, `1110 0011 0000 1000`.

**3.3** Why does Hack need *two* instructions (`@END`, `0;JMP`) to jump, while the toy CPU's `JMP 3` is one? What did the Hack designers gain from splitting it? (Think about how many bits are left for an address.)

**3.4** Write Hack assembly that computes RAM[2] = max(RAM[0], RAM[1]).

**3.5** Write the symbol table that pass 1 produces for the add program in lesson 3.2.

**3.6 Build a toy CPU assembler.** Write `toyasm.py`, which reads assembly like this:

```
loop:   LDA product
        ADD x
        ...
        ORG 12
x:      DB 3
```

and outputs the 16 bytes in the format `tools/toycpu.py` reads. Requirements: labels, `DB` for data, `ORG` to set the address, decimal/hex/binary numbers, and clear error messages with line numbers (unknown label, missing operand, operand out of range, program too big). Test it by assembling [`solutions/m03/multiply.asm`](solutions/m03/multiply.asm) and running the result: it should output 12.

Reference solution: [`solutions/m03/toyasm.py`](solutions/m03/toyasm.py). Its output is checked by `tests/run_all.sh`.

**3.7 Disassembler.** Write the opposite: a `toydis.py` that turns 16 bytes back into assembly. What can't it recover? (Hint: labels and the code/data boundary.)

---

## Project

Finish Nand2Tetris Projects 4, 5 and 6 with every test passing, plus labs 3.6 and 3.7. Keep the Nand2Tetris solutions in a private repository.

---

## Quiz

1. What is an ISA, and why does separating it from the hardware design matter?
2. In Hack, what does M mean, and which register decides which memory word it is?
3. Why does an assembler need two passes?
4. What information is lost when a program is assembled, and so can't be fully recovered by a disassembler?
5. Hack has no "halt" instruction. How do Hack programs stop?

<details>
<summary><strong>Answers</strong></summary>

**Labs**

- 3.1: `@100` = `0000 0000 0110 0100` · `D=A` = `1110 1100 0001 0000` · `M=M+1` = `1111 1101 1100 1000` · `D;JEQ` = `1110 0011 0000 0010`
- 3.2: `@7` · `D=A` · `M=D`
- 3.3: With one 16-bit word holding both the opcode and an address, the address would get far fewer bits. Splitting lets the A-instruction use 15 bits for a full address (32K words), and keeps the C-instruction's fields simple and fixed
- 3.4 (one solution):

  ```
  @0
  D=M
  @1
  D=D-M      // D = RAM[0] - RAM[1]
  @FIRST
  D;JGT      // RAM[0] is bigger
  @1
  D=M
  @STORE
  0;JMP
  (FIRST)
  @0
  D=M
  (STORE)
  @2
  M=D
  (END)
  @END
  0;JMP
  ```

- 3.5: `END → 6` (plus Hack's built-in symbols such as R0–R15, SCREEN and KBD)
- 3.7: Label names, comments and the code/data boundary. A byte of data just looks like an instruction

**Quiz**

1. The ISA defines which bit patterns mean which operations. Because software depends only on it, different chips (and future chips) can run the same programs
2. The RAM word at the address currently in A
3. A label can be used before the line that defines it, so all addresses must be known before any instruction is encoded
4. Names (labels, variables), comments, formatting, and which bytes are code versus data
5. With an infinite loop at the end of the program

</details>

---

## Checkpoint

- [ ] Nand2Tetris Projects 4–6 all pass
- [ ] Your toy assembler passes the multiply test and gives line-numbered errors
- [ ] You can hand-assemble any Hack instruction using only the comp/dest/jump tables

**Next:** [Module 4: RISC-V assembly](module-04-riscv.md)
