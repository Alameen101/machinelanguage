#include "sys.h"
/* Recursive on purpose: it exercises calls, the stack and many branches. */
static int fib(int n) { return n < 2 ? n : fib(n - 1) + fib(n - 2); }
void _start(void) {
    for (int i = 0; i <= 20; i++) { print_num(fib(i)); print(i < 20 ? " " : "\n"); }
    sys_exit(fib(10));            /* exit code 55 */
}
