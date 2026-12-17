# Machine language

A starter kit for understanding machine language: the raw numbers a processor actually runs.

| File | What it is |
|---|---|
| [`index.html`](index.html) | **Start here.** An interactive explainer with a working toy 8-bit computer. Step through its fetch, decode and execute cycle, click bits to rewrite its program, and see how real x86 and ARM chips encode the same thing. Open it in any browser. |
| [`course.html`](course.html) | **The course as a website.** Every module with a menu, progress tracking and next/previous buttons. Download the repo and double-click it. |
| [`course/`](course/README.md) | **The full course, beginner to expert:** 9 modules over 18 weeks full-time, with lessons, labs, tested solutions, projects, quizzes and a capstone. |
| [`LEARNING-PATH.md`](LEARNING-PATH.md) | Courses (mostly free), books, every tool you'll need, setup for Windows, Mac and Linux, and a week-by-week plan. |
| [`examples/`](examples/) | Tested x86-64 Linux programs (`add.asm`, `hello.asm`, `add.c`) to assemble, run, disassemble and step through. |

## Machine language in one paragraph

A CPU only understands numbers. Each instruction is a pattern of bits. Some bits say *what* to do (the **opcode**: add, load, jump…) and the rest say *what to do it to* (a register, an address or a number). The CPU loops forever: **fetch** the next instruction from memory, **decode** its bits, **execute** it. Every program in every language, Python, C or JavaScript, ends up as these numbers. **Assembly language** is the same instructions written as short names (`add eax, 3`) instead of bits (`83 C0 03`). Each kind of processor (x86, ARM, RISC-V) has its own machine language.

## Quick start

1. Open `index.html` in a browser.
2. Follow **[`course/START-HERE.md`](course/START-HERE.md)**: step-by-step instructions for getting set up and taking the course. Or open `course.html` and begin at "Start here".
3. On Linux or WSL, try your first real program:

```bash
cd examples && nasm -f elf64 add.asm -o add.o && ld add.o -o add && ./add; echo $?
```
