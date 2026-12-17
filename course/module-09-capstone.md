# Module 9: Capstone project

**Level:** Expert · **Full-time:** weeks 16–18 (about 105 h) · **Part-time:** about 10 weeks

The capstone proves you can use everything from Modules 1–8 on your own, on a project with real requirements, tests and a write-up. Pick **one** track. Track A is recommended: it reuses your Module 4 decoder and touches every part of the course.

---

## Track A (recommended): a RISC-V emulator that runs real programs

Write a program (in Python, C, Rust, Go or anything else) that loads a RISC-V ELF executable and runs it, instruction by instruction, just as the CPU would.

**Test programs are provided** in [`capstone/rv32-tests/`](capstone/rv32-tests/): `hello.c`, `fib.c` and `sort.c`, compiled for RV32IM Linux with no C library. Build them with:

```bash
bash course/capstone/rv32-tests/build.sh
```

Your emulator must produce exactly [`expected-output.txt`](capstone/rv32-tests/expected-output.txt), which was checked with QEMU and independently in Python. The three programs use only these 22 instructions:

```
add addi auipc beq bge blt bltu bne divu ecall jal jalr lbu lui lw remu sb slli srai sub sw xor
```

and two system calls: `a7 = 64` (write: `a0` = fd, `a1` = buffer address, `a2` = length) and `a7 = 93` (exit: `a0` = code).

### Milestones

| Week | Milestone | Done when |
|---|---|---|
| 16 | **Loader + core.** Parse the ELF header and program headers (`struct` in Python is enough), copy each `PT_LOAD` segment into a memory array, set `pc` = entry point and `sp` = the top of a stack region. Fetch → decode (your Module 4 decoder) → execute for the R/I/S/B/U/J instructions | `hello.elf` prints its line and exits 0 |
| 17 | **Complete the ISA.** All of RV32I plus M (`mul`, `div`, `rem` and their variants), correct sign extension everywhere, `x0` always zero | `fib.elf` and `sort.elf` match the expected output exactly |
| 18 | **Tools + polish.** A `--trace` mode that prints each instruction and changed register (compare against `objdump`); an instruction counter; a clear error for unknown instructions; README and write-up | Everything below in "Deliverables" |

### Going further (pick any)

