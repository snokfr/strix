// hashlib - SHA-256, SHA-1, MD5, and checksum digests.
// Ported subset of Python's hashlib module: SHA-256, SHA-1, MD5, CRC-32,
// Adler-32, FNV-1a, djb2, and sdbm. Digests are hex text.

fn _hex32(v: i64, digits: i32) -> str:
    hex = "0123456789abcdef"
    out = ""
    x = v & 4294967295
    for i in 0..digits:
        out = char_at(hex, i32(x & 15)) + out
        x = x >> 4
    return out

// _hex_text turns each byte of a string into two hex digits.
fn _hex_text(s: str) -> str:
    out = ""
    for i in 0..len(s):
        out = out + _hex32(i64(ord(char_at(s, i))), 2)
    return out

fn _hex_val(c: str) -> i32:
    if c >= "0" && c <= "9":
        return ord(c) - 48
    if c >= "a" && c <= "f":
        return ord(c) - 87
    if c >= "A" && c <= "F":
        return ord(c) - 55
    return 0

fn _hex_byte(hex: str, idx: i32) -> i32:
    return _hex_val(char_at(hex, idx * 2)) * 16 + _hex_val(char_at(hex, idx * 2 + 1))

fn _rotr32(x: i64, n: i32) -> i64:
    x = x & 4294967295
    return ((x >> i64(n)) | ((x << i64(32 - n)) & 4294967295)) & 4294967295

fn _rotl32(x: i64, n: i32) -> i64:
    x = x & 4294967295
    return ((x << i64(n)) | (x >> i64(32 - n))) & 4294967295

fn _hex_le32(v: i64) -> str:
    x = v & 4294967295
    out = ""
    for i in 0..4:
        out = out + _hex32((x >> i64(i * 8)) & 255, 2)
    return out

// ---- SHA-256 ----

fn _sha256_byte(hex: str, n: i32, padded: i32, bitlen: i64, idx: i32) -> i32:
    if idx < n:
        return _hex_byte(hex, idx)
    if idx == n:
        return 128
    if idx >= padded - 8:
        k = idx - (padded - 8)
        return i32((bitlen >> i64((7 - k) * 8)) & 255)
    return 0

// _sha256_hex_of_hex hashes bytes given as hex text. The hmac library uses it
// for the inner and outer padded hashes.
fn _sha256_hex_of_hex(hex: str) -> str:
    mask = 4294967295
    n = len(hex) / 2
    padded = ((n + 9 + 63) / 64) * 64
    bitlen = i64(n) * 8
    h0: i64 = 1779033703
    h1: i64 = 3144134277
    h2: i64 = 1013904242
    h3: i64 = 2773480762
    h4: i64 = 1359893119
    h5: i64 = 2600822924
    h6: i64 = 528734635
    h7: i64 = 1541459225
    k = [i64(1116352408), i64(1899447441), i64(3049323471), i64(3921009573), i64(961987163), i64(1508970993), i64(2453635748), i64(2870763221), i64(3624381080), i64(310598401), i64(607225278), i64(1426881987), i64(1925078388), i64(2162078206), i64(2614888103), i64(3248222580), i64(3835390401), i64(4022224774), i64(264347078), i64(604807628), i64(770255983), i64(1249150122), i64(1555081692), i64(1996064986), i64(2554220882), i64(2821834349), i64(2952996808), i64(3210313671), i64(3336571891), i64(3584528711), i64(113926993), i64(338241895), i64(666307205), i64(773529912), i64(1294757372), i64(1396182291), i64(1695183700), i64(1986661051), i64(2177026350), i64(2456956037), i64(2730485921), i64(2820302411), i64(3259730800), i64(3345764771), i64(3516065817), i64(3600352804), i64(4094571909), i64(275423344), i64(430227734), i64(506948616), i64(659060556), i64(883997877), i64(958139571), i64(1322822218), i64(1537002063), i64(1747873779), i64(1955562222), i64(2024104815), i64(2227730452), i64(2361852424), i64(2428436474), i64(2756734187), i64(3204031479), i64(3329325298)]
    w = [i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0)]
    blocks = padded / 64
    for b in 0..blocks:
        for j in 0..16:
            base = b * 64 + j * 4
            w[j] = (i64(_sha256_byte(hex, n, padded, bitlen, base)) << i64(24)) | (i64(_sha256_byte(hex, n, padded, bitlen, base + 1)) << i64(16)) | (i64(_sha256_byte(hex, n, padded, bitlen, base + 2)) << i64(8)) | i64(_sha256_byte(hex, n, padded, bitlen, base + 3))
        a = h0
        bb = h1
        c = h2
        d = h3
        e = h4
        f = h5
        g = h6
        h = h7
        for t in 0..64:
            wt: i64 = 0
            if t < 16:
                wt = w[t]
            else:
                x15 = w[(t - 15) % 16]
                x2 = w[(t - 2) % 16]
                s0 = _rotr32(x15, 7) ^ _rotr32(x15, 18) ^ (x15 >> i64(3))
                s1 = _rotr32(x2, 17) ^ _rotr32(x2, 19) ^ (x2 >> i64(10))
                wt = (w[t % 16] + s0 + w[(t - 7) % 16] + s1) & mask
                w[t % 16] = wt
            big_s1 = _rotr32(e, 6) ^ _rotr32(e, 11) ^ _rotr32(e, 25)
            ch = ((e & f) ^ ((e ^ mask) & g)) & mask
            temp1 = (h + big_s1 + ch + k[t] + wt) & mask
            big_s0 = _rotr32(a, 2) ^ _rotr32(a, 13) ^ _rotr32(a, 22)
            maj = ((a & bb) ^ (a & c) ^ (bb & c)) & mask
            temp2 = (big_s0 + maj) & mask
            h = g
            g = f
            f = e
            e = (d + temp1) & mask
            d = c
            c = bb
            bb = a
            a = (temp1 + temp2) & mask
        h0 = (h0 + a) & mask
        h1 = (h1 + bb) & mask
        h2 = (h2 + c) & mask
        h3 = (h3 + d) & mask
        h4 = (h4 + e) & mask
        h5 = (h5 + f) & mask
        h6 = (h6 + g) & mask
        h7 = (h7 + h) & mask
    return _hex32(h0, 8) + _hex32(h1, 8) + _hex32(h2, 8) + _hex32(h3, 8) + _hex32(h4, 8) + _hex32(h5, 8) + _hex32(h6, 8) + _hex32(h7, 8)

