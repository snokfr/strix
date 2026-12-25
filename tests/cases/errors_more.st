struct Point {
    x: i32
    y: i32
}

x = 1
switch x {
    case "a" { print("no") }
}
arr = [1, 2]
switch arr {
    case 1 { print("no") }
}
switch x {
    default { print("no") }
}
for i in 0..10 step 0 { print(i) }
for i in 0..10 step -0 { print(i) }
for i in 0..10 step 2.0 { print(i) }
print(1 in "abc")
print("a" in [1, 2])
print(1 in 5)
print(1.5 & 2.5)
print(1 & 2.0)
z = 2.5
print(~z)
print(upper(5))
print(repeat("a", "b"))
print(pow(1, 2.0))
print(floor(1))
print(str(arr))
print(len(x))
print(contains("a", 1))
print(read_line(1))
pts = [Point { x: 1, y: 2 }]
print(1 in pts)
picked = "x"
bad = "number: {picked + 1}"
items = [1, 2]
msg = "items: {items}"