- Pass the official [riscv-tests](https://github.com/riscv-software-src/riscv-tests) suite for `rv32ui` and `rv32um`.
- Write your own C programs against `sys.h` and run them; add `read` (syscall 63) so programs can take input.
- Add a GDB-like debugger: breakpoints, single step, `x/` memory dump.
- Measure instructions per second, then make it faster. If you wrote it in Python, profile it and rewrite the hot path in C.
- Add the compressed extension (C): 16-bit instructions. Then build the tests without `-march=rv32im`'s restriction and see what the compiler uses.

---

## Track B: an assembler that produces runnable programs

Write an assembler for a useful subset of **RISC-V** (or x86-64, which is much harder) that outputs a real ELF executable that Linux, or QEMU for RISC-V, will run.

| Week | Milestone |
|---|---|
| 16 | Two-pass assembler (Module 3) for RV32I with labels, all six formats and pseudo-instructions (`li`, `mv`, `j`, `call`, `ret`, `la`) |
| 17 | `.text`/`.data` sections, `.word`/`.byte`/`.ascii` directives, correct relative offsets for branches and `jal`, `%hi`/`%lo` handling for `la` |
| 18 | Write the ELF file yourself (header + program headers). Run it under `qemu-riscv32`. Check your bytes match GNU `as` for the same source |

**Done when:** your Module 4 RISC-V solutions, assembled by *your* assembler, produce byte-identical `.text` to the GNU assembler's, and a hello-world you assemble runs under QEMU.

---

## Track C: finish the Nand2Tetris software stack

Complete [Nand2Tetris Part II](https://www.nand2tetris.org/): Projects 7–8 (VM translator), 9 (a program in Jack), 10–11 (the Jack compiler) and 12 (the OS). Your compiler's output runs on the computer you built from NAND gates in Modules 2–3: a complete stack from logic gates to a high-level language, all your own work.

**Done when:** all of Projects 7–12 pass, and you can explain how one line of Jack becomes VM code, then Hack assembly, then the 16-bit words your CPU executes.

---

## Track D: hardware

Build a CPU that runs machine code you write:

- **Ben Eater 8-bit computer** (the kits from [eater.net](https://eater.net/8bit)): build it, then extend its instruction set (for example, add a "jump if not zero" or a subtract-with-carry) and write programs for it, **or**
- **Turing Complete** (the game): finish the campaign's CPU levels, then design your own ISA and write a non-trivial program in it, **or**
- **FPGA** (for experienced learners): implement RV32I in Verilog or VHDL on a cheap FPGA board, and run your Track A test programs on it.

**Done when:** the hardware runs a program with a loop and a subroutine that you hand-assembled, and you've documented the ISA and the control logic.

---

## Deliverables (all tracks)

1. **A public or private Git repository** with the code, a `README.md` explaining how to build, run and test it, and automated tests.
2. **A write-up** (about 3–5 pages) covering:
   - The architecture of your project, with a diagram
   - Three bugs you hit, how you found each one (tools, traces), and what each taught you about machine code
   - What you'd do with another month
3. **A demo:** a 5-minute screen recording, or a live walkthrough for a friend or study group.

## Self-assessment rubric

| Area | Excellent | Acceptable | Not yet |
|---|---|---|---|
| Correctness | All required tests pass, plus at least one "going further" item | All required tests pass | Some required tests fail |
| Understanding | The write-up explains *why* the machine behaves as it does, with byte-level examples | Explains what the code does | Describes only the steps taken |
| Debugging | Built tools (trace, disassembly, checks) and used them | Used existing tools well | Mostly trial and error |
| Engineering | Clean structure, tests run with one command, clear errors | Works, with some rough edges | Hard to build or run |

---

## Checkpoint: course complete when…

- [ ] Your capstone meets every "done when" for your track
- [ ] Your repository has a README, and its tests run with one command
- [ ] Your write-up covers the architecture, three bugs and what's next
- [ ] You've given your 5-minute demo
- [ ] You've ticked every item in the overview's "How to know you've become an expert" list

---

## After the course: becoming an expert

Eighteen weeks gives you a strong foundation. Expertise comes from going deep in a direction and doing real work. Pick one:

| Direction | Next steps |
|---|---|
| **Operating systems** | MIT 6.1810 (Operating System Engineering), with its free labs on the xv6 teaching OS (RISC-V!) at pdos.csail.mit.edu/6.1810; the OSDev wiki (wiki.osdev.org): write a bootloader and kernel |
| **Compilers** | *Crafting Interpreters* (free online at craftinginterpreters.com), then *Writing a C Compiler* (Nora Sandler, 2024), which targets x86-64 assembly |
| **Security** | [pwn.college](https://pwn.college) (free, from Arizona State University), [picoCTF](https://picoctf.org), more OpenSecurityTraining2 courses, and CTF competitions with a team |
| **Embedded** | An ARM Cortex-M or RISC-V microcontroller board: write bare-metal assembly that blinks an LED by writing to hardware registers |
| **Performance** | Agner Fog's manuals cover to cover; contribute benchmarks; read compiler output for real hot loops at work |
| **Tools** | Contribute to open-source projects you've used: Compiler Explorer, Ghidra (processor modules are written in its SLEIGH language), Ripes, RARS |

Keep a habit: once a week, take a small piece of real software, compile it, and read its machine code until you understand every instruction. That habit, kept for a year, is what turns this course into expertise.

**Congratulations on finishing the course.** Go back to [`index.html`](../index.html) and look at the toy CPU again. You now know how to build every part of it, and how real CPUs go far beyond it.
