// zxcvbn - password strength estimate from length and character classes
// Ported subset of Python's zxcvbn library.
// This is a simple teaching heuristic, not a security audit.

fn char_pool_size(s: str) -> i32:
    has_lower = false
    has_upper = false
    has_digit = false
    has_symbol = false
    has_other = false
    for i in 0..len(s):
        o = ord(char_at(s, i))
        if o >= 97 && o <= 122:
            has_lower = true
        elif o >= 65 && o <= 90:
            has_upper = true
        elif o >= 48 && o <= 57:
            has_digit = true
        elif o >= 32 && o <= 126:
            has_symbol = true
        else:
            has_other = true
    pool = 0
    if has_lower:
        pool += 26
    if has_upper:
        pool += 26
    if has_digit:
        pool += 10
    if has_symbol:
        pool += 33
    if has_other:
        pool += 100
    return pool

fn entropy_bits(s: str) -> f64:
    if len(s) == 0:
        return 0.0
    pool = char_pool_size(s)
    if pool <= 1:
        return 0.0
    return f64(len(s)) * log2(f64(pool))

fn is_common_password(s: str) -> bool:
    t = lower(trim(s))
    if t == "password" || t == "password1" || t == "passw0rd":
        return true
    if t == "123456" || t == "12345678" || t == "123456789" || t == "12345" || t == "111111" || t == "000000":
        return true
    if t == "qwerty" || t == "abc123" || t == "letmein" || t == "monkey" || t == "dragon":
        return true
    if t == "football" || t == "iloveyou" || t == "admin" || t == "welcome" || t == "master":
        return true
    return false

fn score(s: str) -> i32:
    if len(s) < 6 || is_common_password(s):
        return 0
    bits = entropy_bits(s)
    if bits < 10.0:
        return 0
    if bits < 20.0:
        return 1
    if bits < 30.0:
        return 2
    if bits < 40.0:
        return 3
    return 4

fn feedback(s: str) -> str:
    if is_common_password(s):
        return "very weak: common password"
    sc = score(s)
    if sc == 0:
        return "very weak"
    if sc == 1:
        return "weak"
    if sc == 2:
        return "fair"
    if sc == 3:
        return "good"
    return "strong"

fn crack_time_label(s: str) -> str:
    bits = entropy_bits(s)
    if is_common_password(s) || bits < 10.0:
        return "instant"
    if bits < 20.0:
        return "minutes"
    if bits < 30.0:
        return "hours"
    if bits < 40.0:
        return "days"
    if bits < 60.0:
        return "years"
    return "centuries"

fn has_lowercase(s: str) -> bool:
    for i in 0..len(s):
        o = ord(char_at(s, i))
        if o >= 97 && o <= 122:
            return true
    return false

fn has_uppercase(s: str) -> bool:
    for i in 0..len(s):
        o = ord(char_at(s, i))
        if o >= 65 && o <= 90:
            return true
    return false

fn has_digit_char(s: str) -> bool:
    for i in 0..len(s):
        o = ord(char_at(s, i))
        if o >= 48 && o <= 57:
            return true
    return false

fn has_symbol_char(s: str) -> bool:
    for i in 0..len(s):
        o = ord(char_at(s, i))
        if o >= 32 && o <= 126:
            is_letter = (o >= 65 && o <= 90) || (o >= 97 && o <= 122)
            is_digit = o >= 48 && o <= 57
            if !is_letter && !is_digit:
                return true
    return false

fn unique_char_count(s: str) -> i32:
    n = 0
    for i in 0..len(s):
        c = char_at(s, i)
        seen = false
        for j in 0..i:
            if char_at(s, j) == c:
                seen = true
                break
        if !seen:
            n += 1
    return n

fn is_strong(s: str) -> bool:
    return score(s) >= 3
