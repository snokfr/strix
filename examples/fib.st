// Fibonacci with a function, a for loop, and a while loop.
fn fib(n: i32) -> i32 {
    let mut a: i32 = 0
    let mut b: i32 = 1
    let mut i: i32 = 0
    while i < n {
        let t: i32 = a + b
        a = b
        b = t
        i = i + 1
    }
    return a
}

let limit: i32 = 5

for i in 0..limit {
    if i % 2 == 0 {
        print("even: {i}, fib = {fib(i)}")
    } else {
        print("odd: {i}, fib = {fib(i)}")
    }
}

let pi: f64 = 3.14159
let ok: bool = pi > 3.0 && f64(limit) == 5.0
print("pi is {pi}, ok = {ok}")
