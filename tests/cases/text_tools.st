s = "Hello, Strix!"
print(char_at(s, 0), char_at(s, 7), char_at(s, -1) == "", char_at(s, 99) == "")
print(substr(s, 7, 5), substr(s, 0, 5), substr(s, 5, 100))
print(substr(s, -3, 2), substr(s, 2, 0) == "", substr(s, 999, 3) == "")
print(ord("A"), ord("a"), ord("0"), ord("") == 0)
print(chr(65), chr(122), chr(-1) == "", chr(300) == "")
print(parse_int("42"), parse_int("-17abc"), parse_int("  +8"), parse_int("abc"), parse_int("999999999999"))
print(parse_float("3.5"), parse_float("  -2.25x"), parse_float("nope"))
print(contains("hello", "ell"), !contains("hello", "xyz"), contains("hello", "xyz") == false)
print((3 < 5) != (5 < 3), (2 == 2) == (3 == 3), (4 > 2) == false)
print(("a" in "abc") == ("b" in "abc"), ("x" in "abc") != true)
print(parse_float("0x10"), parse_float("inf") == 0.0, parse_float("1e3"), parse_float("-2.5E-1"))

fn keep(x: i32, y: i32) -> i32:
    x = 1
    return y

print(keep(5, 7))
