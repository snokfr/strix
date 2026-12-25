nums = [10, 20, 30]
print("len {nums.len} first {nums[0]} last {nums[nums.len - 1]}")
nums[1] = 25
nums[2] += 5
total = 0
for n in nums {
    total += n
}
print("total {total}")
print("items {[1, 2, 3][1]} {[4, 5, 6].len}")

flags: [bool] = [true, false]
names = ["ann", "bob"]
print("{flags[0]} {names[1]} {names.len}")
