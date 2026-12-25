// textdistance - string distance and similarity metrics
// Ported subset of Python's textdistance library.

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

fn levenshtein(a: str, b: str) -> i32:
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

fn hamming(a: str, b: str) -> i32:
    if len(a) != len(b):
        return -1
    d = 0
    for i in 0..len(a):
        if char_at(a, i) != char_at(b, i):
            d += 1
    return d

fn common_substring_len(a: str, b: str) -> i32:
    best = 0
    for i in 0..len(a):
        for j in 0..len(b):
            k = 0
            while i + k < len(a) && j + k < len(b) && char_at(a, i + k) == char_at(b, j + k):
                k += 1
            if k > best:
                best = k
    return best

fn unique_chars(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if !contains(out, c):
            out = out + c
    return out

fn jaccard(a: str, b: str) -> f64:
    ua = unique_chars(a)
    ub = unique_chars(b)
    union = unique_chars(ua + ub)
    if len(union) == 0:
        return 1.0
    both = 0
    for i in 0..len(ua):
        if contains(ub, char_at(ua, i)):
            both += 1
    return f64(both) / f64(len(union))

fn ratio(a: str, b: str) -> f64:
    n = len(a)
    m = len(b)
    if n == 0 && m == 0:
        return 1.0
    bigger = max(n, m)
    return 1.0 - f64(levenshtein(a, b)) / f64(bigger)

fn zeros(k: i32) -> str:
    out = ""
    for i in 0..k:
        out = out + "0"
    return out

fn mark_at(s: str, idx: i32) -> str:
    if idx < 0 || idx >= len(s):
        return s
    return substr(s, 0, idx) + "1" + substr(s, idx + 1, len(s) - idx - 1)

fn dice_coefficient(a: str, b: str) -> f64:
    if len(a) < 2 || len(b) < 2:
        if a == b:
            return 1.0
        return 0.0
    na = len(a) - 1
    nb = len(b) - 1
    used = zeros(nb)
    hits = 0
    for i in 0..na:
        ba = substr(a, i, 2)
        for j in 0..nb:
            if char_at(used, j) == "0" && ba == substr(b, j, 2):
                used = mark_at(used, j)
                hits += 1
                break
    return 2.0 * f64(hits) / f64(na + nb)
