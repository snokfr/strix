// locale - number grouping and decimal separators for common locales
// Ported subset of Python's locale library.

fn decimal_separator(loc: str) -> str:
    l = lower(trim(loc))
    if l == "de" || l == "fr" || l == "es" || l == "it" || l == "nl" || l == "pt":
        return ","
    if l == "ru" || l == "pl" || l == "sv" || l == "no" || l == "da" || l == "fi" || l == "tr":
        return ","
    if l == "id" || l == "vi" || l == "ro" || l == "hu" || l == "cs" || l == "sk":
        return ","
    return "."

fn thousands_separator(loc: str) -> str:
    if decimal_separator(loc) == ",":
        return "."
    return ","

fn group_with(n: i64, sep: str) -> str:
    neg = false
    v = n
    if v < 0:
        neg = true
        v = -v
    digits = str(v)
    out = ""
    count = 0
    i = len(digits) - 1
    while i >= 0:
        if count > 0 && count % 3 == 0:
            out = sep + out
        out = char_at(digits, i) + out
        count += 1
        i -= 1
    if neg:
        return "-" + out
    return out

fn format_localized(n: i64, loc: str) -> str:
    return group_with(n, thousands_separator(loc))

fn localized_decimal(integer: i64, fraction: i32, loc: str) -> str:
    f = fraction
    if f < 0:
        f = -f
    f = f % 100
    ft = str(f)
    if f < 10:
        ft = "0" + ft
    return group_with(integer, thousands_separator(loc)) + decimal_separator(loc) + ft

fn format_currency_localized(amount: i64, sym: str, loc: str) -> str:
    if amount < 0:
        return "-" + format_localized(-amount, loc) + " " + sym
    return format_localized(amount, loc) + " " + sym

fn _locale_sep(loc: str) -> i32:
    a = index_of(loc, "_")
    b = index_of(loc, "-")
    if a < 0:
        return b
    if b < 0:
        return a
    if a < b:
        return a
    return b

// language_code gives the lowercase language part of a locale tag.
fn language_code(loc: str) -> str:
    l = lower(trim(loc))
    if l == "":
        return ""
    sep = _locale_sep(l)
    if sep < 0:
        return l
    return substr(l, 0, sep)

// region_code gives the uppercased region/script part after '_' or '-'.
fn region_code(loc: str) -> str:
    t = trim(loc)
    sep = _locale_sep(t)
    if sep < 0 || sep + 1 >= len(t):
        return ""
    return upper(substr(t, sep + 1, len(t) - sep - 1))

// normalize_locale turns "EN-us" into "en_US" style text.
fn normalize_locale(loc: str) -> str:
    lang = language_code(loc)
    if lang == "":
        return ""
    region = region_code(loc)
    if region == "":
        return lang
    return lang + "_" + region

// is_rtl is true for common right-to-left language codes.
fn is_rtl(loc: str) -> bool:
    l = language_code(loc)
    if l == "ar" || l == "he" || l == "fa" || l == "ur" || l == "ps" || l == "sd" || l == "yi" || l == "dv":
        return true
    return false

// locale_name gives an English language name for common codes.
fn locale_name(loc: str) -> str:
    l = language_code(loc)
    if l == "en":
        return "English"
    if l == "de":
        return "German"
    if l == "fr":
        return "French"
    if l == "es":
        return "Spanish"
    if l == "it":
        return "Italian"
    if l == "pt":
        return "Portuguese"
    if l == "nl":
        return "Dutch"
    if l == "ru":
        return "Russian"
    if l == "pl":
        return "Polish"
    if l == "sv":
        return "Swedish"
    if l == "no":
        return "Norwegian"
    if l == "da":
        return "Danish"
    if l == "fi":
        return "Finnish"
    if l == "tr":
        return "Turkish"
    if l == "cs":
        return "Czech"
    if l == "sk":
        return "Slovak"
    if l == "hu":
        return "Hungarian"
    if l == "ro":
        return "Romanian"
    if l == "el":
        return "Greek"
    if l == "he":
        return "Hebrew"
    if l == "ar":
        return "Arabic"
    if l == "hi":
        return "Hindi"
    if l == "ja":
        return "Japanese"
    if l == "ko":
        return "Korean"
    if l == "zh":
        return "Chinese"
    if l == "id":
        return "Indonesian"
    if l == "vi":
        return "Vietnamese"
    if l == "th":
        return "Thai"
    if l == "uk":
        return "Ukrainian"
    return ""

// parse_grouped_number reads an integer with locale grouping marks and
// ignores digits after the locale decimal separator.
fn parse_grouped_number(s: str, loc: str) -> i64:
    t = trim(s)
    code = language_code(loc)
    sep = thousands_separator(code)
    dec = decimal_separator(code)
    out = ""
    for i in 0..len(t):
        c = char_at(t, i)
        if c == " " || c == sep:
            continue
        if c == dec:
            break
        if c == "-" || (c >= "0" && c <= "9"):
            out += c
    return i64(parse_int(out))

// currency_code gives a common ISO currency code from the locale region.
fn currency_code(loc: str) -> str:
    r = region_code(loc)
    if r == "US":
        return "USD"
    if r == "CA":
        return "CAD"
    if r == "AU":
        return "AUD"
    if r == "NZ":
        return "NZD"
    if r == "GB":
        return "GBP"
    if r == "JP":
        return "JPY"
    if r == "CN":
        return "CNY"
    if r == "HK":
        return "HKD"
    if r == "IN":
        return "INR"
    if r == "BR":
        return "BRL"
    if r == "RU":
        return "RUB"
    if r == "CH":
        return "CHF"
    if r == "SE":
        return "SEK"
    if r == "NO":
        return "NOK"
    if r == "DK":
        return "DKK"
    if r == "PL":
        return "PLN"
    if r == "CZ":
        return "CZK"
    if r == "HU":
        return "HUF"
    if r == "TR":
        return "TRY"
    if r == "ZA":
        return "ZAR"
    if r == "MX":
        return "MXN"
    if r == "SG":
        return "SGD"
    if r == "KR":
        return "KRW"
    if r == "TW":
        return "TWD"
    if r == "TH":
        return "THB"
    if r == "ID":
        return "IDR"
    if r == "MY":
        return "MYR"
    if r == "PH":
        return "PHP"
    if r == "VN":
        return "VND"
    if r == "SA":
        return "SAR"
    if r == "AE":
        return "AED"
    if r == "IL":
        return "ILS"
    if r == "EG":
        return "EGP"
    if r == "DE" || r == "FR" || r == "ES" || r == "IT" || r == "NL" || r == "PT" || r == "BE" || r == "AT" || r == "IE" || r == "FI" || r == "GR" || r == "SK" || r == "SI" || r == "EE" || r == "LV" || r == "LT" || r == "LU" || r == "MT" || r == "CY":
        return "EUR"
    return ""