fn sha256_hex(s: str) -> str:
    return _sha256_hex_of_hex(_hex_text(s))

// ---- SHA-1 ----

fn _text_byte_be(s: str, n: i32, padded: i32, bitlen: i64, idx: i32) -> i32:
    if idx < n:
        return ord(char_at(s, idx))
    if idx == n:
        return 128
    if idx >= padded - 8:
        k = idx - (padded - 8)
        return i32((bitlen >> i64((7 - k) * 8)) & 255)
    return 0

fn sha1_hex(s: str) -> str:
    mask = 4294967295
    n = len(s)
    padded = ((n + 9 + 63) / 64) * 64
    bitlen = i64(n) * 8
    h0: i64 = 1732584193
    h1: i64 = 4023233417
    h2: i64 = 2562383102
    h3: i64 = 271733878
    h4: i64 = 3285377520
    w = [i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0)]
    blocks = padded / 64
    for b in 0..blocks:
        for j in 0..16:
            base = b * 64 + j * 4
            w[j] = (i64(_text_byte_be(s, n, padded, bitlen, base)) << i64(24)) | (i64(_text_byte_be(s, n, padded, bitlen, base + 1)) << i64(16)) | (i64(_text_byte_be(s, n, padded, bitlen, base + 2)) << i64(8)) | i64(_text_byte_be(s, n, padded, bitlen, base + 3))
        a = h0
        bb = h1
        c = h2
        d = h3
        e = h4
        for t in 0..80:
            wt: i64 = 0
            if t < 16:
                wt = w[t]
            else:
                wt = _rotl32(w[(t - 3) % 16] ^ w[(t - 8) % 16] ^ w[(t - 14) % 16] ^ w[(t - 16) % 16], 1)
                w[t % 16] = wt
            f: i64 = 0
            kc: i64 = 0
            if t < 20:
                f = (bb & c) | ((bb ^ mask) & d)
                kc = 1518500249
            elif t < 40:
                f = bb ^ c ^ d
                kc = 1859775393
            elif t < 60:
                f = (bb & c) | (bb & d) | (c & d)
                kc = 2400959708
            else:
                f = bb ^ c ^ d
                kc = 3395469782
            f = f & mask
            temp = (_rotl32(a, 5) + f + e + kc + wt) & mask
            e = d
            d = c
            c = _rotl32(bb, 30)
            bb = a
            a = temp
        h0 = (h0 + a) & mask
        h1 = (h1 + bb) & mask
        h2 = (h2 + c) & mask
        h3 = (h3 + d) & mask
        h4 = (h4 + e) & mask
    return _hex32(h0, 8) + _hex32(h1, 8) + _hex32(h2, 8) + _hex32(h3, 8) + _hex32(h4, 8)

// ---- MD5 ----

fn _text_byte_le(s: str, n: i32, padded: i32, bitlen: i64, idx: i32) -> i32:
    if idx < n:
        return ord(char_at(s, idx))
    if idx == n:
        return 128
    if idx >= padded - 8:
        k = idx - (padded - 8)
        return i32((bitlen >> i64(k * 8)) & 255)
    return 0

fn _md5_k(t: i32) -> i64:
    return i64(floor(abs(sin(f64(t + 1))) * 4294967296.0))

