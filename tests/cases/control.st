i = 0
while i < 3 {
    print("w {i}")
    i = i + 1
}

for j in 1..4 {
    if j == 2 {
        print("two")
    } else if j == 3 {
        print("three")
    } else {
        print("one")
    }
}

limit = 3
flag = limit > 2 && limit != 10 || false
if flag && !(limit > 5) {
    print("flags ok: {flag}")
}

for k in 3..3 {
    print("never")
}
print("end")
