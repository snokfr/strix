name = "Ada"
age = 36
score = 9.5
ok = true
msg = "Name: {name}, age: {age}, score: {score}, ok: {ok}"
print(msg)
print("len", msg.len)
line = "{age} + {age} = {age + age}"
print(line)
print(age, "+", 1, "=", age + 1)
print("a", "b")
print("")
print()
greeting = "Hello, {name}!"
greeting += " Welcome."
print(greeting)
print("escaped braces: \{name\} stays")
print("tab\there")

text = "  Hello World  "
clean = trim(text)
print(clean)
print(clean.len, len(clean))
print(upper(clean))
print(lower(clean))
print(reverse("strix"))
print(repeat("ha", 3))
print(repeat("x", 0) + "!")
print(contains(clean, "World"), contains(clean, "world"))
print(starts_with(clean, "  Hell"), starts_with(clean, "World"))
print(ends_with(clean, "  "), ends_with(clean, "ld"))
print(index_of(clean, "o"), index_of(clean, "o W"), index_of(clean, "zzz"))
print(index_of("banana", "na"), index_of("banana", "a"))
print(str(42), str(-7), str(3.5), str(true), str(false), str("raw"))
print("str concat: " + str(age) + "!")
print("abc" < "abd", "abc" <= "abc", "b" > "a", "a" >= "b")
print("abc" == "abc", "abc" != "abc")
total = "n=" + str(age + 1)
print(total, total.len)
