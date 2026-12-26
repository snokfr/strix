// anytree - path-based tree node helpers
// Ported subset of Python's anytree library.

fn normalize(path: str) -> str:
    p = trim(path)
    while len(p) > 1 && ends_with(p, "/"):
        p = substr(p, 0, len(p) - 1)
    return p

fn depth(path: str) -> i32:
    p = normalize(path)
    if p == "" || p == "/":
        return 0
    count = 0
    for i in 0..len(p):
        if char_at(p, i) == "/":
            count += 1
    return count

fn node_name(path: str) -> str:
    p = normalize(path)
    if p == "":
        return ""
    at = -1
    for i in 0..len(p):
        if char_at(p, i) == "/":
            at = i
    return substr(p, at + 1, len(p) - at - 1)

fn parent_path(path: str) -> str:
    p = normalize(path)
    if p == "" || p == "/":
        return ""
    at = -1
    for i in 0..len(p):
        if char_at(p, i) == "/":
            at = i
    if at < 0:
        return ""
    if at == 0:
        return "/"
    return substr(p, 0, at)

fn join_path(parent: str, child: str) -> str:
    par = normalize(parent)
    c = trim(child)
    while starts_with(c, "/"):
        c = substr(c, 1, len(c) - 1)
    if par == "" || par == "/":
        return "/" + c
    if c == "":
        return par
    return par + "/" + c

fn is_ancestor(ancestor: str, path: str) -> bool:
    a = normalize(ancestor)
    p = normalize(path)
    if a == "" || a == p:
        return false
    if a == "/":
        return starts_with(p, "/")
    return starts_with(p, a + "/")

fn common_ancestor(a: str, b: str) -> str:
    pa = normalize(a)
    pb = normalize(b)
    n = len(pa)
    if len(pb) < n:
        n = len(pb)
    last = -1
    for i in 0..n:
        if char_at(pa, i) != char_at(pb, i):
            break
        if char_at(pa, i) == "/":
            last = i
    if last == -1 && n > 0 && (n == len(pa) || char_at(pa, n) == "/") && (n == len(pb) || char_at(pb, n) == "/"):
        return substr(pa, 0, n)
    if last < 0:
        return ""
    if last == 0:
        return "/"
    return substr(pa, 0, last)

fn segment_count(path: str) -> i32:
    p = normalize(path)
    if p == "" || p == "/":
        return 0
    count = 0
    start = 0
    for i in 0..=len(p):
        at_end = i == len(p)
        if at_end || char_at(p, i) == "/":
            if i > start:
                count += 1
            start = i + 1
    return count

fn stem(path: str) -> str:
    name = node_name(path)
    dot = len(name) - 1 - index_of(reverse(name), ".")
    if dot <= 0:
        return name
    return substr(name, 0, dot)

fn extension(path: str) -> str:
    name = node_name(path)
    dot = len(name) - 1 - index_of(reverse(name), ".")
    if dot <= 0 || dot >= len(name) - 1:
        return ""
    return substr(name, dot + 1, len(name) - dot - 1)

fn without_extension(path: str) -> str:
    p = normalize(path)
    name = node_name(p)
    dot = len(name) - 1 - index_of(reverse(name), ".")
    if dot <= 0:
        return p
    if p == name:
        return substr(name, 0, dot)
    return substr(p, 0, len(p) - (len(name) - dot))

fn relative_to(base: str, path: str) -> str:
    bb = normalize(base)
    pp = normalize(path)
    if bb == pp:
        return ""
    if !is_ancestor(bb, pp):
        return ""
    if bb == "/":
        return substr(pp, 1, len(pp) - 1)
    return substr(pp, len(bb) + 1, len(pp) - len(bb) - 1)

fn ancestors(path: str) -> str:
    p = normalize(path)
    out = ""
    for i in 0..len(p):
        if char_at(p, i) == "/" && i > 0:
            if len(out) > 0:
                out = out + ","
            out = out + substr(p, 0, i)
    return out

fn rename_node(path: str, name: str) -> str:
    if trim(name) == "":
        return normalize(path)
    if normalize(path) == "/":
        return join_path("/", name)
    par = parent_path(path)
    if par == "":
        return trim(name)
    return join_path(par, name)
