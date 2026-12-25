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
