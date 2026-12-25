// `break` leaves a loop early. `continue` jumps to the next round.
sum = 0
for i in 0..10 {
    if i == 3 {
        continue // skip 3
    }
    if i == 7 {
        break // stop before adding 7
    }
    sum += i
}
print("sum = {sum}")

// `0..=3` includes the end: 0, 1, 2, 3.
for i in 0..=3 {
    if i % 2 == 0 {
        continue
    }
    print("odd {i}")
}
