a = 12
b = 10
print(a & b, a | b, a ^ b, a << 2, a >> 2, ~a)
print(a, b)

flags = 0
flags |= 1
flags |= 4
flags |= 8
flags &= 13
print("flags", flags)
flags ^= 1
print("flags", flags)

big: i64 = 1
big <<= 40
print(big, big >> 38)
big |= 3
print(big, ~big)

mask = 0
x = 255
while x > 0 {
    mask = mask ^ x
    x = x >> 1
}
print("mask", mask)

// Precedence: shift is lower than +, and & is lower than ==.
print(1 + 2 << 1, 1 << 3 == 8, 1 | 2 & 0)
