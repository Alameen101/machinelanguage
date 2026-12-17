# Learning machine language: courses, tools and a path through them

Compiled December 2026. Prices and availability change, so check each link before you pay for anything.
Items marked ✅ were checked against the provider's own page or a listing while writing this.
Items marked ☑️ are long-standing, well-known resources that weren't re-checked this time.

---

## The short version

> For a structured, day-by-day version of this path with lessons, exercises, tested solutions and projects, see the full course in [`course/`](course/README.md).

1. **Start here (1 hour):** open `index.html` in this repo and work through the toy computer and the "Things to try" section.
2. **Foundations (3–6 weeks):** *Crash Course Computer Science* videos, then **Nand2Tetris Part I** (free). That gives you the full path from logic gates to machine code.
3. **Your first real assembly (2–4 weeks):** RISC-V, using the **Ripes** or **RARS** simulators. RISC-V is small and clean, so it's the easiest real instruction set to learn first.
4. **x86-64 on a real computer (4–8 weeks):** **OpenSecurityTraining2 Architecture 1001**, plus the `examples/` folder in this repo, `objdump`, `gdb` and **Compiler Explorer**.
5. **Go deeper:** *CS:APP* and its labs, **Nand2Tetris Part II**, MIT 6.004 on OpenCourseWare, and **Ghidra** for reverse engineering.

Everything on that path is free. The only paid items below are optional books and one game.

---

## Courses

### Stage 1: How a computer works, from transistors up

