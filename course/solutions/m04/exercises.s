# Module 4 solutions: RISC-V (RV64, Linux calling convention).
# Each function follows the standard calling convention:
#   arguments in a0, a1, ...; result in a0; ra = return address.
#
# Using RARS or Ripes (RV32)? These run unchanged except `factorial`,
# where you should use sw/lw and 4-byte stack slots instead of sd/ld and 8.

    .text

# int sum_array(int *a, int n)  ->  a[0] + ... + a[n-1]
    .globl sum_array
sum_array:
    li   t0, 0              # total = 0
1:  beqz a1, 2f             # while (n != 0)
    lw   t1, 0(a0)          #   t1 = *a
    add  t0, t0, t1         #   total += t1
    addi a0, a0, 4          #   a++  (an int is 4 bytes)
    addi a1, a1, -1         #   n--
    j    1b
2:  mv   a0, t0
    ret

# int max_array(int *a, int n)  (n >= 1)
    .globl max_array
max_array:
    lw   t0, 0(a0)          # best = a[0]
1:  addi a1, a1, -1
    beqz a1, 2f
    addi a0, a0, 4
    lw   t1, 0(a0)
    ble  t1, t0, 1b         # signed compare: skip if a[i] <= best
    mv   t0, t1
    j    1b
2:  mv   a0, t0
    ret

# long my_strlen(const char *s)
    .globl my_strlen
my_strlen:
    mv   t0, a0             # remember the start
1:  lbu  t1, 0(a0)          # load one byte
    beqz t1, 2f             # stop at the 0 byte
    addi a0, a0, 1
    j    1b
2:  sub  a0, a0, t0         # length = end - start
    ret

# long factorial(long n)  recursive, to practise the stack
    .globl factorial
factorial:
    li   t0, 1
    bgt  a0, t0, 1f         # if n > 1, recurse
    li   a0, 1              # else return 1
    ret
1:  addi sp, sp, -16        # make room for 2 saved values
    sd   ra, 8(sp)          # save our return address (the call below overwrites ra)
    sd   a0, 0(sp)          # save n
    addi a0, a0, -1
    call factorial          # a0 = factorial(n - 1)
    ld   t1, 0(sp)          # restore n
    mul  a0, a0, t1         # n * factorial(n - 1)
    ld   ra, 8(sp)
    addi sp, sp, 16
    ret

# void bubble_sort(int *a, int n)  ascending
    .globl bubble_sort
bubble_sort:
    addi a1, a1, -1         # passes = n - 1
1:  blez a1, 4f
    mv   t0, a0             # p = a
    mv   t1, a1             # comparisons left this pass
2:  lw   t2, 0(t0)
    lw   t3, 4(t0)
    ble  t2, t3, 3f         # already in order
    sw   t3, 0(t0)          # swap
    sw   t2, 4(t0)
3:  addi t0, t0, 4
    addi t1, t1, -1
    bnez t1, 2b
    addi a1, a1, -1
    j    1b
4:  ret

# Tell the linker this code does not need an executable stack.
    .section .note.GNU-stack,"",@progbits
