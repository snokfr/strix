// Count with a for loop and pick even and odd numbers.
// `0..5` means: start at 0, stop before 5 -> 0, 1, 2, 3, 4.
for i in 0..5 {
    if i % 2 == 0 {
        print("even: {i}")
    } else {
        print("odd: {i}")
    }
}

// `while` repeats as long as the condition is true.
n = 3
while n > 0 {
    print("countdown {n}")
    n -= 1
}
print("done")
