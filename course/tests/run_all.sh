#!/usr/bin/env bash
# run_all.sh: builds and checks every course solution.
# Needs: python3, nasm, gcc, ld (x86-64 Linux/WSL).
# RISC-V checks also need: gcc-riscv64-linux-gnu qemu-user (skipped if missing).
set -u
cd "$(dirname "$0")/.."
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail=0
pass() { echo "PASS  $1"; }
bad()  { echo "FAIL  $1"; fail=1; }

echo "== Module 1: toy CPU"
check_toy() { out=$(python3 tools/toycpu.py "solutions/m01/$1" | head -1); [ "$out" = "output: $2" ] && pass "$1" || bad "$1 -> $out"; }
check_toy ex1-output-9.txt      "9"
check_toy ex2-double.txt        "20"
check_toy ex3-count-1-to-5.txt  "1 2 3 4 5"
check_toy ex4-swap.txt          "9 7"
check_toy ex5-bug-fixed.txt     "3 2 1 0"
check_toy project-a-evens.txt   "10 8 6 4 2 0"
check_toy project-b-sum.txt     "15"
python3 tools/toycpu.py solutions/m01/ex5-bug-broken.txt | grep -q "step limit" && pass "ex5-bug-broken.txt loops forever, as expected" || bad "ex5-bug-broken.txt"

echo "== Module 3: toy assembler"
python3 solutions/m03/toyasm.py solutions/m03/multiply.asm -o "$T/mul.txt" \
  && [ "$(python3 tools/toycpu.py "$T/mul.txt" | head -1)" = "output: 12" ] && pass "toyasm.py + multiply.asm -> 12" || bad "toyasm.py"
printf 'LDA nowhere\n' > "$T/bad.asm"
python3 solutions/m03/toyasm.py "$T/bad.asm" 2>&1 | grep -q "unknown label" && pass "toyasm.py reports unknown labels" || bad "toyasm.py error handling"

echo "== Module 4: RISC-V"
if command -v riscv64-linux-gnu-gcc >/dev/null && command -v qemu-riscv64 >/dev/null; then
  riscv64-linux-gnu-gcc -static -O1 tests/harness.c solutions/m04/exercises.s -o "$T/rv" \
    && qemu-riscv64 "$T/rv" | sed 's/^/      /' && pass "RISC-V exercises" || bad "RISC-V exercises"
else
  echo "SKIP  RISC-V (install gcc-riscv64-linux-gnu and qemu-user)"
fi

echo "== Module 5: x86-64"
nasm -f elf64 solutions/m05/exercises.asm -o "$T/ex.o" \
  && gcc -no-pie -O1 tests/harness.c "$T/ex.o" -o "$T/x86" \
  && "$T/x86" | sed 's/^/      /' && pass "x86-64 exercises" || bad "x86-64 exercises"
nasm -f elf64 solutions/m05/print_number.asm -o "$T/pn.o" && ld "$T/pn.o" -o "$T/pn" \
  && [ "$("$T/pn")" = "1234567" ] && pass "print_number.asm" || bad "print_number.asm"

nasm -f elf64 solutions/m05/exit42_bytes.asm -o "$T/e.o" && ld "$T/e.o" -o "$T/e"
"$T/e"; [ $? -eq 42 ] && pass "exit42_bytes.asm exits with 42" || bad "exit42_bytes.asm"
nasm -f elf64 solutions/m05/upper.asm -o "$T/u.o" && ld "$T/u.o" -o "$T/u" \
  && [ "$(echo 'hello, machine 123 {z}' | "$T/u")" = "HELLO, MACHINE 123 {Z}" ] && pass "upper.asm" || bad "upper.asm"

echo "== Module 8: benchmark compiles both ways"
gcc -O1 -fno-if-conversion -fno-if-conversion2 solutions/m08/bench.c -o "$T/bb" && gcc -O1 solutions/m08/bench.c -o "$T/bc" \
  && pass "bench.c builds (run it yourself: timing is not checked here)" || bad "bench.c"

echo "== Module 9: capstone test programs"
if command -v riscv64-linux-gnu-gcc >/dev/null && command -v qemu-riscv32 >/dev/null; then
  cp capstone/rv32-tests/*.c capstone/rv32-tests/*.h capstone/rv32-tests/build.sh "$T/"
  bash "$T/build.sh" 2>&1 | tail -7 > "$T/got.txt"
  diff -u capstone/rv32-tests/expected-output.txt "$T/got.txt" >/dev/null \
    && pass "rv32 test programs match expected-output.txt under QEMU" || bad "rv32 test programs"
else
  echo "SKIP  capstone programs (install gcc-riscv64-linux-gnu and qemu-user)"
fi

echo "== Course website"
if python3 -c "import markdown, pymdownx" 2>/dev/null; then
  python3 tools/build_site.py "$T/site.html" >/dev/null && cmp -s "$T/site.html" ../course.html \
    && pass "course.html is up to date with the Markdown files" || bad "course.html is out of date: run python3 course/tools/build_site.py"
else
  echo "SKIP  course.html check (pip install markdown pymdown-extensions)"
fi

echo "== Examples"
nasm -f elf64 ../examples/add.asm -o "$T/add.o" && ld "$T/add.o" -o "$T/add"
"$T/add"; [ $? -eq 8 ] && pass "examples/add.asm exits with 8" || bad "examples/add.asm"

[ $fail -eq 0 ] && echo "ALL PASSED" || { echo "SOME CHECKS FAILED"; exit 1; }
