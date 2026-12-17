// add.c: the same idea in C, so you can see what a compiler produces.
//
//   gcc -O1 -c add.c -o add_c.o
//   objdump -d -M intel add_c.o
//
// Or paste this into https://godbolt.org to see the assembly live.
int add(void) {
    int x = 5 + 3;
    return x;
}

int add_args(int a, int b) {
    return a + b;
}
