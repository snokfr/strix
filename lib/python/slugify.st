// slugify - URL-friendly slugs (python-slugify-inspired subset)
// Ported subset of python-slugify.

fn is_alnum_ascii(c: str) -> bool:
    if len(c) != 1:
        return false
    o = ord(c)
    return (o >= 48 && o <= 57) || (o >= 65 && o <= 90) || (o >= 97 && o <= 122)

fn slug_with(text: str, sep: str) -> str:
    out = ""
    pending_sep = false
    for i in 0..len(text):
        c = char_at(text, i)
        if is_alnum_ascii(c):
            if pending_sep && len(out) > 0:
                out = out + sep
            out = out + lower(c)
            pending_sep = false
        else:
            pending_sep = true
    return out

fn slugify(text: str) -> str:
    return slug_with(text, "-")

fn is_slug(text: str) -> bool:
    if len(text) == 0:
        return false
    prev_sep = false
    for i in 0..len(text):
        c = char_at(text, i)
        if c == "-":
            if i == 0 || i == len(text) - 1 || prev_sep:
                return false
            prev_sep = true
        elif is_alnum_ascii(c):
            o = ord(c)
            if o >= 65 && o <= 90:
                return false
            prev_sep = false
        else:
            return false
    return true

fn title_from_slug(text: str) -> str:
    out = ""
    cap_next = true
    for i in 0..len(text):
        c = char_at(text, i)
        if c == "-" || c == "_":
            out = out + " "
            cap_next = true
        elif cap_next:
            out = out + upper(c)
            cap_next = false
        else:
            out = out + c
    return out

fn slugify_underscore(text: str) -> str:
    return slug_with(text, "_")

fn _slug_replace(s: str, old: str, new: str) -> str:
    if old == "":
        return s
    out = ""
    i = 0
    while i < len(s):
        p = index_of(substr(s, i, len(s) - i), old)
        if p < 0:
            return out + substr(s, i, len(s) - i)
        out += substr(s, i, p) + new
        i += p + len(old)
    return out

fn slug_truncate(text: str, max_len: i32) -> str:
    if max_len <= 0:
        return ""
    if len(text) <= max_len:
        return text
    cut = substr(text, 0, max_len)
    while len(cut) > 0 && (char_at(cut, len(cut) - 1) == "-" || char_at(cut, len(cut) - 1) == "_"):
        cut = substr(cut, 0, len(cut) - 1)
    return cut

fn slugify_len(text: str, max_len: i32) -> str:
    return slug_truncate(slugify(text), max_len)

fn slug_join(a: str, b: str) -> str:
    left = slugify(a)
    right = slugify(b)
    if len(left) == 0:
        return right
    if len(right) == 0:
        return left
    return left + "-" + right

fn is_slug_with(text: str, sep: str) -> bool:
    if len(text) == 0 || len(sep) != 1:
        return false
    prev_sep = false
    for i in 0..len(text):
        c = char_at(text, i)
        if c == sep:
            if i == 0 || i == len(text) - 1 || prev_sep:
                return false
            prev_sep = true
        elif is_alnum_ascii(c):
            o = ord(c)
            if o >= 65 && o <= 90:
                return false
            prev_sep = false
        else:
            return false
    return true

fn slug_swap_sep(slug: str, sep: str) -> str:
    t = _slug_replace(slug, "-", sep)
    return _slug_replace(t, "_", sep)
