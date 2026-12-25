#include <stdio.h>
#include <stdint.h>

static int32_t collatz_len(int32_t n) {
    int32_t count = 0;
    while (n != 1) {
        if (n % 2 == 0) {
            n = n / 2;
        } else {
            n = 3 * n + 1;
        }
        count += 1;
    }
    return count;
}

int main(void) {
    int32_t best = 0;
    int32_t best_len = 0;
    for (int32_t i = 1; i < 100000; i++) {
        int32_t length = collatz_len(i);
        if (length > best_len) {
            best_len = length;
            best = i;
        }
    }
    printf("%d %d\n", best, best_len);
    return 0;
}
