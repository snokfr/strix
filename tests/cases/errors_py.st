fn bad_indent(n: i32) -> i32:
    if n > 0:
        return n
      return 0

fn no_body(n: i32) -> i32:
    if n > 0:
    return n

fn never_called(x):
    return x

fn conflict(x):
    return x

fn mixed_ret(n):
    if n > 0:
        return n
    return "none"

fn badret(n):
    if n > 0:
        return "a"
    return n

fn misaligned(a: i32) -> i32:
    if a > 0:
        print("pos")
      else:
        print("neg")
    return a

fn misaligned_elif(a: i32) -> i32:
    if a > 0:
        return 1
      elif a == 0:
        return 0
    return 2

elif flag:
    print("no if")

    print("top level indent")

print(conflict(1))
print(conflict("two"))
print(mixed_ret(1), badret(2))
print(misaligned(3), misaligned_elif(0))
