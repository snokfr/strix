// statistics - mean, spread, middle, and order statistics.
// Ported subset of Python's statistics library. The series calls take
// comma-separated decimal numbers, like "1,2,3,4" (spaces and empty fields
// are ignored). The old *3 calls are kept for compatibility.

fn mean3(a: f64, b: f64, c: f64) -> f64:
    return (a + b + c) / 3.0

fn variance3(a: f64, b: f64, c: f64) -> f64:
    m = mean3(a, b, c)
    sq = (a - m) * (a - m) + (b - m) * (b - m) + (c - m) * (c - m)
    return sq / 3.0

fn stddev3(a: f64, b: f64, c: f64) -> f64:
    return sqrt(variance3(a, b, c))

fn median3(a: f64, b: f64, c: f64) -> f64:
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

fn range3(a: f64, b: f64, c: f64) -> f64:
    return max(a, max(b, c)) - min(a, min(b, c))

fn _parse(text: str) -> str:
    return trim(text)

// _field_at gives the index-th non-empty CSV field, or "" when past the end.
fn _field_at(text: str, index: i32) -> str:
    s = text + ","
    cur = 0
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == ",":
            part = trim(substr(s, start, i - start))
            if part != "":
                if cur == index:
                    return part
                cur += 1
            start = i + 1
    return ""

fn value_count(text: str) -> i32:
    s = text + ","
    total = 0
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == ",":
            if trim(substr(s, start, i - start)) != "":
                total += 1
            start = i + 1
    return total

fn _value_at(text: str, index: i32) -> f64:
    return parse_float(_field_at(text, index))

// mean is the arithmetic mean of the values in the CSV text.
fn mean(text: str) -> f64:
    n = value_count(text)
    if n == 0:
        return 0.0
    total = 0.0
    for i in 0..n:
        total = total + _value_at(text, i)
    return total / f64(n)

fn fmean(text: str) -> f64:
    return mean(text)

fn geometric_mean(text: str) -> f64:
    n = value_count(text)
    if n == 0:
        return 0.0
    total = 0.0
    for i in 0..n:
        v = _value_at(text, i)
        if v <= 0.0:
            return 0.0
        total = total + log(v)
    return exp(total / f64(n))

fn harmonic_mean(text: str) -> f64:
    n = value_count(text)
    if n == 0:
        return 0.0
    total = 0.0
    for i in 0..n:
        v = _value_at(text, i)
        if v == 0.0:
            return 0.0
        total = total + 1.0 / v
    return f64(n) / total

// _kth_smallest returns the 0-based k-th value in sorted order without an array.
fn _kth_smallest(text: str, k: i32) -> f64:
    n = value_count(text)
    for i in 0..n:
        x = _value_at(text, i)
        less = 0
        equal = 0
        for j in 0..n:
            y = _value_at(text, j)
            if y < x:
                less += 1
            if y == x:
                equal += 1
        if k >= less && k < less + equal:
            return x
    return 0.0

fn median(text: str) -> f64:
    n = value_count(text)
    if n == 0:
        return 0.0
    if n % 2 == 1:
        return _kth_smallest(text, n / 2)
    a = _kth_smallest(text, n / 2 - 1)
    b = _kth_smallest(text, n / 2)
    return (a + b) / 2.0

fn mode(text: str) -> f64:
    n = value_count(text)
    if n == 0:
        return 0.0
    best = _value_at(text, 0)
    best_count = 0
    for i in 0..n:
        x = _value_at(text, i)
        c = 0
        for j in 0..n:
            if _value_at(text, j) == x:
                c += 1
        if c > best_count:
            best_count = c
            best = x
    return best

// variance is the sample variance (divides by n - 1); pvariance is the
// population variance (divides by n). Both give 0 for lists too short.
fn variance(text: str) -> f64:
    n = value_count(text)
    if n < 2:
        return 0.0
    m = mean(text)
    total = 0.0
    for i in 0..n:
        d = _value_at(text, i) - m
        total = total + d * d
    return total / f64(n - 1)

fn pvariance(text: str) -> f64:
    n = value_count(text)
    if n < 1:
        return 0.0
    m = mean(text)
    total = 0.0
    for i in 0..n:
        d = _value_at(text, i) - m
        total = total + d * d
    return total / f64(n)

fn stdev(text: str) -> f64:
    return sqrt(variance(text))

fn pstdev(text: str) -> f64:
    return sqrt(pvariance(text))

fn range_span(text: str) -> f64:
    n = value_count(text)
    if n == 0:
        return 0.0
    lo = _value_at(text, 0)
    hi = lo
    for i in 1..n:
        v = _value_at(text, i)
        if v < lo:
            lo = v
        if v > hi:
            hi = v
    return hi - lo

// quantile returns the linearly interpolated quantile for p from 0.0 to 1.0.
fn quantile(text: str, p: f64) -> f64:
    n = value_count(text)
    if n == 0:
        return 0.0
    if p < 0.0:
        p = 0.0
    if p > 1.0:
        p = 1.0
    if n == 1:
        return _value_at(text, 0)
    pos = p * f64(n - 1)
    lo = i32(floor(pos))
    hi = lo + 1
    if hi >= n:
        return _kth_smallest(text, n - 1)
    frac = pos - f64(lo)
    return _kth_smallest(text, lo) * (1.0 - frac) + _kth_smallest(text, hi) * frac

fn sum_values(text: str) -> f64:
    n = value_count(text)
    total = 0.0
    for i in 0..n:
        total = total + _value_at(text, i)
    return total

fn min_value(text: str) -> f64:
    n = value_count(text)
    if n == 0:
        return 0.0
    lo = _value_at(text, 0)
    for i in 1..n:
        v = _value_at(text, i)
        if v < lo:
            lo = v
    return lo

fn max_value(text: str) -> f64:
    n = value_count(text)
    if n == 0:
        return 0.0
    hi = _value_at(text, 0)
    for i in 1..n:
        v = _value_at(text, i)
        if v > hi:
            hi = v
    return hi

fn count_above(text: str, threshold: f64) -> i32:
    n = value_count(text)
    total = 0
    for i in 0..n:
        if _value_at(text, i) > threshold:
            total += 1
    return total

fn count_below(text: str, threshold: f64) -> i32:
    n = value_count(text)
    total = 0
    for i in 0..n:
        if _value_at(text, i) < threshold:
            total += 1
    return total

fn midrange(text: str) -> f64:
    if value_count(text) == 0:
        return 0.0
    return (min_value(text) + max_value(text)) / 2.0

fn coefficient_of_variation(text: str) -> f64:
    m = mean(text)
    if m == 0.0:
        return 0.0
    return stdev(text) / abs(m)

fn z_score(value: f64, text: str) -> f64:
    sd = stdev(text)
    if sd == 0.0:
        return 0.0
    return (value - mean(text)) / sd
