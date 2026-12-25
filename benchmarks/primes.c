#include <stdio.h>
#include <stdint.h>
#include <stdbool.h>

static bool is_prime(int32_t n) {
    if (n < 2) {
        return false;
    }
    if (n % 2 == 0) {
        return n == 2;
    }
    int32_t d = 3;
    while (d * d <= n) {
        if (n % d == 0) {
            return false;
        }
        d += 2;
    }
    return true;
}

int main(void) {
    int32_t count = 0;
    for (int32_t i = 2; i < 200000; i++) {
        if (is_prime(i)) {
            count += 1;
        }
    }
    printf("%d\n", count);
    return 0;
}
