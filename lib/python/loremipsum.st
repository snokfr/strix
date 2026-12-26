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

fn capitalize_text(s: str) -> str:
    if len(s) == 0:
        return ""
    return upper(char_at(s, 0)) + substr(s, 1, len(s) - 1)

fn sentence(word_start: i32, words: i32) -> str:
    if words <= 0:
        return ""
    out = ""
    for i in 0..words:
        w = classic_word(word_start + i)
        if i == 0:
            w = capitalize_text(w)
        if i > 0:
            out = out + " "
        out = out + w
    return out + "."

fn paragraphs(count: i32, sentences_per: i32) -> str:
    if count <= 0 || sentences_per <= 0:
        return ""
    out = ""
    for p in 0..count:
        if p > 0:
            out = out + "\n\n"
        for k in 0..sentences_per:
            if k > 0:
                out = out + " "
            out = out + sentence(p * 13 + k * 5, 4 + (p + k) % 4)
    return out

fn title_text(s: str) -> str:
    out = ""
    cap = true
    for i in 0..len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n":
            cap = true
            out = out + c
        elif cap:
            out = out + upper(c)
            cap = false
        else:
            out = out + c
    return out

fn wrap_words(words: i32, width: i32) -> str:
    if words <= 0:
        return ""
    if width < 1:
        width = 1
    out = ""
    line = ""
    for i in 0..words:
        w = classic_word(i)
        if line == "":
            line = w
        elif len(line) + 1 + len(w) <= width:
            line = line + " " + w
        else:
            if out != "":
                out = out + "\n"
            out = out + line
            line = w
    if line != "":
        if out != "":
            out = out + "\n"
        out = out + line
    return out

fn word_index(word: str) -> i32:
    w = lower(trim(word))
    for i in 0..19:
        if classic_word(i) == w:
            return i
    return -1

fn is_lorem_word(word: str) -> bool:
    return word_index(word) >= 0

fn _clean_token(word: str) -> str:
    t = trim(word)
    punct = ".,!?;:"
    while len(t) > 0 && index_of(punct, char_at(t, len(t) - 1)) >= 0:
        t = substr(t, 0, len(t) - 1)
    while len(t) > 0 && index_of(punct, char_at(t, 0)) >= 0:
        t = substr(t, 1, len(t) - 1)
    return t

fn count_lorem_words(s: str) -> i32:
    total = 0
    cur = ""
    for i in 0..=len(s):
        c = char_at(s, i)
        if i == len(s) || c == " " || c == "\t" || c == "\n" || c == "\r":
            if cur != "" && is_lorem_word(_clean_token(cur)):
                total += 1
            cur = ""
        else:
            cur = cur + c
    return total
