#!/usr/bin/env python3
"""toycpu.py: the toy 8-bit CPU from index.html, on the command line.

Write a program as 16 bytes in binary or hex, one per line (blank lines and
text after ';' are ignored), then run it:

    python3 toycpu.py program.txt          # run, print output
    python3 toycpu.py program.txt --trace  # show every instruction

Instruction format: top 4 bits = opcode, bottom 4 bits = operand.
    0000 NOP        do nothing
    0001 LDA addr   A = mem[addr]
    0010 ADD addr   A = A + mem[addr]   (wraps at 256)
    0011 SUB addr   A = A - mem[addr]   (wraps below 0)
    0100 STA addr   mem[addr] = A
    0101 LDI n      A = n (0..15)
    0110 JMP addr   PC = addr
    0111 JZ  addr   if A == 0: PC = addr
    1110 OUT        print A
    1111 HLT        stop
Unused opcodes behave like NOP.
"""
import sys

NAMES = {0: "NOP", 1: "LDA", 2: "ADD", 3: "SUB", 4: "STA", 5: "LDI",
         6: "JMP", 7: "JZ", 14: "OUT", 15: "HLT"}
HAS_ARG = {1, 2, 3, 4, 5, 6, 7}


def parse(text):
    mem = []
    for line in text.splitlines():
        tok = line.split(";")[0].replace(" ", "").replace("_", "")
        if not tok:
            continue
        if tok.lower().startswith("0x"):
            mem.append(int(tok, 16))
        elif set(tok) <= {"0", "1"} and len(tok) == 8:
            mem.append(int(tok, 2))
        else:
            mem.append(int(tok, 16) if len(tok) <= 2 else int(tok, 2))
    if len(mem) > 16:
        raise SystemExit(f"program has {len(mem)} bytes; memory holds 16")
    return mem + [0] * (16 - len(mem))


def disasm(byte):
    op, arg = byte >> 4, byte & 15
    name = NAMES.get(op, "NOP")
    return f"{name} {arg}" if op in HAS_ARG else name


def run(mem, trace=False, limit=1000):
    mem = list(mem)
    pc = a = steps = 0
    out = []
    while steps < limit:
        ir = mem[pc]
        op, x = ir >> 4, ir & 15
        if trace:
            print(f"PC={pc:2}  IR={ir:08b}  {disasm(ir):7}  A={a}")
        pc = (pc + 1) & 15
        steps += 1
        if op == 1: a = mem[x]
        elif op == 2: a = (a + mem[x]) & 255
        elif op == 3: a = (a - mem[x]) & 255
        elif op == 4: mem[x] = a
        elif op == 5: a = x
        elif op == 6: pc = x
        elif op == 7 and a == 0: pc = x
        elif op == 14: out.append(a)
        elif op == 15: return out, steps, True
    return out, steps, False


if __name__ == "__main__":
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    with open(sys.argv[1]) as f:
        program = parse(f.read())
    out, steps, halted = run(program, trace="--trace" in sys.argv)
    print("output:", " ".join(map(str, out)) or "(none)")
    print(f"{steps} instructions, " + ("halted" if halted else "stopped at the step limit (infinite loop?)"))
