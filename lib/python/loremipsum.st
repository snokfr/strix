// loremipsum - classic placeholder text helpers
// Ported subset of Python's loremipsum library.

fn classic_word(n: i32) -> str:
    k = n % 19
    if k < 0:
        k = -k
    if k == 0:
        return "lorem"
    if k == 1:
        return "ipsum"
    if k == 2:
        return "dolor"
    if k == 3:
        return "sit"
    if k == 4:
        return "amet"
    if k == 5:
        return "consectetur"
    if k == 6:
        return "adipiscing"
    if k == 7:
        return "elit"
    if k == 8:
        return "sed"
    if k == 9:
        return "do"
    if k == 10:
        return "eiusmod"
    if k == 11:
        return "tempor"
    if k == 12:
        return "incididunt"
    if k == 13:
        return "ut"
    if k == 14:
        return "labore"
    if k == 15:
        return "et"
    if k == 16:
        return "dolore"
    if k == 17:
        return "magna"
    return "aliqua"

fn lorem_words(count: i32) -> str:
    if count <= 0:
        return ""
    out = ""
    for i in 0..count:
        if i > 0:
            out = out + " "
        out = out + classic_word(i)
    return out

fn paragraph(sentences: i32) -> str:
    if sentences <= 0:
        return ""
    out = ""
    for s in 0..sentences:
        n = 6 + s % 5
        if s > 0:
            out = out + " "
        for i in 0..n:
            if i > 0:
                out = out + " "
            out = out + classic_word(s * 7 + i)
        out = out + "."
    return out

fn word_count(s: str) -> i32:
    t = trim(s)
    if t == "":
        return 0
    count = 1
    for i in 0..len(t):
        c = char_at(t, i)
        if c == " " || c == "\n" || c == "\t":
            nxt = char_at(t, i + 1)
            if nxt != " " && nxt != "\n" && nxt != "\t" && nxt != "":
                count += 1
    return count

fn char_count(s: str) -> i32:
    return len(s)

fn sentence_count(s: str) -> i32:
    count = 0
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "." || c == "!" || c == "?":
            count += 1
    return count
