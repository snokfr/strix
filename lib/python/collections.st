// collections - character counts and small text collections
// Ported subset of Python's collections library.

fn count_char(text: str, ch: str) -> i32:
    if ch == "":
        return 0
    n = len(text)
    total = 0
    for i in 0..n:
        if char_at(text, i) == ch:
            total += 1
    return total

fn most_common_char(text: str) -> str:
    best = ""
    best_count = 0
    n = len(text)
    for i in 0..n:
        c = char_at(text, i)
        k = count_char(text, c)
        if k > best_count:
            best_count = k
            best = c
    return best

fn count_word(text: str, word: str) -> i32:
    wl = len(word)
    if wl == 0:
        return 0
    n = len(text)
    total = 0
    i = 0
    while i + wl <= n:
        if substr(text, i, wl) == word:
            total += 1
            i += wl
        else:
            i += 1
    return total

fn unique_chars(text: str) -> i32:
    n = len(text)
    total = 0
    for i in 0..n:
        c = char_at(text, i)
        if contains(substr(text, 0, i), c):
            total = total
        else:
            total += 1
    return total

fn is_anagram(a: str, b: str) -> bool:
    x = lower(a)
    y = lower(b)
    if len(x) != len(y):
        return false
    n = len(x)
    for i in 0..n:
        c = char_at(x, i)
        if count_char(x, c) != count_char(y, c):
            return false
    return true

fn strip_char(text: str, ch: str) -> str:
    out = ""
    n = len(text)
    for i in 0..n:
        c = char_at(text, i)
        if c != ch:
            out = out + c
    return out

fn _word_char(c: str) -> bool:
    return (c >= "a" && c <= "z") || (c >= "A" && c <= "Z") || (c >= "0" && c <= "9")

fn _word_list(text: str) -> str:
    out = ""
    cur = ""
    for i in 0..=len(text):
        c = char_at(text, i)
        if i < len(text) && _word_char(c):
            cur = cur + lower(c)
        elif cur != "":
            if out != "":
                out = out + ","
            out = out + cur
            cur = ""
    return out

fn _count_item(items: str, word: str) -> i32:
    n = split_count(items, ",")
    total = 0
    for i in 0..n:
        if split_get(items, ",", i) == word:
            total += 1
    return total

fn _seen_before(items: str, index: i32, word: str) -> bool:
    for j in 0..index:
        if split_get(items, ",", j) == word:
            return true
    return false

fn word_frequencies(text: str) -> str:
    items = _word_list(text)
    if items == "":
        return ""
    n = split_count(items, ",")
    out = ""
    for i in 0..n:
        w = split_get(items, ",", i)
        if w == "" || _seen_before(items, i, w):
            continue
        if out != "":
            out = out + ","
        out = out + w + "=" + str(_count_item(items, w))
    return out

fn most_common_word(text: str) -> str:
    items = _word_list(text)
    best = ""
    best_count = 0
    n = split_count(items, ",")
    for i in 0..n:
        w = split_get(items, ",", i)
        if w == "" || _seen_before(items, i, w):
            continue
        c = _count_item(items, w)
        if c > best_count:
            best_count = c
            best = w
    return best

fn unique_list(text: str) -> str:
    out = ""
    n = split_count(text, ",")
    for i in 0..n:
        part = trim(split_get(text, ",", i))
        if part == "":
            continue
        found = false
        probe = out
        while probe != "":
            c2 = index_of(probe, ",")
            piece = probe
            if c2 >= 0:
                piece = substr(probe, 0, c2)
                probe = substr(probe, c2 + 1, len(probe) - c2 - 1)
            else:
                probe = ""
            if piece == part:
                found = true
        if !found:
            if out != "":
                out = out + ","
            out = out + part
    return out

fn first_repeat_char(text: str) -> str:
    seen = ""
    for i in 0..len(text):
        c = char_at(text, i)
        if contains(seen, c):
            return c
        seen = seen + c
    return ""

fn char_ratio(text: str, ch: str) -> f64:
    if len(text) == 0:
        return 0.0
    return f64(count_char(text, ch)) / f64(len(text))

fn remove_duplicates(text: str) -> str:
    seen = ""
    out = ""
    for i in 0..len(text):
        c = char_at(text, i)
        if !contains(seen, c):
            seen = seen + c
            out = out + c
    return out

fn is_unique_chars(text: str) -> bool:
    seen = ""
    for i in 0..len(text):
        c = char_at(text, i)
        if contains(seen, c):
            return false
        seen = seen + c
    return true

fn top_chars(text: str, n: i32) -> str:
    if n <= 0 || len(text) == 0:
        return ""
    out = ""
    used = ""
    k = 0
    while k < n:
        best = ""
        best_count = 0
        for i in 0..len(text):
            c = char_at(text, i)
            if contains(used, c):
                continue
            ctotal = count_char(text, c)
            if ctotal > best_count:
                best_count = ctotal
                best = c
        if best == "":
            break
        out = out + best
        used = used + best
        k += 1
    return out
