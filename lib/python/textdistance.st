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

fn _lcs_len(a: str, b: str, i: i32, j: i32) -> i32:
    if i == len(a) || j == len(b):
        return 0
    if char_at(a, i) == char_at(b, j):
        return 1 + _lcs_len(a, b, i + 1, j + 1)
    p = _lcs_len(a, b, i + 1, j)
    q = _lcs_len(a, b, i, j + 1)
    if p > q:
        return p
    return q

// lcs_length gives the longest common subsequence length; it returns -1 for
// inputs longer than 22 bytes to keep the recursive helper bounded.
fn lcs_length(a: str, b: str) -> i32:
    if len(a) > 22 || len(b) > 22:
        return -1
    return _lcs_len(a, b, 0, 0)

fn common_prefix_len(a: str, b: str) -> i32:
    n = min(len(a), len(b))
    k = 0
    while k < n && char_at(a, k) == char_at(b, k):
        k += 1
    return k

fn common_suffix_len(a: str, b: str) -> i32:
    n = min(len(a), len(b))
    k = 0
    while k < n && char_at(a, len(a) - 1 - k) == char_at(b, len(b) - 1 - k):
        k += 1
    return k

// edit_distance_within gives the Levenshtein distance, or -1 when it exceeds
// limit; a negative limit disables the cutoff.
fn edit_distance_within(a: str, b: str, limit: i32) -> i32:
    d = levenshtein(a, b)
    if limit >= 0 && d > limit:
        return -1
    return d

fn _char_count(s: str, ch: str) -> i32:
    total = 0
    for i in 0..len(s):
        if char_at(s, i) == ch:
            total += 1
    return total

fn cosine_similarity(a: str, b: str) -> f64:
    na = 0.0
    nb = 0.0
    dot = 0.0
    for i in 0..len(a):
        c = char_at(a, i)
        if index_of(substr(a, 0, i), c) >= 0:
            continue
        ca = _char_count(a, c)
        cb = _char_count(b, c)
        dot = dot + f64(ca) * f64(cb)
        na = na + f64(ca) * f64(ca)
    for i in 0..len(b):
        c = char_at(b, i)
        if index_of(substr(b, 0, i), c) >= 0:
            continue
        cb = _char_count(b, c)
        nb = nb + f64(cb) * f64(cb)
    if na == 0.0 || nb == 0.0:
        return 0.0
    return dot / (sqrt(na) * sqrt(nb))

fn prefix_ratio(a: str, b: str) -> f64:
    bigger = max(len(a), len(b))
    if bigger == 0:
        return 1.0
    return f64(common_prefix_len(a, b)) / f64(bigger)

fn substring_ratio(a: str, b: str) -> f64:
    bigger = max(len(a), len(b))
    if bigger == 0:
        return 1.0
    return f64(common_substring_len(a, b)) / f64(bigger)

fn hamming_similarity(a: str, b: str) -> f64:
    if len(a) != len(b):
        return 0.0
    if len(a) == 0:
        return 1.0
    return 1.0 - f64(hamming(a, b)) / f64(len(a))
