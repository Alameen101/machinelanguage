# Start here: how to take this course

These instructions take you from nothing installed to finishing the course, one step at a time. Read this page once fully, then follow it in order.

---

## What you need

- **A computer:** Windows 10/11, macOS or Linux. Any machine from the last 8 years is fine.
- **Time:** about 35 hours a week for 18 weeks (full-time), or about 10 hours a week for 14–15 months (part-time). The content is the same; only the pace changes.
- **Internet:** for the videos, the free courses and installing tools.
- **No experience needed.** If you've never programmed, Module 1 tells you what to learn in parallel.

---

## Step 1: Get the course files

**Option A, easiest:** on the repository's GitHub page, click the green **Code** button, then **Download ZIP**. Unzip it somewhere easy to find, such as your Documents folder.

**Option B, using Git** (better, because you can keep your own work in Git too). In a terminal:

```bash
git clone https://github.com/Alameen101/machinelanguage.git
```

> If the repository is private, log in to GitHub first. Option A works in the browser; for Option B, Git will ask you to sign in.

---

## Step 2: Open the course

You can read the course in either of two ways. The content is the same.

- **The course website:** open **`course.html`** (in the top folder) in any web browser by double-clicking it. It has every module, a progress tracker that remembers what you've ticked, and next/previous buttons. Your ticks are saved in that browser only.
- **On GitHub:** open the `course/` folder on the repository page and click [`README.md`](README.md), then each module in order.

Also open **`index.html`** (top folder). It's the interactive toy computer you'll use all through Module 1.

---

## Step 3: Install the tools

You need these from Module 4 onwards, but install them in week 1 so any problems surface early.

### Windows

1. Click Start, type **PowerShell**, right-click it, and choose **Run as administrator**.
2. Run:

   ```bash
   wsl --install
   ```

3. Restart the computer when it asks.
4. After restarting, an **Ubuntu** window opens. Choose a username and password, and write them down: you'll need the password for `sudo`.
5. In the Ubuntu window, continue with the **Linux** steps below. From now on, the Ubuntu window is your terminal for this course.
6. To reach your downloaded course files from Ubuntu, they're under `/mnt/c/Users/<your Windows name>/…`. It's easier to `git clone` inside Ubuntu (Step 1, Option B).
7. To open the current Ubuntu folder in Windows Explorer:

   ```bash
   explorer.exe .
   ```

### macOS

1. Open **Terminal** (Applications → Utilities).
2. Install Apple's developer tools:

   ```bash
   xcode-select --install
   ```

