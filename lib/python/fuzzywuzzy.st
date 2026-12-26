// fuzzywuzzy - fuzzy text matching scores from 0 to 100
// Ported subset of Python's fuzzywuzzy library.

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

fn scaled_ratio(a: str, b: str) -> i32:
    n = len(a)
    m = len(b)
    if n == 0 && m == 0:
        return 100
    dist = lev_rec(a, b, 0, 0)
    score = 100.0 * (1.0 - f64(dist) / f64(max(n, m)))
    return i32(round(score))

fn ratio_score(a: str, b: str) -> i32:
    return scaled_ratio(a, b)

fn partial_score(a: str, b: str) -> i32:
    n = len(a)
    m = len(b)
    if n == 0 && m == 0:
        return 100
    if n == 0 || m == 0:
        return 0
    short = a
    long = b
    if m < n:
        short = b
        long = a
    best = 0
    span = len(short)
    for i in 0..len(long) - span + 1:
        score = scaled_ratio(short, substr(long, i, span))
        if score > best:
            best = score
    return best

fn best_score(query: str, choices: str) -> i32:
    best = -1
    start = 0
    for i in 0..len(choices) + 1:
        if i == len(choices) || char_at(choices, i) == "|":
            cand = trim(substr(choices, start, i - start))
            if len(cand) > 0:
                score = ratio_score(query, cand)
                if score > best:
                    best = score
            start = i + 1
    return best

fn best_match(query: str, choices: str) -> str:
    best = -1
    winner = ""
    start = 0
    for i in 0..len(choices) + 1:
        if i == len(choices) || char_at(choices, i) == "|":
            cand = trim(substr(choices, start, i - start))
            if len(cand) > 0:
                score = ratio_score(query, cand)
                if score > best:
                    best = score
                    winner = cand
            start = i + 1
    return winner

fn normalize_spaces(s: str) -> str:
    out = ""
    space = false
    for i in 0..len(s):
        c = lower(char_at(s, i))
        if c == " " || c == "\t" || c == "\n":
            space = true
        else:
            if space && len(out) > 0:
                out = out + " "
            out = out + c
            space = false
    return out

fn token_ratio(a: str, b: str) -> i32:
    return ratio_score(normalize_spaces(a), normalize_spaces(b))

fn weighted_score(a: str, b: str) -> i32:
    return i32(round((f64(ratio_score(a, b)) + f64(partial_score(a, b))) / 2.0))

fn levenshtein_distance(a: str, b: str) -> i32:
    return lev_rec(a, b, 0, 0)

fn max_distance(a: str, b: str) -> i32:
    if len(a) > len(b):
        return len(a)
    return len(b)

fn contains_score(needle: str, haystack: str) -> i32:
    if needle == "":
        return 100
    if contains(lower(haystack), lower(needle)):
        return 100
    return 0

fn starts_score(prefix: str, text: str) -> i32:
    if prefix == "":
        return 100
    if starts_with(lower(text), lower(prefix)):
        return 100
    return 0

fn best_index(query: str, choices: str) -> i32:
    best = -1
    winner = -1
    seg = 0
    start = 0
    for i in 0..len(choices) + 1:
        if i == len(choices) || char_at(choices, i) == "|":
            cand = trim(substr(choices, start, i - start))
            if len(cand) > 0:
                score = ratio_score(query, cand)
                if score > best:
                    best = score
                    winner = seg
            seg += 1
            start = i + 1
    return winner

fn is_similar(a: str, b: str, threshold: i32) -> bool:
    return ratio_score(a, b) >= threshold
