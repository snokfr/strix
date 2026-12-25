struct Point {
    x: i32
    x: i32
}
struct Bad {
    a: Bad
}
struct Empty {
}
p = Point { x: 1, z: 2 }
print(p.y)
print(Point { x: 1 })
