#include "sys.h"
static int data[] = {42, -7, 19, 0, 88, -100, 3, 3, 61, 25, -1, 7};
#define N (int)(sizeof data / sizeof data[0])
void _start(void) {
    for (int i = 1; i < N; i++) {               /* insertion sort */
        int v = data[i], j = i - 1;
        while (j >= 0 && data[j] > v) { data[j + 1] = data[j]; j--; }
        data[j + 1] = v;
    }
    for (int i = 0; i < N; i++) { print_num(data[i]); print(i < N - 1 ? " " : "\n"); }
    unsigned long checksum = 0;                 /* unsigned: wraps without undefined behaviour */
    for (int i = 0; i < N; i++) checksum = checksum * 31 + (unsigned long)data[i];
    print("checksum "); print_num((long)(checksum % 1000000)); print("\n");
    sys_exit(0);
}
