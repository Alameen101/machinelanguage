#!/usr/bin/env bash
# build.sh: compile the capstone test programs to RV32IM Linux ELF files.
# Needs: sudo apt install gcc-riscv64-linux-gnu   (qemu-user to compare with a reference)
set -e
cd "$(dirname "$0")"
CFLAGS="-march=rv32im -mabi=ilp32 -O1 -nostdlib -static -ffreestanding -fno-pic -Wl,--build-id=none -Wl,--no-relax"
for p in hello fib sort; do
  riscv64-linux-gnu-gcc $CFLAGS "$p.c" -o "$p.elf"
  echo "built $p.elf ($(stat -c %s "$p.elf") bytes)"
done
echo
echo "Reference run under QEMU (your emulator must print exactly the same):"
for p in hello fib sort; do
  if command -v qemu-riscv32 >/dev/null; then
    code=0; qemu-riscv32 "./$p.elf" || code=$?; echo "  [$p exit code: $code]"
  fi
done
