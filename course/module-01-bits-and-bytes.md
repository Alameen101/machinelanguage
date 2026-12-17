# Module 1: Bits, bytes and the toy CPU

**Level:** Beginner · **Full-time:** week 1 (about 35 h) · **Part-time:** about 3 weeks

## Goals

By the end of this module you can:

- Convert between binary, decimal and hexadecimal in your head for any byte
- Explain how negative numbers are stored (two's complement) and what overflow is
- Explain how text is stored as numbers (ASCII, UTF-8)
- Describe the fetch–decode–execute cycle and the job of PC, IR and an accumulator
- Write, run and debug machine-code programs for the toy CPU by hand

---

## Lessons

### 1.1 Bits and bytes

A **bit** is one 0 or 1: a wire at low or high voltage, a capacitor empty or charged. A **byte** is 8 bits and can hold 2⁸ = 256 different patterns, 0 to 255.

Each bit position is worth double the one on its right:

```
bit:     7    6    5    4    3    2    1    0
worth: 128   64   32   16    8    4    2    1
```

`1011 0110` = 128 + 32 + 16 + 4 + 2 = **182**.

To go the other way (decimal → binary), subtract the largest value that fits, again and again. For 200: 200 − 128 = 72, 72 − 64 = 8, 8 − 8 = 0, so the bits for 128, 64 and 8 are 1: `1100 1000`.

Bigger units: 2 bytes = 16 bits, 4 bytes = 32 bits ("a word" on many CPUs), 8 bytes = 64 bits. A "64-bit CPU" works on 64-bit numbers and addresses.

### 1.2 Hexadecimal

Binary is long, so programmers write it in **hex** (base 16). Digits go 0–9 then A–F (10–15). Each hex digit is exactly 4 bits, so a byte is always 2 hex digits:

```
1011 0110
   B    6   ->  0xB6  (= 11×16 + 6 = 182)
```

`0x` in front means "this is hex". Learn the 16 four-bit patterns by heart this week. It pays off for the rest of the course.

| Hex | Bits | Hex | Bits | Hex | Bits | Hex | Bits |
|---|---|---|---|---|---|---|---|
| 0 | 0000 | 4 | 0100 | 8 | 1000 | C | 1100 |
| 1 | 0001 | 5 | 0101 | 9 | 1001 | D | 1101 |
| 2 | 0010 | 6 | 0110 | A | 1010 | E | 1110 |
| 3 | 0011 | 7 | 0111 | B | 1011 | F | 1111 |

### 1.3 Negative numbers: two's complement

The CPU has no minus sign. Almost every CPU uses **two's complement**: the top bit counts as negative. In a byte, bit 7 is worth **−128** instead of +128.

- `0111 1111` = 127 (the largest positive byte)
- `1000 0000` = −128
- `1111 1111` = −128 + 127 = **−1**

To negate a number, flip every bit and add 1. 5 = `0000 0101` → flip → `1111 1010` → +1 → `1111 1011` = −5 (0xFB).

Why use it? Because the *same adder circuit* works for signed and unsigned numbers. `1111 1111` + `0000 0001` = `0000 0000` (the carry falls off the end). Read as unsigned that's 255 + 1 = 0, a wrap. Read as signed it's −1 + 1 = 0, which is correct. **The bits don't know whether they're signed. Only the instructions you choose decide how to read them.** This idea comes back again and again: bytes mean whatever the instruction treats them as.

**Overflow** happens when a result doesn't fit. 100 + 100 = 200 fits in an unsigned byte, but as a signed byte `1100 1000` means −56. CPUs keep **flags** (carry, overflow, zero, sign) so programs can detect this.

### 1.4 Text is numbers too

**ASCII** gives each character a number: `'A'` = 65 = 0x41, `'a'` = 0x61, `'0'` = 0x30, space = 0x20, newline = 10. The string `"Hi"` in memory is the bytes `48 69`, usually followed by a `00` byte marking the end (a "C string"). **UTF-8** extends this: ASCII characters stay 1 byte, and other characters (é, ع, 中, emoji) take 2–4 bytes.

To see it for yourself, on Linux or WSL run:

```bash
echo "Hi" | xxd
```

### 1.5 Byte order (endianness)

A 4-byte number like `0x12345678` has to go into 4 memory addresses. **Little-endian** CPUs (x86, and RISC-V and ARM in practice) store the *lowest* byte first: `78 56 34 12`. Big-endian stores `12 34 56 78`. This is why `mov eax, 5` appears as `B8 05 00 00 00` on the explainer page.

### 1.6 The stored-program computer

Memory is a long row of numbered boxes (addresses), each holding one byte. The CPU has a few tiny, very fast storage slots called **registers**. In the toy CPU:

- **PC** (program counter) holds the address of the next instruction
- **IR** (instruction register) holds the instruction being worked on
- **A** (accumulator) holds the number being worked on

Forever: **fetch** `mem[PC]` into IR and add 1 to PC → **decode** IR's bits → **execute**. A jump instruction just writes a new value into PC.

Program and data share the same memory, and the CPU can't tell them apart. If PC lands on your data, the data runs as instructions.

---

## Study

| Do | Time |
|---|---|
| Work through all of [`index.html`](../index.html), including the "Things to try" section | 3 h |
| [Crash Course Computer Science](https://www.youtube.com/playlist?list=PL8dPuuaLjXtNlUrzyH5r6jN9ulIgZBpdo), episodes 1–12 (about 10 min each) | 3 h |
| Petzold, *Code* (2nd ed.), chapters 1–13 if you have the book. Otherwise rewatch episodes 4–8 | 8 h |
| Read [`tools/toycpu.py`](tools/toycpu.py). Even if you can't program yet, find where each instruction is executed | 1 h |
| **No programming experience?** Do the first 10 lessons of any free Python tutorial this week (for example the official tutorial at docs.python.org). You'll need it in Module 3 | 6 h |

---

## Labs

Do these on paper first, then check them. Answers are at the end of the module.

**1.1 Binary → decimal:** `0000 1010`, `0010 0000`, `1111 0000`, `1010 1010`, `1111 1111`

**1.2 Decimal → binary and hex:** 7, 16, 100, 128, 250

**1.3 Two's complement (8-bit):** write −1, −2, −16 and −128 in binary. What signed value is `0xF6`?

**1.4 ASCII:** decode `4D 4C 21`. Encode `"ok"` in hex.

**1.5 Decode toy CPU bytes:** `0010 1101`, `0111 0000`, `1110 0000`, `0101 1111`, `1010 0011`

For 1.6–1.10, write the program, then test it in `index.html` (choose "Empty memory" and click the bits) or on the command line:

```bash
python3 course/tools/toycpu.py my_program.txt --trace
```

**1.6** Output the number 9, then halt. (Hint: LDI.)

**1.7** Output double the number stored at address 15. Store 10 there; the output should be 20.

**1.8** Output 1 2 3 4 5, then halt.

**1.9** Swap the bytes at addresses 14 and 15 (store 7 and 9 there), then output both. Expected output: `9 7`.

**1.10 Bug hunt.** [`solutions/m01/ex5-bug-broken.txt`](solutions/m01/ex5-bug-broken.txt) is meant to output `3 2 1 0` and stop, but it never ends. Run it with `--trace`, find the single wrong byte, and fix it. Then explain why the output goes `3 2 1 255 254 …`.

Solutions: [`solutions/m01/`](solutions/m01/)

---

## Project: two programs from scratch

**A.** Output `10 8 6 4 2 0`, then halt.
**B.** Compute 1 + 2 + 3 + 4 + 5 with a loop (not by storing 15!) and output the result.

Each must fit in the 16 bytes. Then write one paragraph for each explaining how its loop ends. Solutions: [`project-a-evens.txt`](solutions/m01/project-a-evens.txt), [`project-b-sum.txt`](solutions/m01/project-b-sum.txt).

**Stretch:** the toy CPU has no multiply, no "jump if not zero" and no compare instruction. Which programs became awkward because of that? Write down the one instruction you'd add first, and its encoding.

---

## Quiz

1. How many different values can 12 bits hold?
2. Why is hex more convenient than decimal for writing machine code?
3. What is `0x40` in decimal, and what does it mean as a toy CPU instruction?
4. A CPU adds `1111 1110` and `0000 0011`. What are the 8-bit result, the unsigned reading and the signed reading?
5. After the toy CPU fetches from address 15, what is PC?
6. What does a jump instruction actually change?
7. Why can't the CPU tell code from data?
8. In little-endian memory, what bytes store the 16-bit number `0xBEEF`?

---

<details>
<summary><strong>Answers</strong> (try first!)</summary>

**Labs**

- 1.1: 10, 32, 240, 170, 255
- 1.2: 7 = `0000 0111` = 0x07 · 16 = `0001 0000` = 0x10 · 100 = `0110 0100` = 0x64 · 128 = `1000 0000` = 0x80 · 250 = `1111 1010` = 0xFA
- 1.3: −1 = `1111 1111` · −2 = `1111 1110` · −16 = `1111 0000` · −128 = `1000 0000` · `0xF6` = `1111 0110` = −10
- 1.4: `4D 4C 21` = "ML!" · "ok" = `6F 6B`
- 1.5: ADD 13 · JZ 0 · OUT · LDI 15 · opcode 1010 is unused, so it acts as NOP
- 1.10: address 3 holds `JZ 2`, which jumps back to the SUB when A reaches 0. That skips printing 0, wraps A to 255, and the loop goes round again. Change it to `0111 0101` (JZ 5).

**Quiz**

1. 2¹² = 4096
2. Each hex digit is exactly 4 bits, so you can convert in your head and the opcode/operand split stays visible
3. 64; `0100 0000` = STA 0 (store A into address 0, which overwrites the program's first instruction!)
4. `0000 0001`; unsigned 254 + 3 = 257, which wraps to 1; signed −2 + 3 = 1, which is correct
5. 0: PC wraps around (4-bit addresses, so 15 + 1 = 16 = `1 0000`, and only the low 4 bits are kept)
6. Only PC. The next fetch then happens at the new address
7. Both are just bytes in the same memory. Only where PC points decides what gets executed
8. `EF BE`

</details>

---

## Checkpoint: move on when you can…

- [ ] Convert any byte between binary, hex and decimal in under 30 seconds
- [ ] Negate a number in two's complement and explain overflow
- [ ] Write a looping toy CPU program from a blank memory without looking anything up
- [ ] Explain fetch–decode–execute to a friend in two minutes

**Next:** [Module 2: From logic gates to a CPU](module-02-logic-to-cpu.md)
