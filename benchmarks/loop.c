#include <stdio.h>
#include <stdint.h>

int main(void) {
    int64_t total = 0;
    for (int32_t i = 1; i < 20000001; i++) {
        total += (int64_t)(i % 1000);
    }
    printf("%lld\n", (long long)total);
    return 0;
}
