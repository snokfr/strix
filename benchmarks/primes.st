fn is_prime(n: i32) -> bool:
    if n < 2:
        return false
    if n % 2 == 0:
        return n == 2
    d = 3
    while d * d <= n:
        if n % d == 0:
            return false
        d += 2
    return true

count = 0
for i in 2..200000:
    if is_prime(i):
        count += 1
print(count)
