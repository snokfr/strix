// Numbers: i32, f64, hex literals, casts, and precedence.
let a: i32 = 0xFF
let b: i32 = 10
print("{a} + {b} = {a + b}")
print("{a} / {b} = {a / b}")
print("{a} % {b} = {a % b}")

let x: f64 = 2.5
let y: f64 = f64(b) * 0.5
print("x * y = {x * y}")
print("as i32: {i32(x * y)}")
print("parentheses: {(a + b) * 2}")
