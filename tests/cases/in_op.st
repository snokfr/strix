nums = [10, 20, 30]
print(5 in nums, 20 in nums)
print(5 in [5, 6], 7 in [5, 6])
print("ell" in "hello", "xyz" in "hello")
print("" in "hello")
flag = true
bools = [true, false]
print(flag in bools)
words = ["red", "green"]
print("green" in words, "blue" in words)
print("a" in ["a", "b"], "c" in ["a", "b"])
bigs = [3000000000, 5]
print(3000000000 in bigs, 1 in bigs)
mixed = [3000000000, -1]
print(mixed[1], -1 in mixed, mixed[0] + -2)
floats = [1.5, 2.5]
print(2.5 in floats, 2.0 in floats)
for i in 0..4 {
    print(i, i in [1, 2, 3])
}
name = "Ada"
print(name in "Ada Lovelace")
print(!("zz" in "hello"))
