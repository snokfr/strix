// Types are worked out from the calls and from the return values.
struct Point {
    x: i32
    y: i32
}

// A call may come before the `fn` that it calls.
print(add(2, 3))

fn add(a, b):
    return a + b

fn addf(a, b):
    return a + b

fn shout(text):
    return upper(text) + "!"

fn norm(p):
    return sqrt(f64(p.x) * f64(p.x) + f64(p.y) * f64(p.y))

fn average(a, b):
    return (a + b) / 2.0

fn nothing(msg):
    print("note:", msg)

fn is_even(n):
    if n == 0:
        return true
    return is_odd(n - 1)

fn is_odd(n):
    if n == 0:
        return false
    return is_even(n - 1)

fn pick(flag):
    if flag:
        return "yes"
    return "no"

fn double_it(v):
    return v * 2

fn quadratic(x):
    return double_it(double_it(x))

fn biggest(a, b):
    return max(a, b)

fn show(a, b):
    print(a, b)

fn show2(a, b):
    print(a, b)

big: i64 = 3000000000
print(add(big, 1), add(3000000000, 2))
print(addf(1.5, 2.5))
print(shout("hey"))
plot = Point { x: 3, y: 4 }
print(norm(plot))
print(average(1.5, 2.5), average(2.0, 4.0))
nothing("done")
print(is_even(8), is_odd(8), pick(true), pick(false))
print(double_it(7), quadratic(3), biggest(9, 4))

// A small literal next to an i64 value fits i64, but a parameter that also
// gets a real i32 value stays i32.
n = 5
show(1, big)
show(n, 2)
show2(big, 1)
show2(2, n)
