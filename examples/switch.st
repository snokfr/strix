// switch: pick a block by value. Cases do not fall through.
// Run: strixc run examples/switch.st
fn day_name(day: i32) -> str {
    switch day {
        case 1 { return "Monday" }
        case 2 { return "Tuesday" }
        case 3 { return "Wednesday" }
        case 6, 7 { return "Weekend" }
        else { return "Some other day" }
    }
}

for d in 1..=7 {
    print(d, day_name(d))
}

color = "green"
switch color {
    case "red" { print("warm") }
    case "green", "blue" { print("cool") }
    else { print("unknown color") }
}
