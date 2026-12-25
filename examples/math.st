// Numbers: whole and decimal numbers, hex literals, casts, built-ins, and precedence.
a = 0xFF
b = 10
print("{a} + {b} = {a + b}")
print("{a} / {b} = {a / b}")
print("{a} % {b} = {a % b}")

x = 2.5
y = x * 0.5
print("x * y = {x * y}")
print("as i32: {i32(x * y)}")
print("parentheses: {(a + b) * 2}")

big = 5000000000
print("big = {big}")

print("sqrt(9.0) = {sqrt(9.0)}, abs(-4) = {abs(-4)}, max(3, 8) = {max(3, 8)}")
