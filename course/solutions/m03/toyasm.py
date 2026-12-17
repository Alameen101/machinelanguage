#!/usr/bin/env python3
"""toyasm.py: a two-pass assembler for the toy CPU (Module 3 lab 3.6 reference solution).

Turns readable assembly into the 16 bytes that tools/toycpu.py runs.

    python3 toyasm.py program.asm             # print the bytes in binary
    python3 toyasm.py program.asm -o out.txt  # write a file for toycpu.py

Syntax, one instruction per line:
    label:  LDA total      ; labels name an address; ';' starts a comment
            LDI 7          ; numbers can be decimal, 0x.. hex or 0b.. binary
            ORG 13         ; continue placing bytes at address 13
    total:  DB 0           ; DB puts a raw data byte here
"""
import sys

OPCODES = {"NOP": 0, "LDA": 1, "ADD": 2, "SUB": 3, "STA": 4, "LDI": 5,
           "JMP": 6, "JZ": 7, "OUT": 14, "HLT": 15}
NEEDS_ARG = {"LDA", "ADD", "SUB", "STA", "LDI", "JMP", "JZ"}


def tokenize(text):
    """Yield (line_number, label, mnemonic, argument) for each source line."""
    for n, raw in enumerate(text.splitlines(), 1):
        line = raw.split(";")[0].strip()
        label = None
        if ":" in line:
            label, line = (s.strip() for s in line.split(":", 1))
        parts = line.split()
        op = parts[0].upper() if parts else None
        arg = parts[1] if len(parts) > 1 else None
        if len(parts) > 2:
            raise SyntaxError(f"line {n}: too many words: {raw.strip()}")
        yield n, label, op, arg


def number(text, labels, n):
    if text in labels:
        return labels[text]
    try:
        return int(text, 0)          # handles 12, 0x0C, 0b1100
    except ValueError:
        raise SyntaxError(f"line {n}: unknown label or number '{text}'") from None


def assemble(text):
    lines = list(tokenize(text))

    # Pass 1: work out the address of every label.
    labels, addr = {}, 0
    for n, label, op, arg in lines:
        if op == "ORG":
            addr = int(arg, 0)
        if label:
            if label in labels:
                raise SyntaxError(f"line {n}: label '{label}' defined twice")
            labels[label] = addr
        if op and op != "ORG":
            addr += 1

    # Pass 2: emit bytes, now that every label is known.
    mem, addr = [0] * 16, 0
    for n, label, op, arg in lines:
        if not op:
            continue
        if op == "ORG":
            addr = int(arg, 0)
            continue
        if addr > 15:
            raise SyntaxError(f"line {n}: program is larger than 16 bytes")
        if op == "DB":
            value = number(arg, labels, n)
            if not 0 <= value <= 255:
                raise SyntaxError(f"line {n}: DB value must be 0..255")
            mem[addr] = value
        elif op in OPCODES:
            operand = 0
            if op in NEEDS_ARG:
                if arg is None:
                    raise SyntaxError(f"line {n}: {op} needs an operand")
                operand = number(arg, labels, n)
                if not 0 <= operand <= 15:
                    raise SyntaxError(f"line {n}: operand must be 0..15")
            elif arg is not None:
                raise SyntaxError(f"line {n}: {op} takes no operand")
            mem[addr] = OPCODES[op] << 4 | operand
        else:
            raise SyntaxError(f"line {n}: unknown instruction '{op}'")
        addr += 1
    return mem


def listing(mem):
    return "\n".join(f"{v >> 4:04b} {v & 15:04b}  ; {i}" for i, v in enumerate(mem))


if __name__ == "__main__":
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    with open(sys.argv[1]) as f:
        try:
            out = listing(assemble(f.read()))
        except SyntaxError as e:
            raise SystemExit(f"error: {e}")
    if "-o" in sys.argv:
        with open(sys.argv[sys.argv.index("-o") + 1], "w") as f:
            f.write(out + "\n")
    else:
        print(out)
