// faker - deterministic fake names, emails, cities, phones, and sentences.
// Ported subset of the Faker package (seeded, repeatable data).

fn _next(state: i64) -> i64:
    return (state * 1103515245 + 12345) % 2147483648

fn _seed(seed: i64) -> i64:
    s = seed
    if s < 0:
        s = -s
    return s % 2147483647 + 1

fn _item(list: str, index: i32) -> str:
    count = 1
    for i in 0..len(list):
        if char_at(list, i) == ",":
            count += 1
    k = index % count
    start = 0
    cur = 0
    for i in 0..=len(list):
        if i == len(list) || char_at(list, i) == ",":
            if cur == k:
                return substr(list, start, i - start)
            cur += 1
            start = i + 1
    return ""

fn _cap(s: str) -> str:
    if len(s) == 0:
        return ""
    return upper(char_at(s, 0)) + substr(s, 1, len(s) - 1)

fn _pad(num: i32, width: i32) -> str:
    s = str(num)
    while len(s) < width:
        s = "0" + s
    return s

fn fake_name(seed: i64) -> str:
    firsts = "Emma,Oliver,Ada,Liam,Mia,Noah,Ava,Leo,Sofia,Ethan,Zoe,Lucas,Nora,Henry,Iris,Sam"
    lasts = "Smith,Johnson,Brown,Taylor,Wilson,Clark,Lewis,Walker,Hall,Young,King,Wright,Scott,Green,Baker,Adams"
    state = _seed(seed)
    f = _item(firsts, i32(state))
    state = _next(state)
    l = _item(lasts, i32(state))
    return _cap(f) + " " + _cap(l)

fn fake_email(seed: i64) -> str:
    name = lower(fake_name(seed))
    out = ""
    for i in 0..len(name):
        c = char_at(name, i)
        if c == " ":
            out = out + "."
        else:
            out = out + c
    state = _next(_seed(seed))
    num = i32(state % 1000)
    return out + "{num}@example.com"

fn fake_city(seed: i64) -> str:
    cities = "Berlin,Paris,Tokyo,Austin,Lima,Oslo,Delhi,Cairo,Rome,Madrid,Seoul,Sydney,Toronto,Dublin,Vienna,Prague"
    state = _seed(seed)
    return _item(cities, i32(state))

fn fake_phone(seed: i64) -> str:
    state = _next(_seed(seed))
    a = i32(state % 1000)
    state = _next(state)
    b = i32(state % 10000)
    return "(555) " + _pad(a, 3) + "-" + _pad(b, 4)

fn fake_sentence(seed: i64) -> str:
    words = "the,quick,brown,fox,jumps,over,lazy,dog,code,runs,fast,strix,learns,well,today"
    state = _seed(seed)
    out = ""
    for i in 0..5:
        state = _next(state)
        w = _item(words, i32(state))
        if i == 0:
            w = _cap(w)
        if len(out) == 0:
            out = w
        else:
            out = out + " " + w
    return out + "."

fn fake_bool(seed: i64) -> bool:
    state = _next(_seed(seed))
    return state % 2 == 0
