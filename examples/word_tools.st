// Strings as values: {expr} parts, text functions, and print with many values.
// Run: strixc run examples/word_tools.st
name = "Ada"
words = 4
sentence = "Hello, {upper(name)}! This line has {words + 1} words."
print(sentence)
print("length:", sentence.len)

raw = "  Strix is simple  "
clean = trim(raw)
print("[" + clean + "]")
print("upper:", upper(clean))
print("lower:", lower(clean))
print("reversed:", reverse("strix"))
print("repeat:", repeat("ab", 3))

if "simple" in clean {
    print("yes, the word simple is in the text")
}

print("starts with Strix:", starts_with(clean, "Strix"))
print("ends with simple:", ends_with(clean, "simple"))
print("position of simple:", index_of(clean, "simple"))
print("two plus three =", str(2 + 3))
