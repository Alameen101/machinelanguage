# Module 7: Reverse engineering and security

**Level:** Advanced · **Full-time:** weeks 13–14 (about 70 h) · **Part-time:** about 7 weeks

## Goals

By the end of this module you can:

- Analyse an unfamiliar binary with Ghidra (static analysis) and GDB (dynamic analysis)
- Recover a program's logic as readable pseudocode and rename its functions and variables
- Explain how memory-safety bugs such as stack buffer overflows work at the machine-code level
- Explain and detect the modern defences: stack canaries, FORTIFY_SOURCE, NX, ASLR/PIE, RELRO and CET
- Complete the CS:APP Attack Lab in its intended sandbox

> **Ethics and law.** Reverse engineering and exploitation skills are for programs you wrote, programs you're licensed or permitted to analyse, and practice targets built for it: course labs, CTFs and crackme sites. Analysing other software can break licences or laws depending on where you live. When in doubt, don't. Security professionals use these skills to find and fix bugs before attackers do. That's the goal here.

---

## Lessons

### 7.1 Static and dynamic analysis

- **Static analysis:** read the binary without running it, using `objdump`, `strings`, `readelf` and **Ghidra**, which disassembles and also **decompiles** machine code into C-like pseudocode.
- **Dynamic analysis:** run it and watch, using GDB breakpoints, `strace` (system calls) and `ltrace` (library calls).

Good reverse engineers switch between the two constantly. Static analysis gives you the map; dynamic analysis confirms where you are on it.

### 7.2 A Ghidra workflow

1. Create a project, import the binary, and accept auto-analysis.
2. Start from the obvious anchors: `main` (or the entry point), interesting **strings** (Search → For Strings), and imported library calls (`strcmp`, `fopen`, `recv`…).
3. In the decompiler view, **rename** (`L`) and **retype** (`Ctrl+L`) as you understand things. `FUN_00101189` becomes `check_password`, and `param_1` becomes `char *input`. The pseudocode gets clearer with every name.
4. Use **cross-references** (`X`) to see who calls a function or uses a piece of data.
5. Check anything uncertain in GDB: set a breakpoint and look at the real values.

### 7.3 Patterns to recognise

- **Function prologue/epilogue:** `push rbp; mov rbp, rsp` … `leave; ret`, or `sub rsp, N` … `add rsp, N; ret`
- **Loops:** a backward conditional jump. **`if`:** a forward conditional jump around a block
- **`switch`:** a bounds check, then an indirect `jmp` through a table (lesson 6.2)
- **Stripped binaries:** no function names, so you rename everything yourself. `file ./prog` says whether a binary is stripped
- **Constants as fingerprints:** some numbers identify algorithms. For example, `0x67452301` is part of MD5's and SHA-1's starting state

### 7.4 The stack buffer overflow, at machine level

```c
void greet(const char *name) {
    char buf[16];
    strcpy(buf, name);        /* copies until the 0 byte, however long */
    printf("hi %s\n", buf);
}
```

`buf` lives on the stack, below the saved registers and the **return address** that `call` pushed. A name longer than 16 bytes keeps writing upwards over them. When `greet` runs `ret`, it pops whatever is there into `rip`. If an attacker controls those bytes, they control where the CPU goes next. That's the whole idea behind decades of exploits.

Here's that exact program, compiled three ways with GCC 13 and given a 40-character name (real results):

| Build | What happened |
|---|---|
| Ubuntu default (`-O1`, which enables FORTIFY_SOURCE) | `*** buffer overflow detected ***`. The compiler replaced `strcpy` with `__strcpy_chk`, which knows `buf` is 16 bytes |
| `-D_FORTIFY_SOURCE=0`, with stack protector | `*** stack smashing detected ***`. The **canary** check caught it before `ret` |
| `-D_FORTIFY_SOURCE=0 -fno-stack-protector` | Segmentation fault **at the `ret` instruction**: `rip` would have become `0x4141414141414141` ("AAAAAAAA") |

The canary is visible in the machine code:

```asm
mov  rax, QWORD PTR fs:0x28      ; load a secret random value
mov  QWORD PTR [rsp+0x18], rax   ; place it between buf and the return address
...
mov  rax, QWORD PTR [rsp+0x18]
sub  rax, QWORD PTR fs:0x28      ; has it changed?
jne  .fail                       ; then the stack was overwritten
ret
.fail: call __stack_chk_fail
```

### 7.5 Modern defences

