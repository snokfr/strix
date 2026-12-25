// Python-style functions: no type notes, indented bodies.
// Strix works out the types from the calls and from the return values.

def fib(n):
    if n < 2:
        return n
    return fib(n - 1) + fib(n - 2)

def greet(name):
    print("Hello, {name}!")

def sum_to(limit):
    total = 0
    for i in 1..=limit:
        total += i
    return total

def grade(score):
    if score >= 90:
        return "A"
    elif score >= 75:
        return "B"
    elif score >= 50:
        return "C"
    else:
        return "F"

greet("Ada")
print("fib(10) =", fib(10))
print("1 + 2 + ... + 100 =", sum_to(100))
for score in 45..=95:
    if score % 10 == 0:
        print(score, "->", grade(score))
