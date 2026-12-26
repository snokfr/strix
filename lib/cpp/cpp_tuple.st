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

// tuple_sum3_dec adds three decimal values.
fn tuple_sum3_dec(a: f64, b: f64, c: f64) -> f64:
    return a + b + c

// tuple_average3 gives the arithmetic mean of three decimal values.
fn tuple_average3(a: f64, b: f64, c: f64) -> f64:
    return (a + b + c) / 3.0

// tuple_span3 gives max - min for three integers.
fn tuple_span3(a: i32, b: i32, c: i32) -> i32:
    return tuple_max3(a, b, c) - tuple_min3(a, b, c)

// tuple_sorted3 returns the three values in ascending order as comma text.
fn tuple_sorted3(a: i32, b: i32, c: i32) -> str:
    x = a
    y = b
    z = c
    if x > y:
        t = x
        x = y
        y = t
    if y > z:
        t = y
        y = z
        z = t
    if x > y:
        t = x
        x = y
        y = t
    return str(x) + "," + str(y) + "," + str(z)

// tuple_rotate_left3 returns (b, c, a) as comma text.
fn tuple_rotate_left3(a: i32, b: i32, c: i32) -> str:
    return str(b) + "," + str(c) + "," + str(a)

// tuple_all_equal3 is true when all three integers are equal.
fn tuple_all_equal3(a: i32, b: i32, c: i32) -> bool:
    return a == b && b == c

// tuple_distinct_count3 counts how many distinct values are present (1..3).
fn tuple_distinct_count3(a: i32, b: i32, c: i32) -> i32:
    if a == b && b == c:
        return 1
    if a == b || a == c || b == c:
        return 2
    return 3

// tuple_wrap_index3 wraps any index into 0..2 (negative values wrap backward).
fn tuple_wrap_index3(index: i32) -> i32:
    idx = index % 3
    if idx < 0:
        idx += 3
    return idx
