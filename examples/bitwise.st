// Bitwise operators work on i32 and i64 values.
// & and | and ^ and ~ and << and >>
// Run: strixc run examples/bitwise.st
a = 12      // 1100 in bits
b = 10      // 1010 in bits
print("a & b  =", a & b)
print("a | b  =", a | b)
print("a ^ b  =", a ^ b)
print("~a     =", ~a)
print("a << 2 =", a << 2)
print("a >> 2 =", a >> 2)

// A small set of flags packed into one number.
read = 1
write = 2
run = 4
flags = 0
flags |= read
flags |= write
flags |= run
print("flags =", flags)
if (flags & read) != 0 {
    print("read is on")
}
flags &= ~run
if (flags & run) == 0 {
    print("run is off")
}
print("flags =", flags)
print("write flag is still on:", (flags & write) != 0)
