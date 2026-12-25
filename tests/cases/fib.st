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

let pi: f64 = 3.14159
let ok: bool = pi > 3.0 && f64(6) == 6.0
print("pi is {pi}, ok = {ok}")
