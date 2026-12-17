# Module 2: From logic gates to a CPU

**Level:** Beginner · **Full-time:** weeks 2–3 (about 70 h) · **Part-time:** about 7 weeks

## Goals

By the end of this module you can:

- Explain how transistors make logic gates, and why NAND alone can build everything
- Design adders, multiplexers and an ALU from gates
- Explain how a flip-flop remembers a bit, and how registers and RAM are built from them
- Describe how a clock and a control unit make the CPU step through instructions
- Have built, in a simulator, every chip of Nand2Tetris projects 1–3

---

## Lessons

### 2.1 Transistors are switches

A transistor is a switch controlled by a voltage: a 1 on its control input lets current through, a 0 blocks it. Wire a few together and you get **logic gates**. A modern CPU has billions of transistors, but each one does only this.

### 2.2 Logic gates

| Gate | Output is 1 when… |
|---|---|
| NOT | the input is 0 |
| AND | both inputs are 1 |
| OR | at least one input is 1 |
| XOR | the inputs differ |
| NAND | NOT AND: anything except both 1 |

**NAND is universal:** every other gate can be built from NANDs alone. NOT a = NAND(a, a). AND = NOT(NAND). This is why Nand2Tetris starts with nothing but NAND.

### 2.3 Combinational logic: circuits that compute

Outputs depend only on the current inputs.

- **Half adder:** adds two bits. sum = a XOR b, carry = a AND b.
- **Full adder:** adds two bits plus a carry-in. sum = a XOR b XOR c_in; c_out = (a AND b) OR (c_in AND (a XOR b)).
- **Ripple-carry adder:** chain 8 full adders, each passing its carry to the next, and you've built 8-bit addition. This is the circuit behind the toy CPU's ADD.
- **Multiplexer (mux):** a selector. `sel` chooses which input reaches the output. The CPU's datapath is full of muxes: "should A get the value from memory, or from the adder?"
- **ALU (arithmetic logic unit):** an adder plus gates for AND/OR/NOT and some muxes. The control bits choose the operation. **These control bits are where machine code meets hardware.** The opcode bits of an instruction end up, more or less directly, as ALU and mux control signals.

### 2.4 Sequential logic: circuits that remember

A **flip-flop** feeds its output back into its input so it holds a bit. With a **clock** (a signal flipping 0/1 millions to billions of times a second), the flip-flop updates only on the clock's tick, so the whole chip moves forward in lockstep.

- **Register:** 8, 32 or 64 flip-flops side by side with a shared "load" signal.
- **RAM:** many registers plus an **address decoder** that switches on exactly one of them for a given address.
- **Program counter:** a register that adds 1 on every instruction, unless a jump loads a new value into it.

### 2.5 The control unit

The control unit looks at the instruction's opcode bits and the current phase (fetch/decode/execute). It switches on the right control lines: "memory out, IR in", then "IR address out, memory out, A in", and so on. In Ben Eater's breadboard computer you can watch these control lines light up as LEDs, one step at a time.

**The big picture:** an instruction is a set of bits that, through the control unit, sets which wires connect to which. Machine code is a list of wiring instructions, applied one per tick.

---

## Study

| Do | Time |
|---|---|
| Nand2Tetris: watch the Unit 0 and Unit 1 lectures, read the [book chapter 1](https://www.nand2tetris.org/course), and do **Project 1** (Boolean logic: 15 chips, from Not to Mux8Way16) | 16 h |
| Nand2Tetris **Project 2** (Boolean arithmetic: HalfAdder, FullAdder, Add16, Inc16, the ALU) | 14 h |
| Nand2Tetris **Project 3** (Memory: Bit, Register, RAM8 → RAM16K, PC) | 16 h |
| [Ben Eater, 8-bit computer series](https://eater.net/8bit): watch the clock module, registers, ALU, RAM, program counter and control logic videos | 10 h |
| Crash Course CS episodes 3–9 again: they'll make much more sense now | 2 h |
| Optional: [Turing Complete](https://store.steampowered.com/app/1444480/Turing_Complete) (paid game), the levels up to "Arithmetic and Memory" | any |

Download the Nand2Tetris software suite from the [official site](https://www.nand2tetris.org/software). It includes the Hardware Simulator you'll use for all three projects. There's also an online IDE linked from the site.

---

## Labs (on paper)

**2.1** Write the truth table for XOR, and for a 2-input mux (inputs a, b, sel).

**2.2** Build XOR using only 4 NAND gates. Draw it.

**2.3** Write the truth table for a full adder (inputs a, b, c_in; outputs sum, c_out). Check that it matches the formulas in lesson 2.3.

**2.4** Trace a 4-bit ripple-carry adder adding `0101` + `0011`. Write down the carry coming out of each bit position.

**2.5** A 3-bit address decoder has 8 outputs. Which output is on for address `110`? How many outputs would a 16-bit address decoder have?

**2.6** For the toy CPU instruction `ADD 15`, list in order the control steps you think happen in the execute phase. Use terms like "IR operand → memory address", "memory out → ALU input B", "ALU out → A".

---

## Project: Nand2Tetris Projects 1–3

Build every chip in projects 1–3 and make every test script pass in the Hardware Simulator. Rules:

- Use only chips you've already built (that's the point).
- Commit your `.hdl` files to a **private** repository. The course asks that solutions not be published.
- Keep a list of every chip that took over an hour, and why. You'll learn a lot from this list later.

---

## Quiz

1. Build NOT and AND from NAND only.
2. What makes sequential logic different from combinational logic?
3. Why does a CPU need a clock?
4. What is a multiplexer used for in a CPU?
5. How many full adders are in a 64-bit ripple-carry adder? What's the downside of making it this way?
6. In one sentence, how do the bits of an instruction "become" an action?

<details>
<summary><strong>Answers</strong></summary>

**Labs**

- 2.2: n = NAND(a, b); XOR = NAND(NAND(a, n), NAND(b, n))
- 2.4: bit 0: 1+1 = 0 carry 1 · bit 1: 0+1+1 = 0 carry 1 · bit 2: 1+0+1 = 0 carry 1 · bit 3: 0+0+1 = 1 carry 0 → `1000` = 8 ✓
- 2.5: output 6 · 2¹⁶ = 65,536 outputs (real RAM chips decode rows and columns separately to avoid this)
- 2.6 (one reasonable answer): IR operand → memory address · memory out → ALU input B · A → ALU input A · ALU set to "add" · ALU out → A

**Quiz**

1. NOT a = NAND(a, a); AND(a, b) = NOT(NAND(a, b)) = NAND(NAND(a, b), NAND(a, b))
2. Its output depends on what it stored before (it has memory), not only on the current inputs
3. So every flip-flop updates at the same moment, after the combinational logic has settled. Without it, half-finished results could be stored
4. To choose which of several values flows somewhere, for example ALU input from a register or from memory
5. 64; the carry must ripple through all 64 in sequence, which is slow. Real CPUs use carry-lookahead and similar tricks
6. The opcode bits drive the control unit, which switches on the control lines that route data through the ALU, registers and memory

</details>

---

## Checkpoint

- [ ] All Nand2Tetris project 1–3 tests pass
- [ ] You can draw a full adder and a 1-bit register from memory
- [ ] You can explain what happens on one clock tick inside a register

**Next:** [Module 3: Machine language and your first assembler](module-03-machine-language.md)
