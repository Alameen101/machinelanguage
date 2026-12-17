# Machine Language: Beginner to Expert

A full-time course that takes you from "what is a bit?" to reading, writing, debugging and reverse-engineering real machine code on x86-64 and RISC-V.

**New here? Read [START-HERE.md](START-HERE.md) first**: step-by-step setup and instructions. Prefer a website? Open `course.html` in the top folder.

It's built on the free courses and tools in [`../LEARNING-PATH.md`](../LEARNING-PATH.md). This course is the plan that ties them together: what to study each day, written lessons, exercises with tested solutions, projects, quizzes and checkpoints.

---

## At a glance

| | |
|---|---|
| **Length** | 18 weeks full-time (about 35 hours a week, about 630 hours) |
| **Part-time** | About 10 hours a week takes roughly 14–15 months; the modules are the same |
| **Prerequisites** | Basic computer use. Some programming in any language (Python is ideal) helps from Module 3 on; Module 1 includes a refresher list if you've never programmed |
| **Cost** | Free. Optional extras: Petzold's *Code*, the CS:APP textbook, the Turing Complete game |
| **Computer** | Any Windows (with WSL), Linux or Intel Mac machine. Apple Silicon Macs: see the note in Module 5 |
| **You finish able to** | Read any small program's machine code, write assembly for two real CPUs, explain exactly how C becomes bytes, reverse-engineer binaries in Ghidra, reason about CPU performance, and build an emulator or assembler yourself |

---

## The modules

| # | Module | Level | Weeks (full-time) | Main resources |
|---|---|---|---|---|
| 1 | [Bits, bytes and the toy CPU](module-01-bits-and-bytes.md) | Beginner | 1 | `index.html`, Crash Course CS, *Code* |
| 2 | [From logic gates to a CPU](module-02-logic-to-cpu.md) | Beginner | 2–3 | Nand2Tetris projects 1–3, Ben Eater |
| 3 | [Machine language and your first assembler](module-03-machine-language.md) | Beginner → Intermediate | 4–5 | Nand2Tetris projects 4–6 |
| 4 | [RISC-V assembly](module-04-riscv.md) | Intermediate | 6–7 | Ripes, RARS, the RISC-V spec |
| 5 | [x86-64 assembly on a real computer](module-05-x86-64.md) | Intermediate | 8–10 | OST2 Architecture 1001, NASM, GDB |
| 6 | [How C becomes machine code](module-06-c-to-machine-code.md) | Intermediate → Advanced | 11–12 | CS:APP ch. 3 & 7, Compiler Explorer, Bomb Lab |
| 7 | [Reverse engineering and security](module-07-reverse-engineering.md) | Advanced | 13–14 | Ghidra, CS:APP Attack Lab, OST2 |
| 8 | [Performance and microarchitecture](module-08-performance.md) | Advanced | 15 | MIT 6.004, Agner Fog, uops.info |
| 9 | [Capstone project](module-09-capstone.md) | Expert | 16–18 | Your choice: emulator, assembler, compiler or hardware |

Every module has the same parts: **goals**, short **lessons**, **study** assignments, **labs** with answers, a **project**, a **quiz**, and a **checkpoint**. Only move on once you can do everything on the checkpoint list.

---

## A full-time day

| Time | What |
|---|---|
| 9:00–9:15 | Re-read yesterday's notes. Write today's one goal at the top of your log |
| 9:15–12:00 | **Study**: the module's reading and videos. Take notes by hand or in a file |
| 12:00–13:00 | Break |
| 13:00–16:30 | **Labs**: exercises and the module project. Type every program yourself; don't paste |
| 16:30–17:00 | **Log**: what you learned, what confused you, one question for tomorrow |

**Fridays:** the module quiz in the morning (closed book, then check answers), a catch-up afternoon, and an hour explaining one topic out loud or in writing as if teaching it. Explaining exposes gaps faster than anything else.

**Part-time version:** 2 weeknight sessions of 1.5 hours (study) plus one 5–6 hour weekend session (labs). Do each module's quiz before moving on.

---

## Setup (do this on day 1)

1. Clone this repository and open `index.html` in a browser.
2. Install the tools for your system, following [`../LEARNING-PATH.md#setup-by-operating-system`](../LEARNING-PATH.md#setup-by-operating-system). On Linux or WSL:

   ```bash
   sudo apt update && sudo apt install -y build-essential nasm gdb binutils xxd python3
   ```

3. Optional, for testing your RISC-V code on a real toolchain (Module 4):

   ```bash
   sudo apt install -y gcc-riscv64-linux-gnu qemu-user
   ```

4. Check that everything works by running the course's own tests:

   ```bash
   bash course/tests/run_all.sh
   ```

   You should see `ALL PASSED`.

5. Create a `notes/` folder (or a private repo) for your daily logs and your own solutions.

---

## What's in this folder

```
course/
  README.md                 this page
  START-HERE.md             step-by-step instructions and the 18-week calendar
  module-01 … module-09     the lessons
  tools/toycpu.py           the toy CPU from index.html, on the command line
  solutions/m01/            toy CPU programs (Module 1)
  solutions/m03/            toy CPU assembler and example (Module 3)
  solutions/m04/            RISC-V solutions + disassembler test vectors (Module 4)
  solutions/m05/            x86-64 solutions and projects (Module 5)
  solutions/m08/            performance experiments (Module 8)
  capstone/rv32-tests/      test programs for the emulator capstone (Module 9)
  tests/run_all.sh          builds and checks every solution and the website (19 checks)
  tests/harness.c           C test program used for Modules 4 and 5
  tools/build_site.py       rebuilds ../course.html from these Markdown files
```

**About solutions:** try every exercise yourself first, for at least 30 minutes, before opening a solution. No solutions are given for Nand2Tetris projects, because the course authors ask people not to publish them. Their own forums are the place to get unstuck.

---

## How to know you've become an expert

Eighteen weeks will make you strong and independent. Real expertise comes from doing it repeatedly afterwards. By the end you should be able to:

- [ ] Hand-decode an instruction in the toy CPU, in Hack, in RISC-V and in x86-64
- [ ] Write a recursive function in RISC-V and in x86-64 that follows the calling convention
- [ ] Predict roughly what assembly a C function compiles to at `-O0` and `-O2`, and explain the differences
- [ ] Explain what the linker and loader do to turn `.o` files into a running process
- [ ] Defuse all phases of the CS:APP Bomb Lab
- [ ] Find and explain a buffer overflow in a binary you didn't write
- [ ] Explain why one loop runs faster than an equivalent one, using caches, branch prediction or dependency chains
- [ ] Finish a capstone that runs real programs

[Module 9](module-09-capstone.md) ends with a list of where to go next.
