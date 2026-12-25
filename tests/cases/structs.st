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
print("p = ({p.x}, {p.y})")
p.x = 10
p.y += 5
q = p
q.x = 99
print("p = ({p.x}, {p.y}), q = ({q.x}, {q.y})")

origin: Point = Point { x: 0, y: 0 }
print("origin {origin.x}")

r = Rect {
    top_left: Point { x: 0, y: 0 },
    bottom_right: Point { x: 3, y: 4 },
    label: "box",
}
area = (r.bottom_right.x - r.top_left.x) * (r.bottom_right.y - r.top_left.y)
print("{r.label}: area {area}, from ({r.top_left.x}, {r.top_left.y})")
r.bottom_right.y = 10
print("new y {r.bottom_right.y}")
