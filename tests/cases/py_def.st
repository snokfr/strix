// Python-style functions: `def`, indented bodies, and no type notes.
def fib(n):
    if n < 2:
        return n
    return fib(n - 1) + fib(n - 2)

def double(x): return x * 2

def classify(n):
    if n < 0: return "negative"
    elif n == 0:
        return "zero"
    elif n < 10:
        return "small"
    else if n < 100:
        return "medium"
    else:
        return "large"

def sum_to(limit):
    total = 0
    for i in 1..=limit:
        total += i
    return total

def count_down(n):
    while n > 0:
        print("count", n)
        n -= 1

def day_kind(day):
    switch day:
        case 1, 2, 3, 4, 5:
            return "weekday"
        case 6, 7:
            kind = "weekend"
            return kind
        else:
            return "unknown"

def greet(name):
    print("Hello, {name}!")

def explicit(a: i32, b: i32) -> i32:
    return a * b

for i in 0..=8:
    print(i, fib(i))
print(double(21))
print(classify(-5), classify(0), classify(7), classify(42), classify(1000))
print(sum_to(10))
count_down(3)
print(day_kind(1), day_kind(6), day_kind(9))
greet("Ada")
print(explicit(6, 7))
