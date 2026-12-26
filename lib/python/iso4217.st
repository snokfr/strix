// iso4217 - ISO currency names, symbols and minor units for common currencies
// Ported subset of Python's iso4217 library.

fn currency_name(code: str) -> str:
    c = upper(trim(code))
    if c == "USD":
        return "US Dollar"
    if c == "EUR":
        return "Euro"
    if c == "GBP":
        return "Pound Sterling"
    if c == "JPY":
        return "Yen"
    if c == "CNY":
        return "Yuan Renminbi"
    if c == "CAD":
        return "Canadian Dollar"
    if c == "AUD":
        return "Australian Dollar"
    if c == "CHF":
        return "Swiss Franc"
    if c == "INR":
        return "Indian Rupee"
    if c == "BRL":
        return "Brazilian Real"
    if c == "MXN":
        return "Mexican Peso"
    if c == "KRW":
        return "Won"
    if c == "SGD":
        return "Singapore Dollar"
    if c == "HKD":
        return "Hong Kong Dollar"
    if c == "NZD":
        return "New Zealand Dollar"
    if c == "SEK":
        return "Swedish Krona"
    if c == "NOK":
        return "Norwegian Krone"
    if c == "DKK":
        return "Danish Krone"
    if c == "PLN":
        return "Zloty"
    if c == "ZAR":
        return "Rand"
    if c == "KWD":
        return "Kuwaiti Dinar"
    return ""

fn symbol(code: str) -> str:
    c = upper(trim(code))
    if c == "USD" || c == "CAD" || c == "AUD" || c == "MXN" || c == "NZD" || c == "SGD" || c == "HKD":
        return "$"
    if c == "EUR":
        return "EUR"
    if c == "GBP":
        return "GBP"
    if c == "JPY" || c == "CNY":
        return "JPY"
    if c == "INR":
        return "INR"
    if c == "BRL":
        return "R$"
    if c == "KRW":
        return "KRW"
    if c == "CHF":
        return "CHF"
    if c == "SEK" || c == "NOK" || c == "DKK":
        return "kr"
    if c == "PLN":
        return "zl"
    if c == "ZAR":
        return "R"
    if c == "KWD":
        return "KD"
    return ""

fn minor_units(code: str) -> i32:
    c = upper(trim(code))
    if c == "JPY" || c == "KRW":
        return 0
    if c == "KWD":
        return 3
    if currency_name(c) != "":
        return 2
    return -1

fn is_currency(code: str) -> bool:
    return currency_name(code) != ""

fn numeric(code: str) -> i32:
    c = upper(trim(code))
    if c == "USD":
        return 840
    if c == "EUR":
        return 978
    if c == "GBP":
        return 826
    if c == "JPY":
        return 392
    if c == "CNY":
        return 156
    if c == "CAD":
        return 124
    if c == "AUD":
        return 36
    if c == "CHF":
        return 756
    if c == "INR":
        return 356
    if c == "BRL":
        return 986
    if c == "MXN":
        return 484
    if c == "KRW":
        return 410
    if c == "SGD":
        return 702
    if c == "HKD":
        return 344
    if c == "NZD":
        return 554
    if c == "SEK":
        return 752
    if c == "NOK":
        return 578
    if c == "DKK":
        return 208
    if c == "PLN":
        return 985
    if c == "ZAR":
        return 710
    if c == "KWD":
        return 414
    return 0

fn currency_codes() -> str:
    return "USD,EUR,GBP,JPY,CNY,CAD,AUD,CHF,INR,BRL,MXN,KRW,SGD,HKD,NZD,SEK,NOK,DKK,PLN,ZAR,KWD"

fn currency_count() -> i32:
    return 21

fn code_for_numeric(num: i32) -> str:
    codes = currency_codes()
    start = 0
    for i in 0..=len(codes):
        if i == len(codes) || char_at(codes, i) == ",":
            c = substr(codes, start, i - start)
            start = i + 1
            if numeric(c) == num:
                return c
    return ""

fn is_zero_decimal(code: str) -> bool:
    return minor_units(code) == 0

fn _pad_minor(n: i32, width: i32) -> str:
    s = str(n)
    while len(s) < width:
        s = "0" + s
    return s

fn format_minor(code: str, minor: i64) -> str:
    c = upper(trim(code))
    mu = minor_units(c)
    if mu < 0:
        return ""
    sign = ""
    units = minor
    if minor < 0:
        sign = "-"
        units = -minor
    if mu == 0:
        return c + " " + sign + str(units)
    if mu == 2:
        whole = units / 100
        frac = i32(units % 100)
        return c + " " + sign + str(whole) + "." + _pad_minor(frac, 2)
    if mu == 3:
        whole = units / 1000
        frac = i32(units % 1000)
        return c + " " + sign + str(whole) + "." + _pad_minor(frac, 3)
    return ""

fn symbol_or_code(code: str) -> str:
    s = symbol(code)
    if s != "":
        return s
    if is_currency(code):
        return upper(trim(code))
    return ""
