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

fn common_prefix_text(a: str, b: str) -> str:
    return substr(a, 0, longest_common_prefix(a, b))

fn common_suffix_text(a: str, b: str) -> str:
    n = longest_common_suffix(a, b)
    return substr(a, len(a) - n, n)

fn _distinct_bigrams(s: str) -> i32:
    if len(s) < 2:
        return 0
    seen = ""
    sep = chr(1)
    count = 0
    for i in 0..len(s) - 1:
        bg = substr(s, i, 2)
        if index_of(seen, sep + bg) < 0:
            seen = seen + sep + bg
            count += 1
    return count

fn _shared_bigrams(a: str, b: str) -> i32:
    if len(a) < 2 || len(b) < 2:
        return 0
    seen = ""
    sep = chr(1)
    count = 0
    for i in 0..len(a) - 1:
        bg = substr(a, i, 2)
        if index_of(seen, sep + bg) < 0:
            seen = seen + sep + bg
            if index_of(b, bg) >= 0:
                count += 1
    return count

fn dice_coefficient(a: str, b: str) -> f64:
    if len(a) < 2 || len(b) < 2:
        if a == b:
            return 1.0
        return 0.0
    da = _distinct_bigrams(a)
    db = _distinct_bigrams(b)
    if da + db == 0:
        return 0.0
    return 2.0 * f64(_shared_bigrams(a, b)) / f64(da + db)

fn normalize_space(s: str) -> str:
    out = ""
    pending = false
    for i in 0..len(s):
        c = char_at(s, i)
        ws = c == " " || c == "\t" || c == "\n" || c == "\r"
        if ws:
            pending = true
        else:
            if pending && out != "":
                out = out + " "
            out = out + c
            pending = false
    return out

fn is_subsequence(short: str, long: str) -> bool:
    j = 0
    for i in 0..len(long):
        if j < len(short) && char_at(long, i) == char_at(short, j):
            j += 1
    return j == len(short)

fn count_vowels(s: str) -> i32:
    n = 0
    for i in 0..len(s):
        c = lower(char_at(s, i))
        if c == "a" || c == "e" || c == "i" || c == "o" || c == "u":
            n += 1
    return n

fn levenshtein_within(a: str, b: str, limit: i32) -> bool:
    if limit < 0:
        return false
    d = levenshtein_distance(a, b)
    if d < 0:
        return false
    return d <= limit
