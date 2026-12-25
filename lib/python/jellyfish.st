// jellyfish - string distance and similarity helpers
// Ported subset of Python's jellyfish library.
// Levenshtein and anagram helpers work on strings up to 63 characters.

fn levenshtein_distance(a: str, b: str) -> i32:
    n = len(a)
    m = len(b)
    if n > 63 || m > 63:
        return -1
    if n == 0:
        return m
    if m == 0:
        return n
    prev = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    cur = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    for j in 0..=m:
        prev[j] = j
    for i in 1..=n:
        cur[0] = i
        for j in 1..=m:
            cost = 1
            if char_at(a, i - 1) == char_at(b, j - 1):
                cost = 0
            best = prev[j] + 1
            ins = cur[j - 1] + 1
            if ins < best:
                best = ins
            sub = prev[j - 1] + cost
            if sub < best:
                best = sub
            cur[j] = best
        for j in 0..=m:
            prev[j] = cur[j]
    return prev[m]

fn hamming_distance(a: str, b: str) -> i32:
    if len(a) != len(b):
        return -1
    d = 0
    for i in 0..len(a):
        if char_at(a, i) != char_at(b, i):
            d += 1
    return d

fn similarity(a: str, b: str) -> f64:
    n = len(a)
    m = len(b)
    longest = n
    if m > longest:
        longest = m
    if longest == 0:
        return 1.0
    d = levenshtein_distance(a, b)
    if d < 0:
        return 0.0
    return 1.0 - f64(d) / f64(longest)

fn longest_common_prefix(a: str, b: str) -> i32:
    limit = len(a)
    if len(b) < limit:
        limit = len(b)
    i = 0
    while i < limit && char_at(a, i) == char_at(b, i):
        i += 1
    return i

fn longest_common_suffix(a: str, b: str) -> i32:
    limit = len(a)
    if len(b) < limit:
        limit = len(b)
    i = 0
    while i < limit && char_at(a, len(a) - 1 - i) == char_at(b, len(b) - 1 - i):
        i += 1
    return i

fn is_anagram(a: str, b: str) -> bool:
    counts = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    for i in 0..len(a):
        o = ord(lower(char_at(a, i)))
        if o >= 97 && o <= 122:
            counts[o - 97] += 1
    for i in 0..len(b):
        o = ord(lower(char_at(b, i)))
        if o >= 97 && o <= 122:
            counts[o - 97] -= 1
    for i in 0..26:
        if counts[i] != 0:
            return false
    return true
