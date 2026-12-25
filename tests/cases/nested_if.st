// Nested if/else binding, elif chains, and switch arms with indentation.
def f(a, b):
    if a:
        if b:
            print("both")
    else:
        print("no a")
    return 0

def grade(a, b, c):
    if a:
        return 1
    elif b:
        if c:
            return 2
    return 3

def choose(a, b, c):
    if a:
        return 1
    elif b:
        if c:
            return 2
    else:
        return 4
    return 5

def braced(a, b):
    if a {
        if b {
            print("b")
        }
    } else {
        print("not a")
    }
    return 0

def day(x, y):
    switch x:
        case 1:
            if y:
                print("one yes")
        else:
            print("other")
    return 0

print(f(true, false), f(true, true), f(false, false))
print(grade(false, true, true), grade(false, false, false))
print(choose(false, false, false), choose(false, true, false))
print(braced(true, false), braced(false, false))
day(1, false)
day(1, true)
day(2, false)
