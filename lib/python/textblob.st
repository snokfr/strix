// textblob - small lexicon sentiment scores for text
// Ported subset of Python's textblob library.

fn word_score(word: str) -> i32:
    w = lower(trim(word))
    if w == "excellent" || w == "amazing" || w == "awesome" || w == "wonderful" || w == "fantastic":
        return 2
    if w == "good" || w == "great" || w == "love" || w == "happy" || w == "best" || w == "nice" || w == "fine" || w == "like" || w == "enjoy":
        return 1
    if w == "terrible" || w == "awful" || w == "horrible" || w == "worst" || w == "disgusting":
        return -2
    if w == "bad" || w == "sad" || w == "hate" || w == "poor" || w == "ugly" || w == "boring" || w == "angry" || w == "wrong" || w == "fail":
        return -1
    return 0

fn polarity(s: str) -> f64:
    words = 0
    score = 0
    cur = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if c == " " || c == "\n" || c == "\t" || c == "." || c == "," || c == "!" || c == "?":
            if cur != "":
                score += word_score(cur)
                words += 1
                cur = ""
        else:
            cur = cur + c
    if cur != "":
        score += word_score(cur)
        words += 1
    if words == 0:
        return 0.0
    return f64(score) / f64(words)

fn subjectivity(s: str) -> f64:
    words = 0
    hits = 0
    cur = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if c == " " || c == "\n" || c == "\t" || c == "." || c == "," || c == "!" || c == "?":
            if cur != "":
                if word_score(cur) != 0:
                    hits += 1
                words += 1
                cur = ""
        else:
            cur = cur + c
    if cur != "":
        if word_score(cur) != 0:
            hits += 1
        words += 1
    if words == 0:
        return 0.0
    return f64(hits) / f64(words)

fn classify(s: str) -> str:
    p = polarity(s)
    if p > 0.1:
        return "positive"
    if p < -0.1:
        return "negative"
    return "neutral"

fn is_positive(s: str) -> bool:
    return polarity(s) > 0.0

fn word_count(s: str) -> i32:
    t = trim(s)
    if t == "":
        return 0
    n = 1
    for i in 0..len(t):
        c = char_at(t, i)
        if c == " " || c == "\n" || c == "\t":
            nxt = char_at(t, i + 1)
            if nxt != " " && nxt != "\n" && nxt != "\t" && nxt != "":
                n += 1
    return n

fn _count_scored(s: str, positive: bool) -> i32:
    count = 0
    cur = ""
    for i in 0..=len(s):
        at_end = i == len(s)
        c = ""
        if !at_end:
            c = char_at(s, i)
        if at_end || c == " " || c == "\n" || c == "\t" || c == "." || c == "," || c == "!" || c == "?":
            if cur != "":
                sc = word_score(cur)
                if positive && sc > 0:
                    count += 1
                if !positive && sc < 0:
                    count += 1
                cur = ""
        else:
            cur = cur + c
    return count

fn _score_sum(s: str) -> i32:
    total = 0
    cur = ""
    for i in 0..=len(s):
        at_end = i == len(s)
        c = ""
        if !at_end:
            c = char_at(s, i)
        if at_end || c == " " || c == "\n" || c == "\t" || c == "." || c == "," || c == "!" || c == "?":
            if cur != "":
                total += word_score(cur)
                cur = ""
        else:
            cur = cur + c
    return total

fn positive_word_count(s: str) -> i32:
    return _count_scored(s, true)

fn negative_word_count(s: str) -> i32:
    return _count_scored(s, false)

fn word_score_sum(s: str) -> i32:
    return _score_sum(s)

fn strong_polarity(s: str) -> f64:
    p = polarity(s)
    if p < 0.0:
        p = -p
    return p

fn is_negative(s: str) -> bool:
    return polarity(s) < 0.0

fn is_neutral(s: str) -> bool:
    p = polarity(s)
    return p <= 0.1 && p >= -0.1
