fn collatz_len(n: i32) -> i32:
    count = 0
    while n != 1:
        if n % 2 == 0:
            n = n / 2
        else:
            n = 3 * n + 1
        count += 1
    return count

best = 0
best_len = 0
for i in 1..100000:
    length = collatz_len(i)
    if length > best_len:
        best_len = length
        best = i
print(best, best_len)
