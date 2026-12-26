// rapidfuzz - fast similarity scores between short texts
// Ported subset of Python's rapidfuzz library.

fn lev_rec(a: str, b: str, i: i32, j: i32) -> i32:
    if i == len(a):
        return len(b) - j
    if j == len(b):
        return len(a) - i
    if char_at(a, i) == char_at(b, j):
        return lev_rec(a, b, i + 1, j + 1)
    sub = lev_rec(a, b, i + 1, j + 1)
    dele = lev_rec(a, b, i + 1, j)
    ins = lev_rec(a, b, i, j + 1)
    best = sub
    if dele < best:
        best = dele
    if ins < best:
        best = ins
    return 1 + best

fn distance(a: str, b: str) -> i32:
    n = len(a)
    m = len(b)
    if n == 0:
        return m
    if m == 0:
        return n
    if n > 60 || m > 60:
        return lev_rec(a, b, 0, 0)
    pv = (i64(1) << i64(n)) - i64(1)
    mv = i64(0)
    score = n
    last = i64(1) << i64(n - 1)
    for j in 0..m:
        c = char_at(b, j)
        eq = i64(0)
        for i in 0..n:
            if char_at(a, i) == c:
                eq = eq | (i64(1) << i64(i))
        xv = eq | mv
        xh = (((eq & pv) + pv) ^ pv) | eq
        ph = mv | (~(xh | pv))
        mh = pv & xh
        if (ph & last) != 0:
            score += 1
        if (mh & last) != 0:
            score -= 1
        ph = (ph << i64(1)) | i64(1)
        mh = mh << i64(1)
        pv = mh | (~(xv | ph))
        mv = ph & xv
    return score

fn ratio(a: str, b: str) -> f64:
    n = len(a)
    m = len(b)
    if n == 0 && m == 0:
        return 1.0
    return 1.0 - f64(distance(a, b)) / f64(max(n, m))

fn partial_ratio(a: str, b: str) -> f64:
    n = len(a)
    m = len(b)
    if n == 0 && m == 0:
        return 1.0
    if n == 0 || m == 0:
        return 0.0
    short = a
    long = b
    if m < n:
        short = b
        long = a
    best = 0.0
    span = len(short)
    for i in 0..len(long) - span + 1:
        score = ratio(short, substr(long, i, span))
        if score > best:
            best = score
    return best

fn zeros(k: i32) -> str:
    out = ""
    for i in 0..k:
        out = out + "0"
    return out

fn mark_at(s: str, idx: i32) -> str:
    if idx < 0 || idx >= len(s):
        return s
    return substr(s, 0, idx) + "1" + substr(s, idx + 1, len(s) - idx - 1)

fn jaro(a: str, b: str) -> f64:
    n = len(a)
    m = len(b)
    if n == 0 && m == 0:
        return 1.0
    if n == 0 || m == 0:
        return 0.0
    reach = max(n, m) / 2 - 1
    if reach < 0:
        reach = 0
    am = zeros(n)
    bm = zeros(m)
    matches = 0
    for i in 0..n:
        lo = i - reach
        if lo < 0:
            lo = 0
        hi = i + reach + 1
        if hi > m:
            hi = m
        for j in lo..hi:
            if char_at(bm, j) == "0" && char_at(a, i) == char_at(b, j):
                am = mark_at(am, i)
                bm = mark_at(bm, j)
                matches += 1
                break
    if matches == 0:
        return 0.0
    wrong = 0
    k = 0
    for i in 0..n:
        if char_at(am, i) == "1":
            while k < m && char_at(bm, k) != "1":
                k += 1
            if k < m:
                if char_at(a, i) != char_at(b, k):
                    wrong += 1
                k += 1
    mt = f64(matches)
    return (mt / f64(n) + mt / f64(m) + (mt - f64(wrong) / 2.0) / mt) / 3.0

fn jaro_winkler(a: str, b: str) -> f64:
    score = jaro(a, b)
    if score <= 0.7:
        return score
    prefix = 0
    limit = min(4, min(len(a), len(b)))
    for i in 0..limit:
        if char_at(a, i) == char_at(b, i):
            prefix += 1
        else:
            break
    return score + f64(prefix) * 0.1 * (1.0 - score)

fn hamming(a: str, b: str) -> i32:
    if len(a) != len(b):
        return -1
    d = 0
    for i in 0..len(a):
        if char_at(a, i) != char_at(b, i):
            d += 1
    return d

fn normalized_distance(a: str, b: str) -> f64:
    longest = max(len(a), len(b))
    if longest == 0:
        return 0.0
    return f64(distance(a, b)) / f64(longest)

fn is_similar(a: str, b: str, threshold: f64) -> bool:
    if threshold <= 0.0:
        return true
    return ratio(a, b) >= threshold

fn prefix_ratio(a: str, b: str) -> f64:
    longest = max(len(a), len(b))
    if longest == 0:
        return 1.0
    limit = min(len(a), len(b))
    n = 0
    while n < limit && char_at(a, n) == char_at(b, n):
        n += 1
    return f64(n) / f64(longest)

fn distinct_chars(s: str) -> i32:
    count = 0
    for i in 0..len(s):
        c = char_at(s, i)
        if index_of(substr(s, 0, i), c) < 0:
            count += 1
    return count

fn sorted_chars(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        pos = 0
        while pos < len(out) && char_at(out, pos) <= c:
            pos += 1
        out = substr(out, 0, pos) + c + substr(out, pos, len(out) - pos)
    return out
