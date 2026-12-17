/* sys.h: the only "library" the capstone test programs use.
 * Two Linux system calls, made directly with ecall, so your emulator needs
 * to support just these:  a7 = 64 (write)  and  a7 = 93 (exit). */
static inline long sys3(long n, long a, long b, long c) {
    register long a0 __asm__("a0") = a;
    register long a1 __asm__("a1") = b;
    register long a2 __asm__("a2") = c;
    register long a7 __asm__("a7") = n;
    __asm__ volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a7) : "memory");
    return a0;
}
static inline void sys_exit(int code) { sys3(93, code, 0, 0); for (;;) {} }
static inline long sys_write(const char *s, long n) { return sys3(64, 1, (long)s, n); }

static long str_len(const char *s) { long n = 0; while (s[n]) n++; return n; }
static void print(const char *s) { sys_write(s, str_len(s)); }
static void print_num(long v) {
    char buf[24]; int i = 23; int neg = v < 0;
    unsigned long u = neg ? -(unsigned long)v : (unsigned long)v;
    buf[i] = 0;
    do { buf[--i] = '0' + u % 10; u /= 10; } while (u);
    if (neg) buf[--i] = '-';
    print(buf + i);
}
