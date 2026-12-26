// sqlparse - Small SQL text helpers: keywords, comments, and formatting
// Ported subset of Python's sqlparse library.

fn is_word_c(c: str) -> bool:
    o = ord(c)
    if o >= 65 && o <= 90:
        return true
    if o >= 97 && o <= 122:
        return true
    if o >= 48 && o <= 57:
        return true
    return c == "_"

fn is_keyword(word: str) -> bool:
    w = upper(trim(word))
    if w == "SELECT" || w == "FROM" || w == "WHERE" || w == "INSERT" || w == "INTO":
        return true
    if w == "VALUES" || w == "UPDATE" || w == "SET" || w == "DELETE" || w == "CREATE":
        return true
    if w == "TABLE" || w == "DROP" || w == "ALTER" || w == "JOIN" || w == "LEFT":
        return true
    if w == "RIGHT" || w == "INNER" || w == "OUTER" || w == "ON" || w == "AND":
        return true
    if w == "OR" || w == "NOT" || w == "NULL" || w == "AS" || w == "ORDER":
        return true
    if w == "BY" || w == "GROUP" || w == "HAVING" || w == "LIMIT" || w == "OFFSET":
        return true
    if w == "DISTINCT" || w == "UNION" || w == "ALL" || w == "IN" || w == "LIKE":
        return true
    if w == "IS" || w == "CASE" || w == "WHEN" || w == "THEN" || w == "ELSE":
        return true
    if w == "END" || w == "ASC" || w == "DESC" || w == "COUNT" || w == "SUM":
        return true
    if w == "AVG" || w == "MIN" || w == "MAX" || w == "PRIMARY" || w == "KEY":
        return true
    if w == "INDEX" || w == "VIEW" || w == "TRUE" || w == "FALSE" || w == "EXISTS":
        return true
    return false

fn normalize_space(s: str) -> str:
    out = ""
    in_space = false
    for i in 0..len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n" || c == "\r":
            in_space = true
            continue
        if in_space && len(out) > 0:
            out += " "
        out += c
        in_space = false
    return out

fn strip_comments(s: str) -> str:
    // Removes -- line comments and /* block */ comments.
    out = ""
    i = 0
    n = len(s)
    while i < n:
        c = char_at(s, i)
        if c == "-" && i + 1 < n && char_at(s, i + 1) == "-":
            while i < n && char_at(s, i) != "\n":
                i += 1
        elif c == "/" && i + 1 < n && char_at(s, i + 1) == "*":
            i += 2
            while i + 1 < n && !(char_at(s, i) == "*" && char_at(s, i + 1) == "/"):
                i += 1
            if i + 1 < n:
                i += 2
        else:
            out += c
            i += 1
    return normalize_space(out)

fn format_sql(s: str) -> str:
    // Uppercases keywords, collapses whitespace, and puts spaces near common
    // punctuation. This is a small formatter, not a full parser.
    body = strip_comments(s)
    out = ""
    word = ""
    for i in 0..len(body):
        c = char_at(body, i)
        if is_word_c(c):
            word += c
            continue
        if len(word) > 0:
            if is_keyword(word):
                out += upper(word)
            else:
                out += word
            word = ""
        if c == " " || c == "\t" || c == "\n" || c == "\r":
            if len(out) > 0 && !ends_with(out, " "):
                out += " "
            continue
        if c == "," || c == ";" || c == ")":
            out += c + " "
        elif c == "(":
            out += " ("
        else:
            out += c
    if len(word) > 0:
        if is_keyword(word):
            out += upper(word)
        else:
            out += word
    return trim(out)

fn keyword_count(s: str) -> i32:
    body = strip_comments(s)
    out = 0
    word = ""
    for i in 0..len(body):
        c = char_at(body, i)
        if is_word_c(c):
            word += c
        elif len(word) > 0:
            if is_keyword(word):
                out += 1
            word = ""
    if len(word) > 0 && is_keyword(word):
        out += 1
    return out

fn _add_csv(out: str, name: str) -> str:
    if len(name) == 0:
        return out
    if len(out) == 0:
        return name
    if contains("," + out + ",", "," + name + ","):
        return out
    return out + "," + name

// table_names lists table names after FROM, JOIN, UPDATE, and INTO.
fn table_names(sql: str) -> str:
    body = strip_comments(sql)
    out = ""
    word = ""
    waiting = false
    for i in 0..len(body) + 1:
        c = ""
        if i < len(body):
            c = char_at(body, i)
        if i < len(body) && is_word_c(c):
            word = word + c
        else:
            if len(word) > 0:
                w = upper(word)
                if waiting && !is_keyword(word):
                    out = _add_csv(out, lower(word))
                    waiting = false
                elif w == "FROM" || w == "JOIN" || w == "UPDATE" || w == "INTO":
                    waiting = true
                elif is_keyword(word):
                    waiting = false
                word = ""
    return out

fn column_list(sql: str) -> str:
    body = strip_comments(sql)
    u = upper(body)
    pos = index_of(u, "SELECT")
    if pos < 0:
        return ""
    start = pos + 6
    end = len(body)
    rest = substr(u, start, len(u) - start)
    fpos = index_of(rest, " FROM ")
    if fpos >= 0:
        end = start + fpos
    part = trim(substr(body, start, end - start))
    if part == "":
        return ""
    n = split_count(part, ",")
    out = ""
    for i in 0..n:
        col = trim(split_get(part, ",", i))
        if len(col) > 0:
            if len(out) > 0:
                out = out + ", "
            out = out + col
    return out

fn has_where(sql: str) -> bool:
    body = strip_comments(sql)
    word = ""
    for i in 0..len(body) + 1:
        c = ""
        if i < len(body):
            c = char_at(body, i)
        if i < len(body) && is_word_c(c):
            word = word + c
        else:
            if len(word) > 0 && upper(word) == "WHERE":
                return true
            word = ""
    return false

fn is_balanced_parens(sql: str) -> bool:
    depth = 0
    for i in 0..len(sql):
        c = char_at(sql, i)
        if c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
            if depth < 0:
                return false
    return depth == 0

fn limit_value(sql: str, fallback: i32) -> i32:
    u = upper(strip_comments(sql))
    pos = index_of(u, "LIMIT")
    if pos < 0:
        return fallback
    i = pos + 5
    while i < len(u) && char_at(u, i) == " ":
        i += 1
    start = i
    if i < len(u) && char_at(u, i) == "-":
        i += 1
    while i < len(u):
        o = ord(char_at(u, i))
        if o < 48 || o > 57:
            break
        i += 1
    if i == start:
        return fallback
    text = substr(u, start, i - start)
    if text == "-":
        return fallback
    return parse_int(text)

fn add_limit(sql: str, n: i32) -> str:
    if n < 0:
        return sql
    u = upper(strip_comments(sql))
    if index_of(u, "LIMIT") >= 0:
        return sql
    base = trim(sql)
    semi = false
    if len(base) > 0 && ends_with(base, ";"):
        semi = true
        base = trim(substr(base, 0, len(base) - 1))
    out = base + " LIMIT " + str(n)
    if semi:
        out = out + ";"
    return out

fn count_selects(sql: str) -> i32:
    body = strip_comments(sql)
    n = 0
    word = ""
    for i in 0..len(body) + 1:
        c = ""
        if i < len(body):
            c = char_at(body, i)
        if i < len(body) && is_word_c(c):
            word = word + c
        else:
            if len(word) > 0 && upper(word) == "SELECT":
                n += 1
            word = ""
    return n

fn quote_ident(name: str) -> str:
    return "\"" + name + "\""
