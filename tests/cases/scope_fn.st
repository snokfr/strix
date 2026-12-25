fn helper(count: i64) -> i64 {
    return count
}

fn other(n: i32) -> i32 {
    return n + 1
}

// Top-level variables are separate from function parameters.
count = "text"
n = 7
print(helper(3000000000))
print(count)
print(other(n), n)