| Resource | What you get | Cost | Status |
|---|---|---|---|
| [Nand2Tetris Part I](https://www.nand2tetris.org/) ("Build a Modern Computer from First Principles") | You build a whole computer from NAND gates, design its machine language and write programs in it. **Best single course for this topic.** | Free on nand2tetris.org (lectures + projects + software). The [Coursera version](https://www.coursera.org/learn/build-a-computer) is paid but gives a certificate. About 4 weeks at about 10 h/week. | ✅ |
| [Crash Course Computer Science](https://www.youtube.com/playlist?list=PL8dPuuaLjXtNlUrzyH5r6jN9ulIgZBpdo) (YouTube) | Short, friendly videos. Episodes 1–12 cover binary, logic gates, the ALU, registers, the CPU and machine instructions. | Free | ☑️ |
| [Ben Eater: 8-bit breadboard computer](https://eater.net/8bit) (YouTube series + site) | Watch a real CPU being wired up on breadboards, then program it in raw machine code by flipping switches. The toy CPU in `index.html` is very close to this design. Kits are sold on the site if you want to build one. | Videos free; kits paid | ✅ |
| [MIT 6.004 Computation Structures (OCW, Spring 2017)](https://ocw.mit.edu/courses/6-004-computation-structures-spring-2017/) | University-level: transistors → logic → a full RISC processor that you design at gate level. | Free (archived course) | ✅ |

### Stage 2: Assembly language on a simple, real instruction set (RISC-V)

| Resource | What you get | Cost | Status |
|---|---|---|---|
| Linux Foundation RISC-V assembly course (listed by [Class Central](https://www.classcentral.com/report/best-assembly-courses/)) | Beginner RISC-V assembly, 10–15 hours. | Check [training.linuxfoundation.org](https://training.linuxfoundation.org/) for the current price | Listing only |
| [Nand2Tetris Part II](https://www.nand2tetris.org/) | The software half: an assembler, a virtual machine and a compiler for the computer you built in Part I. | Free on the site | ✅ |
| [MIT 6.004 OCW](https://ocw.mit.edu/courses/6-004-computation-structures-spring-2017/) (assembly units) | Assembly programming for the course's RISC processor. | Free | ✅ |

### Stage 3: x86-64, the machine language of most PCs

| Resource | What you get | Cost | Status |
|---|---|---|---|
| [OpenSecurityTraining2: Architecture 1001, x86-64 Assembly](https://www.classcentral.com/course/independent-architecture-1001-x86-64-assembly-66464) | A thorough, hands-on x86-64 course. You read and write assembly and step through it in a debugger. It leads into Arch 2001 (OS internals) and reverse-engineering classes. | Free; sign up at [ost2.fyi](https://ost2.fyi) | ✅ course listing, ☑️ price |
| [Codecademy: Computer Architecture, Assembly Language](https://www.codecademy.com/learn/computer-architecture-assembly_language) | A short beginner module on where assembly fits between high-level code and hardware. | Listed as free | ✅ |
| [CMU 15-213 / CS:APP](https://csapp.cs.cmu.edu/3e/courses.html) (Introduction to Computer Systems) | The classic university course on how C becomes x86-64 machine code, plus memory, linking and more. Lecture schedules and slides are on [cs.cmu.edu/~213](https://www.cs.cmu.edu/~213/schedule.html). The free [student labs](https://csapp.cs.cmu.edu/3e/labs.html) include the famous "Bomb Lab": defuse a program by reading its machine code. | Slides and labs free; the textbook is paid (about $45 rental / $75 to buy) | ✅ |
| [Class Central: assembly courses](https://www.classcentral.com/subject/assembly) | A searchable catalogue of more free and audit-able university courses. | Mostly free | ✅ |

### Learning by playing

| Resource | What you get | Cost | Status |
|---|---|---|---|
| [Turing Complete](https://store.steampowered.com/app/1444480/Turing_Complete) (Steam) | A puzzle game: start with a NAND gate, build a working CPU, design its machine language, then program it. Reviews are very positive. | About $20 (Early Access) | ✅ |
| [Human Resource Machine](https://tomorrowcorporation.com/humanresourcemachine) | Puzzle game where you program office workers in what is secretly assembly language. A gentle introduction. | Paid, about $15 | ☑️ |

---

## Books

| Book | Why read it | Cost |
|---|---|---|
| *Code: The Hidden Language of Computer Hardware and Software*, Charles Petzold, 2nd ed. (2022) | **The best book for beginners.** It builds up from Morse code and light switches to a working CPU and its machine code, with no background needed. Companion site with animations: [codehiddenlanguage.com](https://codehiddenlanguage.com) ✅ | Paid |
| *Programming from the Ground Up*, Jonathan Bartlett | Teaches programming starting from assembly on Linux. Note: it uses older 32-bit x86. ☑️ | Free (GNU FDL licence) |
| *PC Assembly Language*, Paul Carter | Free classic on x86 assembly. ☑️ | Free |
| *The Elements of Computing Systems*, Nisan & Schocken | The Nand2Tetris textbook. | Paid (course itself is free) |
| *Computer Systems: A Programmer's Perspective* (CS:APP), Bryant & O'Hallaron, 3rd ed. | Textbook for CMU 15-213. The standard reference on how programs become machine code. ✅ | Paid |

---

## Tools you'll need

You don't need anything special to start: `index.html` runs in any browser. For real machine code:

### Use in your browser (nothing to install)

| Tool | What it does |
|---|---|
| [Compiler Explorer (godbolt.org)](https://godbolt.org) ✅ | Type C, C++, Rust, Go and other languages, and see the assembly and machine code the compiler produces, live, for x86, ARM, RISC-V and more. **The single most useful tool for connecting code to machine language.** |
| [Ripes (ripes.me)](https://ripes.me) ✅ | Visual RISC-V simulator: write assembly and watch it move through a drawn CPU pipeline. Also available as a [desktop app](https://github.com/mortbopet/Ripes/releases). |
| [CPUlator](https://cpulator.01xz.net) ☑️ | Browser-based simulator for ARM, MIPS and Nios II assembly, with registers and memory views. |

### Install on your computer

| Tool | What it does | Get it |
|---|---|---|
| **NASM** | Assembler: turns x86 assembly text into machine code. | [nasm.us](https://www.nasm.us) ☑️ |
| **GCC** or **Clang** | C compiler; also assembles and links. | Comes with Linux/WSL build tools or macOS Xcode tools |
| **binutils** (`objdump`, `ld`, `as`) | `objdump -d` **disassembles**: shows the raw machine-code bytes of any program next to their assembly. `ld` links programs. | Comes with Linux/WSL build tools |
| **GDB** | Debugger: run a program one machine instruction at a time (`stepi`) and inspect registers and memory. | [sourceware.org/gdb](https://www.sourceware.org/gdb/) ☑️ (LLDB on macOS) |
| **xxd** / **hexdump** | Show any file as raw hex bytes. | Built into Linux, WSL and macOS |
| **RARS** | RISC-V assembler and simulator (Java desktop app). | [github.com/TheThirdOne/rars](https://github.com/TheThirdOne/rars) ✅ |
| **Ghidra** | Free professional reverse-engineering suite from the NSA: disassembles and decompiles real programs. For later, once the basics feel comfortable. | [ghidra-sre.org](https://ghidra-sre.org) / [GitHub](https://github.com/NationalSecurityAgency/ghidra) ✅ (needs JDK 21) |
| **VS Code** (optional) | Code editor; add an "x86 and x86_64 Assembly" or "RISC-V" syntax extension. | [code.visualstudio.com](https://code.visualstudio.com) |

### Setup by operating system

**Windows:** install WSL (Windows Subsystem for Linux), which gives you a real Linux inside Windows. In PowerShell as administrator:

```bash
wsl --install
```

Then, inside the Ubuntu window that opens, follow the Linux steps.

**Linux (Ubuntu/Debian) or WSL:**

```bash
sudo apt update && sudo apt install -y build-essential nasm gdb binutils xxd
```

**macOS:**

```bash
xcode-select --install
```

```bash
brew install nasm
```

⚠️ Apple Silicon Macs (M1 and later) use **ARM64**, not x86-64, so the x86 examples in `examples/` won't run natively. Either use Compiler Explorer, run a Linux x86-64 VM or container, or learn ARM64 assembly instead. The ideas transfer directly.

---

## Your first real machine code (in this repo)

The `examples/` folder has small, tested programs for Linux or WSL on x86-64:

- `examples/add.asm`: the "5 + 3" program from `index.html`, as a real program. Its exit code is 8.
- `examples/hello.asm`: prints a line using only machine instructions and system calls.
- `examples/add.c`: the same idea in C, to compare with what a compiler produces.

Try:

```bash
cd examples && nasm -f elf64 add.asm -o add.o && ld add.o -o add && ./add; echo $?
```

```bash
objdump -d -M intel examples/add
```

You'll see these exact bytes. They match the explainer page:

```
b8 05 00 00 00    mov eax, 5
83 c0 03          add eax, 3
89 c7             mov edi, eax
b8 3c 00 00 00    mov eax, 60
0f 05             syscall
```

Then compile `add.c` with `gcc -O1 -c add.c && objdump -d -M intel add.o`. You'll find the compiler skipped the addition and wrote `mov eax, 8`, because it worked out 5 + 3 itself. Compilers do this kind of thing all the time.

---

## A suggested schedule (about 5–6 hours a week)

| Weeks | Focus | Done when you can… |
|---|---|---|
| 1 | `index.html`, Crash Course CS episodes 1–12, binary and hex | Decode a byte like `0010 1111` by hand and explain fetch-decode-execute |
| 2–6 | Nand2Tetris Part I (projects 1–6) | Write Hack machine code and build the assembler |
| 7–9 | RISC-V in Ripes/RARS | Write a loop, a function call and an array sum in RISC-V |
| 10–16 | OST2 Architecture 1001 + `examples/` + Compiler Explorer | Read `objdump` output of a small C program and explain every line |
| 17+ | CS:APP Bomb Lab, Nand2Tetris Part II, Ghidra | Defuse the bomb |

---

## Sources checked while compiling this list

- [nand2tetris.org](https://www.nand2tetris.org/) · [Coursera: Build a Computer](https://www.coursera.org/learn/build-a-computer)
- [Class Central: Best assembly courses](https://www.classcentral.com/report/best-assembly-courses/) · [Class Central: OST2 Arch 1001](https://www.classcentral.com/course/independent-architecture-1001-x86-64-assembly-66464)
- [Codecademy: Computer Architecture, Assembly Language](https://www.codecademy.com/learn/computer-architecture-assembly_language)
- [MIT OCW 6.004 Spring 2017](https://ocw.mit.edu/courses/6-004-computation-structures-spring-2017/pages/syllabus)
- [CS:APP courses](https://csapp.cs.cmu.edu/3e/courses.html) · [CMU 15-213 schedule](https://www.cs.cmu.edu/~213/schedule.html)
- [Ben Eater](https://eater.net/) · [Turing Complete on Steam](https://store.steampowered.com/app/1444480/Turing_Complete)
- [Ripes](https://github.com/mortbopet/ripes) · [RARS](https://github.com/TheThirdOne/rars) · [Ghidra (NSA)](https://nsa.gov/ghidra) · [Ghidra GitHub](https://github.com/NationalSecurityAgency/ghidra)
- [Petzold's *Code*, 2nd ed. (O'Reilly)](https://www.oreilly.com/library/view/-/9780137909261/)