fn _md5_shift(t: i32) -> i32:
    j = t % 4
    if t < 16:
        if j == 0:
            return 7
        if j == 1:
            return 12
        if j == 2:
            return 17
        return 22
    if t < 32:
        if j == 0:
            return 5
        if j == 1:
            return 9
        if j == 2:
            return 14
        return 20
    if t < 48:
        if j == 0:
            return 4
        if j == 1:
            return 11
        if j == 2:
            return 16
        return 23
    if j == 0:
        return 6
    if j == 1:
        return 10
    if j == 2:
        return 15
    return 21

fn md5_hex(s: str) -> str:
    mask = 4294967295
    n = len(s)
    padded = ((n + 9 + 63) / 64) * 64
    bitlen = i64(n) * 8
    ha: i64 = 1732584193
    hb: i64 = 4023233417
    hc: i64 = 2562383102
    hd: i64 = 271733878
    w = [i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0)]
    blocks = padded / 64
    for b in 0..blocks:
        for j in 0..16:
            base = b * 64 + j * 4
            w[j] = i64(_text_byte_le(s, n, padded, bitlen, base)) | (i64(_text_byte_le(s, n, padded, bitlen, base + 1)) << i64(8)) | (i64(_text_byte_le(s, n, padded, bitlen, base + 2)) << i64(16)) | (i64(_text_byte_le(s, n, padded, bitlen, base + 3)) << i64(24))
        a = ha
        bb = hb
        c = hc
        d = hd
        for t in 0..64:
            f: i64 = 0
            g: i32 = 0
            if t < 16:
                f = (bb & c) | ((bb ^ mask) & d)
                g = t
            elif t < 32:
                f = (d & bb) | ((d ^ mask) & c)
                g = (5 * t + 1) % 16
            elif t < 48:
                f = bb ^ c ^ d
                g = (3 * t + 5) % 16
            else:
                f = c ^ (bb | (d ^ mask))
                g = (7 * t) % 16
            f = f & mask
            fb = (a + f + _md5_k(t) + w[g]) & mask
            temp = d
            d = c
            c = bb
            bb = (bb + _rotl32(fb, _md5_shift(t))) & mask
            a = temp
        ha = (ha + a) & mask
        hb = (hb + bb) & mask
        hc = (hc + c) & mask
        hd = (hd + d) & mask
    return _hex_le32(ha) + _hex_le32(hb) + _hex_le32(hc) + _hex_le32(hd)

fn crc32_hex(s: str) -> str:
    crc = 4294967295
    for i in 0..len(s):
        crc = crc ^ i64(ord(char_at(s, i)))
        for k in 0..8:
            if (crc & 1) == 1:
                crc = (crc >> 1) ^ 3988292384
            else:
                crc = crc >> 1
    return _hex32(crc ^ 4294967295, 8)

fn adler32(s: str) -> i64:
    a = 1
    b = 0
    for i in 0..len(s):
        a = (a + ord(char_at(s, i))) % 65521
        b = (b + a) % 65521
    return i64(b) * 65536 + i64(a)

fn adler32_hex(s: str) -> str:
    return _hex32(adler32(s), 8)

fn fnv1a32(s: str) -> i64:
    h = 2166136261
    for i in 0..len(s):
        h = h ^ i64(ord(char_at(s, i)))
        h = (h * 16777619) & 4294967295
    return h

fn djb2(s: str) -> i64:
    h = i64(5381)
    for i in 0..len(s):
        h = (h * 33 + i64(ord(char_at(s, i)))) & 4294967295
    return h

fn sdbm(s: str) -> i64:
    h = i64(0)
    for i in 0..len(s):
        h = (i64(ord(char_at(s, i))) + (h << 6) + (h << 16) - h) & 4294967295
    return h

fn text_to_hex(s: str) -> str:
    return _hex_text(s)

fn hex_to_i64(hex: str) -> i64:
    t = lower(trim(hex))
    if len(t) == 0 || len(t) > 15:
        return -1
    v: i64 = 0
    for i in 0..len(t):
        c = char_at(t, i)
        ok = (c >= "0" && c <= "9") || (c >= "a" && c <= "f")
        if !ok:
            return -1
        v = v * 16 + i64(_hex_val(c))
    return v

fn i64_to_hex(v: i64) -> str:
    if v == 0:
        return "0"
    x: i64 = v
    neg = false
    if x < 0:
        neg = true
        x = -x
    digits = "0123456789abcdef"
    out = ""
    while x > 0:
        out = char_at(digits, i32(x % 16)) + out
        x = x / 16
    if neg:
        return "-" + out
    return out

fn xor_hex(a: str, b: str) -> str:
    n = len(a)
    if len(b) < n:
        n = len(b)
    n = n - (n % 2)
    out = ""
    i = 0
    while i < n:
        va = _hex_val(char_at(a, i)) * 16 + _hex_val(char_at(a, i + 1))
        vb = _hex_val(char_at(b, i)) * 16 + _hex_val(char_at(b, i + 1))
        out = out + _hex32(i64(va ^ vb), 2)
        i += 2
    return out

fn sha256_hex_twice(s: str) -> str:
    return sha256_hex(sha256_hex(s))
