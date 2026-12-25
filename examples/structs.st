// Structs group named fields into one value.
struct Point {
    x: i32
    y: i32
}

struct Rect {
    top_left: Point,
    bottom_right: Point,
    label: str,
}

p = Point { x: 1, y: 2 }
p.x = 10
p.y += 5
print("point: ({p.x}, {p.y})")

r = Rect {
    top_left: Point { x: 0, y: 0 },
    bottom_right: Point { x: 3, y: 4 },
    label: "box",
}
area = (r.bottom_right.x - r.top_left.x) * (r.bottom_right.y - r.top_left.y)
print("{r.label} has area {area}")
