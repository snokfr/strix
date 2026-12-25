end = 5
for i in 0..end {
    print("plain", i)
    end = 2
}

end2 = 5
for i in 0..end2 step 1 {
    print("step", i)
    end2 = 2
}

start = 0
for i in start..=3 {
    print("inc", i)
    start = 5
}
