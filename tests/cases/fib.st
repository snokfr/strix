fn fib(n: i32) -> i32 {
    a = 0
    b = 1
    i = 0
    while i < n {
        t = a + b
        a = b
        b = t
        i = i + 1
    }
    return a
}

fn describe(n: i32) {
    if n % 2 == 0 {
        print("{n} is even, fib = {fib(n)}")
    } else {
        print("{n} is odd, fib = {fib(n)}")
    }
}

for i in 0..6 {
    describe(i)
}

pi = 3.14159
ok = pi > 3.0 && f64(6) == 6.0
print("pi is {pi}, ok = {ok}")
