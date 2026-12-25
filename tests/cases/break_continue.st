sum = 0
for i in 0..10 {
    if i == 3 {
        continue
    }
    if i == 7 {
        break
    }
    sum += i
}
print("sum = {sum}")

n = 0
while true {
    n += 1
    if n % 2 == 0 {
        continue
    }
    if n > 7 {
        break
    }
    print("odd {n}")
}
print("n = {n}")
