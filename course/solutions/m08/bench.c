/* bench.c: three experiments that show the CPU's hidden machinery (Module 8).
 *
 * Build it twice and compare experiment 1:
 *
 *   gcc -O1 -fno-if-conversion -fno-if-conversion2 bench.c -o bench_branch && ./bench_branch
 *   gcc -O1 bench.c -o bench_cmov && ./bench_cmov
 *
 * The first build keeps a real conditional jump in sum_big. In the second, GCC
 * replaces it with a conditional move (cmovg), so there is no branch to
 * mispredict and sorting no longer helps. Check with:
 *   objdump -d -M intel bench_cmov | grep -A16 '<sum_big>:'
 * Higher levels (-O2, -O3) may also vectorize the loops and hide the effects.
 */
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define N (1 << 24)          /* 16M ints = 64 MiB: much bigger than any cache */
#define ROWS 4096
#define COLS 4096

static double now(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return t.tv_sec + t.tv_nsec * 1e-9;
}

static int cmp(const void *a, const void *b) { return *(const int *)a - *(const int *)b; }

/* 1. Branch prediction: the same work on the same values, only the order differs. */
static long __attribute__((noinline)) sum_big(const int *a, int n) {
    long s = 0;
    for (int i = 0; i < n; i++)
        if (a[i] >= 128) s += a[i];     /* unpredictable if a[] is random */
    return s;
}

/* 2. Caches: identical arithmetic, different memory order. */
static long __attribute__((noinline)) by_rows(const int *m) {
    long s = 0;
    for (int r = 0; r < ROWS; r++)
        for (int c = 0; c < COLS; c++) s += m[r * COLS + c];   /* consecutive addresses */
    return s;
}
static long __attribute__((noinline)) by_cols(const int *m) {
    long s = 0;
    for (int c = 0; c < COLS; c++)
        for (int r = 0; r < ROWS; r++) s += m[r * COLS + c];   /* jumps 16 KiB each step */
    return s;
}

/* 3. Dependency chains: one accumulator vs. four independent ones. */
static double __attribute__((noinline)) chain1(const double *x, int n) {
    double s = 0;
    for (int i = 0; i < n; i++) s += x[i];   /* each add waits for the previous one */
    return s;
}
static double __attribute__((noinline)) chain4(const double *x, int n) {
    double s0 = 0, s1 = 0, s2 = 0, s3 = 0;
    for (int i = 0; i < n; i += 4) { s0 += x[i]; s1 += x[i+1]; s2 += x[i+2]; s3 += x[i+3]; }
    return (s0 + s1) + (s2 + s3);
}

int main(void) {
    int *a = malloc(N * sizeof *a);
    srand(1);
    for (int i = 0; i < N; i++) a[i] = rand() % 256;

    double t0 = now(); long r1 = sum_big(a, N); double t_rand = now() - t0;
    qsort(a, N, sizeof *a, cmp);
    t0 = now(); long r2 = sum_big(a, N); double t_sort = now() - t0;
    printf("1. branch, random order : %6.1f ms\n", t_rand * 1e3);
    printf("   branch, sorted order : %6.1f ms   (%.1fx faster, same result: %s)\n",
           t_sort * 1e3, t_rand / t_sort, r1 == r2 ? "yes" : "NO");

    t0 = now(); long s1 = by_rows(a); double t_r = now() - t0;
    t0 = now(); long s2 = by_cols(a); double t_c = now() - t0;
    printf("2. matrix by rows       : %6.1f ms\n", t_r * 1e3);
    printf("   matrix by columns    : %6.1f ms   (%.1fx slower, same result: %s)\n",
           t_c * 1e3, t_c / t_r, s1 == s2 ? "yes" : "NO");

    int m = 1 << 16;                         /* 512 KiB of doubles: stays in the L2 cache */
    double *x = malloc(m * sizeof *x);
    for (int i = 0; i < m; i++) x[i] = 1.0;
    double best1 = 1e9, best4 = 1e9, c1 = 0, c4 = 0;
    for (int k = 0; k < 200; k++) {          /* repeat and keep the best time */
        t0 = now(); c1 = chain1(x, m); double d = now() - t0; if (d < best1) best1 = d;
        t0 = now(); c4 = chain4(x, m); d = now() - t0; if (d < best4) best4 = d;
    }
    printf("3. one accumulator      : %6.3f ms\n", best1 * 1e3);
    printf("   four accumulators    : %6.3f ms   (%.1fx faster, same result: %s)\n",
           best4 * 1e3, best1 / best4, c1 == c4 ? "yes" : "NO");
    free(a); free(x);
    return 0;
}
