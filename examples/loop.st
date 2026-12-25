// Count with a for loop and pick even and odd numbers.
for i in 0..5 {
    if i % 2 == 0 {
        print("even: {i}")
    } else {
        print("odd: {i}")
    }
}

let mut n: i32 = 3
while n > 0 {
    print("countdown {n}")
    n = n - 1
}
print("done")
