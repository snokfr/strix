// Arrays hold values of one type. `.len` gives the count.
nums = [10, 20, 30, 40]
print("count: {nums.len}, first: {nums[0]}, last: {nums[nums.len - 1]}")

nums[1] = 25
nums[2] += 5

total = 0
for n in nums {
    total += n
    print("item {n}, running total {total}")
}
print("total = {total}")

names = ["ann", "bob"]
print("{names[0]} and {names[1]}")
