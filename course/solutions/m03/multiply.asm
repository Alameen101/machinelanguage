; multiply.asm: 3 × 4 with a loop, written for toyasm.py.
; Same program as the "Multiply 3 × 4" preset in index.html.
loop:   LDA product
        ADD x
        STA product
        LDA count
        SUB one
        STA count
        JZ  done
        JMP loop
done:   LDA product
        OUT
        HLT

        ORG 12
x:       DB 3
product: DB 0
count:   DB 4
one:     DB 1
