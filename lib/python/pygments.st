// pygments - tiny token classifiers (Pygments-inspired subset)
// Ported subset of Pygments.

fn is_keyword(word: str) -> bool:
    if word == "if" || word == "elif" || word == "else" || word == "while" || word == "for" || word == "fn" || word == "return" || word == "print" || word == "const" || word == "struct" || word == "switch" || word == "case" || word == "break" || word == "continue" || word == "true" || word == "false" || word == "use":
        return true
    return false

fn is_digit_char(c: str) -> bool:
    if len(c) != 1:
        return false
    o = ord(c)
    return o >= 48 && o <= 57

fn is_alpha_char(c: str) -> bool:
    if len(c) != 1:
        return false
    o = ord(c)
    return (o >= 65 && o <= 90) || (o >= 97 && o <= 122) || c == "_"

fn is_number(word: str) -> bool:
    if len(word) == 0:
        return false
    for i in 0..len(word):
        if !is_digit_char(char_at(word, i)):
            return false
    return true

fn is_identifier(word: str) -> bool:
    if len(word) == 0:
        return false
    if !is_alpha_char(char_at(word, 0)):
        return false
    for i in 1..len(word):
        c = char_at(word, i)
        if !is_alpha_char(c) && !is_digit_char(c):
            return false
    return true

fn token_kind(word: str) -> str:
    if len(word) == 0:
        return "empty"
    if trim(word) == "":
        return "space"
    if starts_with(word, "//"):
        return "comment"
    if starts_with(word, "\"") || starts_with(word, "'"):
        return "string"
    if is_keyword(word):
        return "keyword"
    if is_number(word):
        return "number"
    if is_identifier(word):
        return "identifier"
    c = char_at(word, 0)
    if c == "+" || c == "-" || c == "*" || c == "/" || c == "%" || c == "=" || c == "<" || c == ">" || c == "!" || c == "&" || c == "|" || c == "^" || c == "~":
        if len(word) > 1 && is_number(substr(word, 1, len(word) - 1)):
            return "number"
        return "operator"
    if is_digit_char(c):
        return "number"
    return "other"

fn is_comment(word: str) -> bool:
    return starts_with(word, "//")

fn is_string_literal(word: str) -> bool:
    if len(word) < 2:
        return false
    a = ord(char_at(word, 0))
    b = ord(char_at(word, len(word) - 1))
    return (a == 34 && b == 34) || (a == 39 && b == 39)

fn is_operator_char(c: str) -> bool:
    return len(c) == 1 && contains("+-*/%=<>!&|^~", c)

fn is_whitespace(word: str) -> bool:
    if len(word) == 0:
        return false
    for i in 0..len(word):
        c = char_at(word, i)
        if c != " " && c != "\t" && c != "\n" && c != "\r":
            return false
    return true

fn classify_line(line: str) -> str:
    t = trim_start(line)
    if t == "":
        return "blank"
    if starts_with(t, "//"):
        return "comment"
    if starts_with(t, "use "):
        return "import"
    if starts_with(t, "fn "):
        return "function"
    if starts_with(t, "for ") || starts_with(t, "while "):
        return "loop"
    if starts_with(t, "if ") || starts_with(t, "elif ") || starts_with(t, "else"):
        return "branch"
    if starts_with(t, "return"):
        return "return"
    return "code"
