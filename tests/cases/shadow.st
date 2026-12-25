x = 1
if true {
    x = 2
    print("inner {x}")
}
print("outer {x}")
if true {
    x: i32 = 10
    x += 1
    print("shadow {x}")
}
print("after {x}")
