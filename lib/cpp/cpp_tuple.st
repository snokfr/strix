// cpp_tuple - fixed groups of three values
// Ported subset of C++ <tuple>.

fn tuple_sum3(a: i32, b: i32, c: i32) -> i32:
    return a + b + c

fn tuple_product3(a: i32, b: i32, c: i32) -> i32:
    return a * b * c

fn tuple_max3(a: i32, b: i32, c: i32) -> i32:
    m = a
    if b > m:
        m = b
    if c > m:
        m = c
    return m

fn tuple_min3(a: i32, b: i32, c: i32) -> i32:
    m = a
    if b < m:
        m = b
    if c < m:
        m = c
    return m

fn tuple_middle3(a: i32, b: i32, c: i32) -> i32:
    if a > b:
        t = a
        a = b
        b = t
    if b > c:
        t = b
        b = c
        c = t
    if a > b:
        t = a
        a = b
        b = t
    return b

fn tuple_compare3(a1: i32, a2: i32, a3: i32, b1: i32, b2: i32, b3: i32) -> i32:
    if a1 != b1:
        if a1 < b1:
            return -1
        return 1
    if a2 != b2:
        if a2 < b2:
            return -1
        return 1
    if a3 != b3:
        if a3 < b3:
            return -1
        return 1
    return 0
