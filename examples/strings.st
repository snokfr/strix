// Text values: join with +, compare with == and !=, read .len, print directly.
first = "Hello"
second = "World"
greeting = first + ", " + second + "!"
print(greeting)
print("length: {greeting.len}")

print(greeting == "Hello, World!")
greeting += " Bye"
print(greeting)
