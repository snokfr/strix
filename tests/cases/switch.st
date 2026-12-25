fn name_of(day: i32) -> str {
    switch day {
        case 1 { return "Monday" }
        case 2 { return "Tuesday" }
        case 6, 7 { return "Weekend" }
        else { return "Other day" }
    }
}

fn grade(score: i32) -> str {
    result = ""
    switch score {
        case 10 { result = "perfect" }
        case 8, 9 { result = "great" }
        case 5, 6, 7 { result = "ok" }
        else { result = "try again" }
    }
    return result
}

for d in 1..=7 {
    print(d, name_of(d))
}

print(grade(10), grade(9), grade(6), grade(1))

state = true
switch state {
    case true { print("light on") }
    case false { print("light off") }
}

word = "blue"
switch word {
    case "red" { print("warm") }
    case "blue", "green" { print("cool") }
    else { print("other") }
}

big = 3000000000
switch big {
    case 3000000000 { print("big match") }
    else { print("no match") }
}

pi = 3.5
switch pi {
    case 3.5 { print("half") }
    else { print("no") }
}

for i in 0..6 {
    switch i {
        case 1 { continue }
        case 5 { break }
        else { print("kept", i) }
    }
}

// No case matches and there is no else: nothing happens.
switch 42 {
    case 1 { print("one") }
}
// An empty switch is allowed.
switch 3 { }

for n in 0..5 {
    switch n * 2 {
        case 0, 2 { print("small", n) }
        case 4 { print("four") }
        else { print("large", n) }
    }
}
