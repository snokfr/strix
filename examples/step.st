// for ranges with a step. A negative step counts down.
// Run: strixc run examples/step.st
for i in 0..10 step 2 {
    print("up", i)
}

for i in 10..=0 step -2 {
    print("down", i)
}

// Count the even numbers from 1 to 20.
count = 0
for i in 1..=20 step 2 {
    count += 1
}
print("even numbers:", count)
