// uu - Encode and decode text in uuencode form (6-bit groups of 3 bytes)
// Ported subset of Python's uu module.

fn uu_char(v: i32) -> str:
    if v < 0 || v > 63:
        return " "
    return chr(v + 32)

fn encode_line(chunk: str) -> str:
    n = len(chunk)
    out = ""
    i = 0
    while i < n:
        b0 = ord(char_at(chunk, i))
        b1 = 0
        b2 = 0
        if i + 1 < n:
            b1 = ord(char_at(chunk, i + 1))
        if i + 2 < n:
            b2 = ord(char_at(chunk, i + 2))
        out += uu_char(b0 >> 2)
        out += uu_char(((b0 & 3) << 4) | (b1 >> 4))
        out += uu_char(((b1 & 15) << 2) | (b2 >> 6))
        out += uu_char(b2 & 63)
        i += 3
    return out

fn encode(data: str) -> str:
    out = ""
    i = 0
    while i < len(data):
        n = len(data) - i
        if n > 45:
            n = 45
        out += chr(n + 32) + encode_line(substr(data, i, n)) + "\n"
        i += n
    out += chr(96) + "\n"
    return out

fn decode(data: str) -> str:
    out = ""
    i = 0
    while i < len(data):
        line = ""
        eol = index_of(substr(data, i, len(data) - i), "\n")
        if eol < 0:
            line = substr(data, i, len(data) - i)
            i = len(data)
        else:
            line = substr(data, i, eol)
            i += eol + 1
        if len(line) == 0:
            continue
        n = ord(char_at(line, 0)) - 32
        if n <= 0:
            break
        pos = 1
        made = 0
        while made < n && pos + 3 < len(line):
            c0 = ord(char_at(line, pos)) - 32
            c1 = 32
            c2 = 32
            c3 = 32
            if pos + 1 < len(line):
                c1 = ord(char_at(line, pos + 1)) - 32
            if pos + 2 < len(line):
                c2 = ord(char_at(line, pos + 2)) - 32
            if pos + 3 < len(line):
                c3 = ord(char_at(line, pos + 3)) - 32
            b0 = (c0 << 2) | (c1 >> 4)
            out += chr(b0 & 255)
            made += 1
            if made < n:
                b1 = ((c1 & 15) << 4) | (c2 >> 2)
                out += chr(b1 & 255)
                made += 1
            if made < n:
                b2 = ((c2 & 3) << 6) | c3
                out += chr(b2 & 255)
                made += 1
            pos += 4
    return out

fn encoded_len(length: i32) -> i32:
    if length <= 0:
        return 0
    lines = (length + 44) / 45
    return lines * 2 + 4 * ((length + 2) / 3)

fn is_uuencoded(data: str) -> bool:
    if len(data) == 0 || !contains(data, "\n"):
        return false
    o = ord(char_at(data, 0))
    return o >= 33 && o <= 96

fn line_count(data: str) -> i32:
    if len(data) == 0:
        return 0
    count = 1
    for i in 0..len(data):
        if char_at(data, i) == "\n":
            count += 1
    if char_at(data, len(data) - 1) == "\n":
        count -= 1
    return count

fn max_line_length(data: str) -> i32:
    s = data + "\n"
    best = 0
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            n = i - start
            if n > best:
                best = n
            start = i + 1
    return best

fn encoded_line_count(length: i32) -> i32:
    if length <= 0:
        return 0
    return (length + 44) / 45

fn uu_length_char(line: str) -> i32:
    if len(line) == 0:
        return -1
    v = ord(char_at(line, 0)) - 32
    if v < 0 || v > 64:
        return -1
    if v == 64:
        return 0
    return v

fn roundtrip_ok(data: str) -> bool:
    return decode(encode(data)) == data