| Defence | What it does | How to see it |
|---|---|---|
| Stack canary | Secret value checked before `ret` | `fs:0x28` and `__stack_chk_fail` in the code |
| FORTIFY_SOURCE | Swaps unsafe calls for checked versions when the buffer size is known | `__strcpy_chk`, `__printf_chk` imports |
| NX / DEP | The stack and heap aren't executable, so injected bytes can't run as code | `readelf -lW`: `GNU_STACK … RW` (no `E`) |
| ASLR + PIE | Code, stack, heap and libraries load at random addresses each run | `readelf -h`: `Type: DYN` |
| RELRO | Makes the GOT read-only after loading | `readelf -lW`: `GNU_RELRO` |
| CET / IBT | `endbr64` marks valid indirect-jump targets; a shadow stack protects return addresses | `endbr64` at the start of every function |

Attackers developed techniques around each defence (return-oriented programming, information leaks), and defenders responded with more defences. Studying both sides is how you learn to write and review code safely. The real fix is not having the bug: bounded copies, safe languages, and tools such as AddressSanitizer (`-fsanitize=address`).

---

## Study

| Do | Time |
|---|---|
| Install [Ghidra](https://ghidra-sre.org) (needs JDK 21). Work through its built-in beginner tutorial (Help → Contents and the `docs/GhidraClass/Beginner` folder in the install) | 8 h |
| Re-solve two Bomb Lab phases using **only Ghidra**, then compare with your GDB notes | 4 h |
| CS:APP section 3.10 (buffer overflows and defences), or the 15-213 "Machine-Level Programming V: Advanced Topics" slides | 4 h |
| OpenSecurityTraining2 courses after Arch 1001: browse [ost2.fyi](https://ost2.fyi) for its reverse-engineering and debugger courses, and pick one | 15 h |
| Practice: beginner reverse-engineering challenges on [picoCTF](https://picoctf.org) (free, permanently available practice problems) and [crackmes.one](https://crackmes.one) (challenges built to be cracked) | ongoing |

---

## Labs

**7.1 Stripped vs. unstripped.** Compile a small C program with three functions. Run `strip` on a copy. Open both in Ghidra, and in the stripped one recover all three function names and their parameter types.

**7.2 Recover the algorithm.** Write a small "license check" yourself (for example, the sum of the characters times 7 must equal 2541). Compile at `-O2`, strip it, and hand it to a friend, or wait a week. Then recover the rule using only Ghidra and write a valid key.

**7.3 See the overflow.** Build the `greet` program from lesson 7.4 with all three settings. Reproduce the table. In the unprotected build, use GDB to break at `greet`'s `ret`, run `x/8gx $rsp` and find your `A`s (`0x41`) where the return address should be.

**7.4 Check the defences.** On `/bin/ls` and on your own builds, use `readelf` to fill in the table from lesson 7.5 for each binary. If you have Python, `pip install pwntools` gives you a `checksec` command that does this automatically. Compare its output with yours.

**7.5 AddressSanitizer.** Compile `greet` with `-fsanitize=address -g` and run it with the long name. Read the report: it names the exact line and how many bytes overflowed. This is how professionals find these bugs before release.

---

## Project: the Attack Lab

Download the **self-study handout** of the Attack Lab from the [CS:APP labs page](https://csapp.cs.cmu.edu/3e/labs.html). You get two deliberately vulnerable programs. In five phases you redirect execution: first with code injection (on a target built without NX), then with return-oriented programming. It's designed to run safely on your own machine, and it's the standard way universities teach this material.

Write up every phase: the bytes you supplied, where each one lands on the stack, and which defence from lesson 7.5 would have stopped it.

---

## Quiz

1. When do you prefer static analysis, and when dynamic?
2. Why does a stack buffer overflow let an attacker change control flow?
3. How does a stack canary detect an overflow? What can't it detect?
4. Why does NX stop "inject code onto the stack, then jump to it"?
5. What does ASLR make harder, and what kind of bug defeats it?
6. What's the single best defence against buffer overflows?

<details>
<summary><strong>Answers</strong></summary>

1. Static: to get the overall structure, or when running the program is unsafe or impractical. Dynamic: to check real values, follow complex paths, or decode data that's only built at run time. In practice you use both
2. The return address is stored on the stack above the buffer. Overwriting it chooses where `ret` sends the CPU
3. A random value sits between the locals and the return address and is checked before `ret`; a linear overflow has to change it. It can't detect overwrites that skip the canary (an out-of-bounds index), overwrites of other locals before the check, or attacks where the canary value has leaked
4. The stack's memory pages are marked non-executable, so the CPU faults if `rip` points there
5. Knowing where code and data are. An information leak (a bug that reveals an address) defeats it
6. Not having the bug: bounds-checked copies, memory-safe languages, code review, and testing with sanitizers and fuzzers

</details>

---

## Checkpoint

- [ ] Lab 7.2: you recovered a check function from a stripped `-O2` binary
- [ ] Lab 7.3: you found your input bytes on top of the return address in GDB
- [ ] Attack Lab: all phases completed, with write-ups
- [ ] You can look at any Linux binary and list which of the lesson 7.5 defences it has

**Next:** [Module 8: Performance and microarchitecture](module-08-performance.md)
