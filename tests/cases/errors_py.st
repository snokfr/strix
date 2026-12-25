def bad_indent(n: i32) -> i32:
    if n > 0:
        return n
      return 0

def no_body(n: i32) -> i32:
    if n > 0:
    return n

def never_called(x):
    return x

def conflict(x):
    return x

def mixed_ret(n):
    if n > 0:
        return n
    return "none"

def badret(n):
    if n > 0:
        return "a"
    return n

elif flag:
    print("no if")

    print("top level indent")

print(conflict(1))
print(conflict("two"))
print(mixed_ret(1), badret(2))
