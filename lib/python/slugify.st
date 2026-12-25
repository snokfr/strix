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
