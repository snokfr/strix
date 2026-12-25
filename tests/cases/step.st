for i in 0..10 step 2 { print(i) }
for i in 1..=9 step 2 { print(i) }
for i in 5..0 step -1 { print(i) }
for i in 10..=0 step -5 { print(i) }

start = 0
end = 20
stepBy = 5
for i in start..end step stepBy { print("by", i) }

text = ""
for i in 0..3 {
    for j in 0..3 step 2 {
        text += "{i}{j} "
    }
}
print(text)

count = 0
for i in 0..100 step 3 {
    if i > 10 { break }
    count += 1
}
print("count", count)

for i in 4..=0 step -2 {
    if i == 2 { continue }
    print("down", i)
}
