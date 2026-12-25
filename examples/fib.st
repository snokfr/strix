// Fibonacci with a function, a for loop, and a while loop.
fn fib(n: i32) -> i32 {
    a = 0
    b = 1
    i = 0
    while i < n {
        t = a + b
        a = b
        b = t
        i += 1
    }
    return a
}

limit = 5

for i in 0..limit {
    if i % 2 == 0 {
        print("even: {i}, fib = {fib(i)}")
    } else {
        print("odd: {i}, fib = {fib(i)}")
    }
}

pi = 3.14159
ok = pi > 3.0 && f64(limit) == 5.0
print("pi is {pi}, ok = {ok}")
