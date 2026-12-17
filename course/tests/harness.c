/* harness.c: checks the Module 4 (RISC-V) and Module 5 (x86-64) solutions.
 * Built once against each, by tests/run_all.sh. */
#include <stdio.h>

int  sum_array(const int *a, int n);
int  max_array(const int *a, int n);
long my_strlen(const char *s);
long factorial(long n);
void bubble_sort(int *a, int n);

static int fails = 0;
#define CHECK(name, got, want) do { long g = (got), w = (want); \
    printf("%-12s %s (got %ld, want %ld)\n", name, g == w ? "ok  " : "FAIL", g, w); \
    if (g != w) fails++; } while (0)

int main(void) {
    int a[] = {4, -2, 17, 9, 0, 3};
    CHECK("sum_array", sum_array(a, 6), 31);
    CHECK("sum empty", sum_array(a, 0), 0);
    CHECK("max_array", max_array(a, 6), 17);
    int neg[] = {-5, -9, -1};
    CHECK("max neg", max_array(neg, 3), -1);
    CHECK("my_strlen", my_strlen("machine"), 7);
    CHECK("strlen 0", my_strlen(""), 0);
    CHECK("factorial", factorial(10), 3628800);
    CHECK("fact 1", factorial(1), 1);
    int s[] = {5, 1, 4, -3, 2, 2};
    bubble_sort(s, 6);
    int want[] = {-3, 1, 2, 2, 4, 5}, ok = 1;
    for (int i = 0; i < 6; i++) ok &= s[i] == want[i];
    CHECK("bubble_sort", ok, 1);
    printf(fails ? "%d FAILED\n" : "all passed\n", fails);
    return fails != 0;
}