3. Install [Homebrew](https://brew.sh) by following the one-line command on its home page, then:

   ```bash
   brew install nasm
   ```

4. **Check your chip:** Apple menu → About This Mac. If it says **Apple M1/M2/M3/M4…**, your Mac uses ARM64. The x86-64 parts (Module 5 onwards) need a Linux x86-64 machine. Easy options are a free-tier cloud Linux server or a friend's PC. Module 5 explains the alternatives. Modules 1–4 work fine on any Mac.

### Linux (Ubuntu/Debian), and WSL

```bash
sudo apt update && sudo apt install -y build-essential nasm gdb binutils xxd python3 git
```

Optional, for testing RISC-V code and the capstone (Modules 4 and 9):

```bash
sudo apt install -y gcc-riscv64-linux-gnu qemu-user
```

### Also install (any system)

- **Java** (version 21), needed by RARS (Module 4) and Ghidra (Module 7). On Ubuntu/WSL:

  ```bash
  sudo apt install -y openjdk-21-jdk
  ```

  On Mac: `brew install openjdk@21`.
- **The Nand2Tetris software** (Modules 2–3): download from [nand2tetris.org](https://www.nand2tetris.org/software), or use the online IDE linked there.
- **A text editor:** [VS Code](https://code.visualstudio.com) is a good free choice.

---

## Step 4: Check that everything works

In your terminal, go into the course folder and run the course's self-test:

```bash
cd machinelanguage
```

```bash
bash course/tests/run_all.sh
```

**Expected:** a list of `PASS` lines ending in `ALL PASSED`. `SKIP` lines for RISC-V are fine if you didn't install the optional RISC-V tools.

**If something fails:** the line says which tool. Re-run that tool's install command from Step 3. `command not found` means it isn't installed.

### Setup checklist

- [ ] I have the course files on my computer
- [ ] `course.html` and `index.html` open in my browser
- [ ] My terminal works (Ubuntu window on Windows, Terminal on Mac)
- [ ] The tools are installed and `run_all.sh` ends with `ALL PASSED`
- [ ] Java and the Nand2Tetris software are installed
- [ ] I've made a `notes/` folder (or private repo) for my daily log

---

## Step 5: Your first week, day by day

| Day | Morning (study, about 3 h) | Afternoon (labs, about 3.5 h) |
|---|---|---|
| **Mon** | Set up (Steps 1–4). Read Module 1 lessons 1.1–1.2 | Open `index.html`; do everything in "Things to try". Labs 1.1–1.2 |
| **Tue** | Crash Course CS episodes 1–6. Lesson 1.3 | Labs 1.3–1.5. Memorise the hex table |
| **Wed** | Crash Course CS episodes 7–12. Lessons 1.4–1.6 | Labs 1.6–1.8 on the toy CPU |
| **Thu** | *Code* (Petzold) chapters, or rewatch the hardest episodes | Labs 1.9–1.10. Module 1 project A |
| **Fri** | Module 1 quiz, closed book, then check answers | Project B. Explain fetch–decode–execute out loud. Tick the checkpoint |

End every day with 30 minutes writing your **log**: what you learned, what confused you, and one question for tomorrow.

---

## How every week works after that

Each module page has the same parts. Use them in this order:

1. **Goals:** read them first so you know what you're aiming for.
2. **Lessons:** short explanations written for this course. Read them before the outside material.
3. **Study:** the outside courses, books and videos, with time estimates. This is where most of the hours go.
4. **Labs:** small exercises. Always try for **at least 30 minutes** before looking at a solution, and type programs yourself rather than copying.
5. **Project:** a bigger piece of work that pulls the module together.
6. **Quiz:** closed book, on the last day of the module. Answers are hidden under "Answers"; click to open them.
7. **Checkpoint:** don't move on until you can tick every box. If you can't, spend another day or two. Being behind schedule is fine. Gaps are not.

**Full-time day:** 9:00–12:00 study · 13:00–16:30 labs · 16:30–17:00 log. Friday: quiz, catch-up, and teach one topic out loud.
**Part-time week:** two evenings of 1.5 hours (study) plus one 5–6 hour weekend session (labs and project).

---

## The 18-week calendar

| Week | Module | Focus this week | End-of-week goal |
|---|---|---|---|
| 1 | 1 Bits & bytes | Binary, hex, two's complement, the toy CPU | Module 1 checkpoint ticked |
| 2 | 2 Logic → CPU | Gates; Nand2Tetris Project 1 | All 15 Project 1 chips pass |
| 3 | 2 Logic → CPU | Adders, ALU, memory; Projects 2–3; Ben Eater videos | Module 2 checkpoint |
| 4 | 3 Machine language | Hack machine language; Project 4; start Project 5 | `Mult.asm` and `Fill.asm` work |
| 5 | 3 Machine language | Finish Project 5; Project 6 assembler; toy assembler lab | Module 3 checkpoint |
| 6 | 4 RISC-V | RARS/Ripes; labs 4.1–4.5 | All five functions work |
| 7 | 4 RISC-V | Encoding; disassembler project | Disassembler passes all 26 vectors |
| 8 | 5 x86-64 | OST2 Arch 1001 (first half); labs 5.1–5.3 | Harness passes three functions |
| 9 | 5 x86-64 | OST2 (second half); encoding and GDB labs | Decode `8B 44 B7 08` by hand |
| 10 | 5 x86-64 | Projects A (raw bytes) and B (`upper`) | Module 5 checkpoint |
| 11 | 6 C → machine code | Pipeline, optimizer, data layout; labs 6.1–6.3 | Read `-O2` output fluently |
| 12 | 6 C → machine code | Linking labs 6.4–6.6; Bomb Lab | Bomb defused |
| 13 | 7 Reverse engineering | Ghidra; labs 7.1–7.2 | Recovered a stripped check function |
| 14 | 7 Reverse engineering | Overflow and defence labs; Attack Lab | Module 7 checkpoint |
| 15 | 8 Performance | Pipelines, branches, caches; `bench.c`; optimisation report | Module 8 checkpoint |
| 16 | 9 Capstone | Milestone 1 (e.g. ELF loader + core) | `hello.elf` runs |
| 17 | 9 Capstone | Milestone 2 (complete the ISA) | All test programs match |
| 18 | 9 Capstone | Milestone 3; write-up; demo | Course complete 🎓 |

**Part-time:** each row takes about 3–4 weeks instead of one.

---

## When you get stuck

Work through this list in order. Most problems are solved by step 3.

1. **Re-read the lesson** for that topic, slowly. Then re-read the exact error message.
2. **Shrink the problem:** make the smallest program that still shows the issue.
3. **Watch the machine:** use `--trace` (toy CPU), the simulator's step button (Nand2Tetris, RARS, Ripes) or `gdb` with `stepi` (x86-64). Compare what each instruction *actually* does with what you expected. The first difference is your bug.
4. **Check the solution** for that lab, *after* 30 minutes of honest effort, and make sure you understand every line before moving on.
5. **Ask:** the Nand2Tetris site has a Q&A forum, and OST2 has a discussion community. When asking, say what you expected, what happened, and what you already tried. You can also ask Claude to explain a concept or review your code.
6. **Take a break.** Many bugs are found in the first five minutes after one.

---

## Keeping your work

- Keep your own solutions in your own Git repository (private if it includes Nand2Tetris projects, whose authors ask that solutions not be published). Commit at the end of every day.
- Keep your daily log in the same repository, in a `notes/` folder.
- Your progress ticks on `course.html` are saved in your browser only. If you switch browsers or clear site data, you'll need to tick them again, so your Git log is the real record.

---

## Ready?

Go to [the course overview](README.md), then start **[Module 1: Bits, bytes and the toy CPU](module-01-bits-and-bytes.md)**.
