// difflib - compare two strings and score how alike they are.
// Ported subset of Python's difflib module (simplified ratio).

fn _common_ends(a: str, b: str) -> i32:
    la = len(a)
    lb = len(b)
    pre = 0
    while pre < la && pre < lb && char_at(a, pre) == char_at(b, pre):
        pre += 1
    suf = 0
    while suf < la - pre && suf < lb - pre && char_at(a, la - 1 - suf) == char_at(b, lb - 1 - suf):
        suf += 1
    return pre + suf

fn ratio(a: str, b: str) -> f64:
    total = len(a) + len(b)
    if total == 0:
        return 1.0
    return 2.0 * f64(_common_ends(a, b)) / f64(total)

fn quick_ratio(a: str, b: str) -> f64:
    return ratio(a, b)

fn partial_ratio(a: str, b: str) -> f64:
    short = a
    long = b
    if len(a) > len(b):
        short = b
        long = a
    if len(short) == 0:
        return 1.0
    best = 0.0
    for i in 0..=len(long) - len(short):
        r = ratio(short, substr(long, i, len(short)))
        if r > best:
            best = r
    return best

fn is_similar(a: str, b: str, threshold: f64) -> bool:
    return ratio(a, b) >= threshold

fn best_match(word: str, a: str, b: str) -> str:
    ra = ratio(word, a)
    rb = ratio(word, b)
    if ra >= rb:
        return a
    return b

fn compare(a: str, b: str) -> str:
    if a == b:
        return "equal"
    return "similarity {ratio(a, b)}"

fn common_prefix(a: str, b: str) -> str:
    n = len(a)
    if len(b) < n:
        n = len(b)
    count = 0
    for i in 0..n:
        if char_at(a, i) != char_at(b, i):
            break
        count += 1
    return substr(a, 0, count)

fn common_suffix(a: str, b: str) -> str:
    n = len(a)
    if len(b) < n:
        n = len(b)
    count = 0
    while count < n && char_at(a, len(a) - 1 - count) == char_at(b, len(b) - 1 - count):
        count += 1
    if count == 0:
        return ""
    return substr(a, len(a) - count, count)

fn similarity_percent(a: str, b: str) -> i32:
    p = i32(floor(ratio(a, b) * 100.0 + 0.5))
    if p < 0:
        return 0
    if p > 100:
        return 100
    return p

fn _df_has_token(s: str, token: str) -> bool:
    if trim(s) == "":
        return false
    start = 0
    for i in 0..len(s) + 1:
        if i == len(s) || char_at(s, i) == ",":
            if trim(substr(s, start, i - start)) == token:
                return true
            start = i + 1
    return false

fn _df_unique_count(s: str) -> i32:
    seen = ""
    count = 0
    start = 0
    for i in 0..len(s) + 1:
        if i == len(s) || char_at(s, i) == ",":
            tok = trim(substr(s, start, i - start))
            if tok != "" && !_df_has_token(seen, tok):
                count += 1
                seen = seen + tok + ","
            start = i + 1
    return count

fn _df_common_tokens(a: str, b: str) -> i32:
    seen = ""
    count = 0
    start = 0
    for i in 0..len(a) + 1:
        if i == len(a) || char_at(a, i) == ",":
            tok = trim(substr(a, start, i - start))
            if tok != "" && _df_has_token(b, tok) && !_df_has_token(seen, tok):
                count += 1
                seen = seen + tok + ","
            start = i + 1
    return count

fn jaccard(a: str, b: str) -> f64:
    na = _df_unique_count(a)
    nb = _df_unique_count(b)
    if na == 0 && nb == 0:
        return 1.0
    common = _df_common_tokens(a, b)
    union = na + nb - common
    if union <= 0:
        return 1.0
    return f64(common) / f64(union)

fn dice(a: str, b: str) -> f64:
    na = _df_unique_count(a)
    nb = _df_unique_count(b)
    total = na + nb
    if total == 0:
        return 1.0
    common = _df_common_tokens(a, b)
    return 2.0 * f64(common) / f64(total)

fn best_match_list(word: str, choices_csv: str) -> str:
    best = ""
    best_score = -1.0
    n = split_count(choices_csv, ",")
    if trim(choices_csv) == "":
        return ""
    for i in 0..n:
        choice = trim(split_get(choices_csv, ",", i))
        if choice == "":
            continue
        score = ratio(word, choice)
        if score > best_score:
            best_score = score
            best = choice
    return best

fn _df_char_count(s: str, ch: str) -> i32:
    count = 0
    for i in 0..len(s):
        if char_at(s, i) == ch:
            count += 1
    return count

fn _df_no_space(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if c != " " && c != "\t" && c != "\n" && c != "\r":
            out = out + c
    return out

fn is_anagram(a: str, b: str) -> bool:
    x = _df_no_space(lower(a))
    y = _df_no_space(lower(b))
    if len(x) != len(y):
        return false
    for i in 0..len(x):
        c = char_at(x, i)
        if _df_char_count(x, c) != _df_char_count(y, c):
            return false
    return true
