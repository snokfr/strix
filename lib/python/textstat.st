// textstat - readability scores from words, sentences and syllables
// Ported subset of Python's textstat library.

fn is_vowel_char(c: str) -> bool:
    o = ord(lower(c))
    return o == 97 || o == 101 || o == 105 || o == 111 || o == 117 || o == 121

fn syllable_count(word: str) -> i32:
    w = lower(trim(word))
    if w == "":
        return 0
    groups = 0
    prev = false
    for i in 0..len(w):
        v = is_vowel_char(char_at(w, i))
        if v && !prev:
            groups += 1
        prev = v
    if groups > 1 && ends_with(w, "e") && !ends_with(w, "le"):
        groups -= 1
    if groups < 1:
        groups = 1
    return groups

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

fn sentence_count(s: str) -> i32:
    n = 0
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "." || c == "!" || c == "?":
            n += 1
    if n == 0 && trim(s) != "":
        return 1
    return n

fn total_syllables(s: str) -> i32:
    total = 0
    cur = ""
    for i in 0..len(s):
        c = char_at(s, i)
        o = ord(c)
        alphabet = (o >= 65 && o <= 90) || (o >= 97 && o <= 122) || o == 39
        if alphabet:
            cur = cur + c
        elif cur != "":
            total += syllable_count(cur)
            cur = ""
    if cur != "":
        total += syllable_count(cur)
    return total

fn flesch_reading_ease(s: str) -> f64:
    w = word_count(s)
    sent = sentence_count(s)
    syll = total_syllables(s)
    if w == 0 || sent == 0:
        return 0.0
    return 206.835 - 1.015 * (f64(w) / f64(sent)) - 84.6 * (f64(syll) / f64(w))

fn flesch_kincaid_grade(s: str) -> f64:
    w = word_count(s)
    sent = sentence_count(s)
    syll = total_syllables(s)
    if w == 0 || sent == 0:
        return 0.0
    return 0.39 * (f64(w) / f64(sent)) + 11.8 * (f64(syll) / f64(w)) - 15.59

fn letter_count(s: str) -> i32:
    total = 0
    for i in 0..len(s):
        o = ord(char_at(s, i))
        if (o >= 65 && o <= 90) || (o >= 97 && o <= 122):
            total += 1
    return total

fn avg_word_length(s: str) -> f64:
    w = word_count(s)
    if w == 0:
        return 0.0
    return f64(letter_count(s)) / f64(w)

fn avg_sentence_length(s: str) -> f64:
    w = word_count(s)
    sent = sentence_count(s)
    if w == 0 || sent == 0:
        return 0.0
    return f64(w) / f64(sent)

fn long_word_count(s: str) -> i32:
    total = 0
    cur = 0
    for i in 0..len(s):
        c = char_at(s, i)
        o = ord(c)
        alphabet = (o >= 65 && o <= 90) || (o >= 97 && o <= 122) || o == 39
        if alphabet:
            cur += 1
        else:
            if cur >= 7:
                total += 1
            cur = 0
    if cur >= 7:
        total += 1
    return total

fn polysyllable_count(s: str) -> i32:
    total = 0
    cur = ""
    for i in 0..len(s):
        c = char_at(s, i)
        o = ord(c)
        alphabet = (o >= 65 && o <= 90) || (o >= 97 && o <= 122) || o == 39
        if alphabet:
            cur = cur + c
        elif cur != "":
            if syllable_count(cur) >= 3:
                total += 1
            cur = ""
    if cur != "" && syllable_count(cur) >= 3:
        total += 1
    return total

fn gunning_fog(s: str) -> f64:
    w = word_count(s)
    sent = sentence_count(s)
    if w == 0 || sent == 0:
        return 0.0
    complex_words = polysyllable_count(s)
    return 0.4 * (f64(w) / f64(sent) + 100.0 * f64(complex_words) / f64(w))
