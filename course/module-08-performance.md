# Module 8: Performance and microarchitecture

**Level:** Advanced · **Full-time:** week 15 (about 35 h) · **Part-time:** about 4 weeks

## Goals

By the end of this module you can:

- Explain pipelining, hazards, branch prediction, out-of-order execution and caches
- Predict which of two equivalent pieces of machine code runs faster, and why
- Measure performance properly and read `perf` output
- Recognise SIMD (vector) instructions in compiler output

Machine code says *what* to compute. The **microarchitecture** (how one particular chip implements the ISA) decides how fast it happens. Two programs with the same instructions in a different order can differ in speed by 10×.

---

## Lessons

### 8.1 Pipelining

Instead of finishing one instruction before starting the next, the CPU works on several at once, each in a different stage, like a car factory line. The classic 5 stages are fetch, decode, execute, memory and write-back. Modern x86 cores have 15–20 stages. You can watch this in [Ripes](https://ripes.me) with the 5-stage processor (Module 4).

**Hazards** break the flow:

- **Data hazard:** an instruction needs a result that isn't ready yet. Forwarding paths and stalls handle this.
- **Control hazard:** after a branch, which instruction comes next? The CPU has to guess.

### 8.2 Branch prediction

The CPU **predicts** each branch and runs ahead speculatively. If it guessed wrong, it throws the work away. A misprediction costs roughly 15–20 cycles on a modern core. Predictors are very good at regular patterns and helpless with random ones.

Experiment 1 in [`solutions/m08/bench.c`](solutions/m08/bench.c) sums the values ≥ 128 in an array of 16 million random bytes, first in random order, then sorted. Same values, same instructions, same result. **Measured on a cloud Intel Xeon (your numbers will differ):**

| Build | Random order | Sorted | Speed-up |
|---|---|---|---|
| Real conditional jump (`-O1 -fno-if-conversion`) | 61 ms | 23–29 ms | **2.2–2.7×** |
| GCC's default `-O1`, which emits `cmovg` (no branch) | 45 ms | 36 ms | 1.3× |

With a real branch, sorting makes it predictable. With `cmov`, there's nothing to predict, so order barely matters. That's why compilers emit branchless code for short, unpredictable conditions.

### 8.3 Out-of-order and superscalar execution

A modern core decodes several instructions per cycle, keeps hundreds in flight, and runs each one as soon as its inputs are ready, not in program order. Results are still committed in order, so the program behaves as written. So:

- **Latency** is how long one instruction takes to produce its result (for example, a floating-point add takes 2–4 cycles, depending on the chip).
- **Throughput** is how many such instructions can *start* per cycle (often 2).
- A **dependency chain** (each step needs the previous result) runs at latency speed. Independent work runs at throughput speed.

Experiment 3 adds up 65,536 doubles with one accumulator (every add waits for the previous one) and with four independent accumulators: **3.0× faster** on the same machine. The compiler can't make this change itself without `-ffast-math`, because floating-point addition isn't associative, and the reordered sum could round differently.

### 8.4 Caches

Main memory takes about 100 ns to answer, which is hundreds of cycles. So CPUs keep copies of recently used memory in caches:

| Level | Typical size | Typical latency |
|---|---|---|
| L1 data | 32–48 KiB per core | about 4–5 cycles |
| L2 | 1–2 MiB per core | about 12–16 cycles |
| L3 | tens of MiB, shared | about 40–70 cycles |
| DRAM | GBs | about 200+ cycles |

Memory moves in **64-byte cache lines**. Reading `a[0]` also brings in `a[1]`…`a[15]` (for 4-byte ints), and hardware **prefetchers** spot sequential access and fetch ahead. So *the order you touch memory matters enormously*.

Experiment 2 sums a 4096 × 4096 int matrix (64 MiB) by rows (sequential addresses) and by columns (a 16 KiB jump each step): **9–15× slower by columns**, with exactly the same instructions and result.

### 8.5 SIMD: one instruction, many values

SSE (128-bit), AVX2 (256-bit) and AVX-512 registers hold several values at once. `vpaddd ymm0, ymm0, ymm1` adds 8 ints in one instruction. Compilers **auto-vectorize** simple loops at `-O2`/`-O3`. Look for `xmm`/`ymm`/`zmm` registers and `p`-prefixed or `v`-prefixed instructions in the output. RISC-V has a vector extension (RVV), and ARM has NEON and SVE.

### 8.6 Measuring properly

- Time the **best of many runs** and check the result, so the compiler can't delete unused work.
- Look at the machine code you're actually timing (`objdump`), as experiment 1 showed.
- Use hardware counters:

  ```bash
  perf stat -e cycles,instructions,branch-misses,cache-misses ./bench_branch
  ```

  `perf` is in the `linux-tools` package and may need extra permission settings. It doesn't work in most WSL setups or containers.
- One change at a time; write the numbers down.

---

## Study

| Do | Time |
|---|---|
| [MIT 6.004 (OCW, Spring 2017)](https://ocw.mit.edu/courses/6-004-computation-structures-spring-2017/): the pipelining and cache lectures | 8 h |
| CS:APP chapter 5 (optimizing performance) and chapter 6 (the memory hierarchy), or the matching 15-213 slides | 10 h |
| Agner Fog's optimization manuals, free at [agner.org/optimize](https://www.agner.org/optimize/): read "Optimizing subroutines in assembly language", chapters 1–9, and skim "The microarchitecture of Intel, AMD and VIA CPUs" for your own CPU | 8 h |
| [uops.info](https://uops.info): look up the latency and throughput of `add`, `imul`, `div`, `addsd` and `vpaddd` for your CPU | 1 h |

---

## Labs

**8.1** Build and run `bench.c` both ways (see its header). Fill in a table with your own numbers. Then confirm with `objdump` that one build has a conditional jump in `sum_big` and the other a `cmovg`.

**8.2** In experiment 2, change the matrix to 512 × 512 (1 MiB). Does the row/column gap shrink? Explain using the cache sizes from `lscpu`.

**8.3** Add `chain8` (eight accumulators) to experiment 3. Does it beat `chain4`? Use latency and throughput from uops.info to explain where the improvement stops.

**8.4** Compile `bench.c` with `-O3 -c`, then with `-O3 -ffast-math -c`, and find `chain1` in each with `objdump -d -M intel`. GCC may rename it `chain1.constprop.0` after specialising it for the constant argument. The first build uses scalar `addsd`; the second uses packed `addpd` (two doubles at once). Explain why the vector version only appears with `-ffast-math`.

**8.5** If `perf` works on your machine, run `perf stat -e branch-misses` on both builds from lab 8.1 and connect the miss counts to the times.

**8.6** In Ripes's 5-stage processor, write a loop where each instruction depends on a load just before it. Count the stall cycles, then reorder the instructions to remove them.

---

## Project: make it fast

Take your Module 5 `bubble_sort` (or the matrix sum, or a function of your own) and make it as fast as you can, in C and/or assembly:

1. Measure the original properly (best of N, result checked).
2. Make one change at a time, recording time **and** the reason you expected it to help.
3. Explain the final result using this module's concepts: branches, caches, dependency chains, SIMD.

Write it up as a one-page report with a table of versions and timings.

---

## Quiz

1. Why does a sorted array make the branchy sum faster, but not the `cmov` version?
2. What's the difference between latency and throughput?
3. Why are four accumulators faster than one, and why won't the compiler make that change for doubles by itself?
4. How big is a cache line, and why does it make row order fast?
5. Name two ways to spot auto-vectorized code in disassembly.
6. Why must a benchmark check its result?

<details>
<summary><strong>Answers</strong></summary>

1. Sorted data makes the branch's outcome a long run of "no" then a long run of "yes", which the predictor learns, so there are almost no mispredictions. `cmov` has no branch, so there's nothing to mispredict either way
2. Latency is the time from an instruction's inputs being ready to its result being ready. Throughput is how often a new instruction of that kind can start
3. One accumulator makes a chain where each add waits for the previous add's latency. Four independent chains overlap in the pipeline. Floating-point addition isn't associative, so reordering could change the rounded result, and the compiler only allows that with `-ffast-math`
4. 64 bytes on current x86 and most ARM cores. Sequential access uses every byte of each line fetched, and the prefetcher can predict the next lines
5. `xmm`/`ymm`/`zmm` registers used with packed instructions (`paddd`, `vaddps`…); the loop counter advancing by 4, 8 or 16 elements; a separate scalar loop afterwards for the leftover elements
6. Otherwise the compiler may remove the computation because nothing uses it, and you'd be timing nothing. A wrong result also invalidates any speed-up

</details>

---

## Checkpoint

- [ ] You reproduced all three experiments and can explain each result
- [ ] You can look up and use an instruction's latency and throughput
- [ ] Your optimisation report explains every speed-up with a concrete mechanism

**Next:** [Module 9: Capstone project](module-09-capstone.md)
