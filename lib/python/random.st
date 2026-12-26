// random - deterministic pseudo-random numbers without hidden state
// Ported subset of Python's random library. Every call takes a seed and
// returns the same result for the same seed; use next_seed to advance it.

fn next_seed(seed: i32) -> i32:
    s = seed % 2147483647
    if s <= 0:
        s += 2147483646
    v = i64(s) * 16807
    v = v % 2147483647
    return i32(v)

fn next_unit(seed: i32) -> f64:
    return f64(next_seed(seed)) / 2147483647.0

fn randint(seed: i32, lo: i32, hi: i32) -> i32:
    if hi < lo:
        return lo
    span = i64(hi) - i64(lo) + 1
    v = i64(next_seed(seed))
    return i32(i64(lo) + v % span)

fn randfloat(seed: i32, lo: f64, hi: f64) -> f64:
    if hi < lo:
        return lo
    return lo + next_unit(seed) * (hi - lo)

fn randrange(seed: i32, start: i32, stop: i32, stride: i32) -> i32:
    if stride == 0:
        return start
    count: i64 = 0
    if stride > 0:
        if start >= stop:
            return start
        count = (i64(stop) - i64(start) + i64(stride) - 1) / i64(stride)
    else:
        if start <= stop:
            return start
        width = i64(0) - i64(stride)
        count = (i64(start) - i64(stop) + width - 1) / width
    if count <= 2147483647:
        idx = randint(seed, 0, i32(count - 1))
        return i32(i64(start) + i64(idx) * i64(stride))
    // A wide range (up to 2^32 - 1 values) needs a 64-bit draw: casting
    // count - 1 to i32 would wrap negative and collapse to start.
    a = i64(next_seed(seed))
    b = i64(next_seed(next_seed(seed)))
    r = (a * 65536 + b) % count
    return i32(i64(start) + r * i64(stride))

fn coin_flip(seed: i32) -> bool:
    return randint(seed, 0, 1) == 1

fn shuffle_index(seed: i32, n: i32) -> i32:
    if n <= 0:
        return 0
    return randint(seed, 0, n - 1)

fn seed_from_text(text: str) -> i32:
    h = i64(5381)
    for i in 0..len(text):
        h = (h * 31 + i64(ord(char_at(text, i)))) % 2147483647
    return i32(h)

fn _item_at(items: str, index: i32) -> str:
    s = items + ","
    cur = 0
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == ",":
            if cur == index:
                return trim(substr(s, start, i - start))
            cur += 1
            start = i + 1
    return ""

fn _item_count(items: str) -> i32:
    if trim(items) == "":
        return 0
    n = 1
    for i in 0..len(items):
        if char_at(items, i) == ",":
            n += 1
    return n

// choice picks one trimmed item from comma-separated text.
fn choice(seed: i32, items: str) -> str:
    n = _item_count(items)
    if n == 0:
        return ""
    return _item_at(items, randint(seed, 0, n - 1))

// weighted_index picks an index using non-negative comma-separated weights.
fn weighted_index(seed: i32, weights: str) -> i32:
    n = _item_count(weights)
    if n == 0:
        return 0
    total = 0.0
    for i in 0..n:
        w = parse_float(_item_at(weights, i))
        if w > 0.0:
            total = total + w
    if total <= 0.0:
        return 0
    pick = next_unit(seed) * total
    acc = 0.0
    for i in 0..n:
        w = parse_float(_item_at(weights, i))
        if w > 0.0:
            acc = acc + w
            if pick < acc:
                return i
    return n - 1

// gauss returns a deterministic normal value using Box-Muller.
fn gauss(seed: i32, mean: f64, sd: f64) -> f64:
    u1 = next_unit(seed)
    if u1 <= 0.0:
        u1 = 0.0000001
    u2 = next_unit(next_seed(seed))
    z = sqrt(0.0 - 2.0 * log(u1)) * cos(6.283185307179586 * u2)
    return mean + sd * z

// shuffle_order returns a comma-separated permutation of 0..n-1 chosen
// without repeats from the seed.
fn shuffle_order(seed: i32, n: i32) -> str:
    if n <= 0:
        return ""
    used = ","
    out = ""
    st = seed
    for k in 0..n:
        idx = 0
        for tries in 0..10000:
            st = next_seed(st)
            idx = randint(st, 0, n - 1)
            if !contains(used, "," + str(idx) + ","):
                break
        used = used + str(idx) + ","
        if k > 0:
            out = out + ","
        out = out + str(idx)
    return out

// pick_int picks one integer from comma-separated text.
fn pick_int(seed: i32, items: str) -> i32:
    n = _item_count(items)
    if n == 0:
        return 0
    return parse_int(_item_at(items, randint(seed, 0, n - 1)))

// pick_float picks one decimal from comma-separated text.
fn pick_float(seed: i32, items: str) -> f64:
    n = _item_count(items)
    if n == 0:
        return 0.0
    return parse_float(_item_at(items, randint(seed, 0, n - 1)))

// sample_indices picks k distinct indices from 0..n-1, in shuffle order.
fn sample_indices(seed: i32, n: i32, k: i32) -> str:
    if n <= 0 || k <= 0:
        return ""
    if k > n:
        k = n
    order = shuffle_order(seed, n)
    out = ""
    for i in 0..k:
        if i > 0:
            out = out + ","
        out = out + _item_at(order, i)
    return out

// weighted_choice picks an item using matching comma-separated weights.
fn weighted_choice(seed: i32, items: str, weights: str) -> str:
    idx = weighted_index(seed, weights)
    return _item_at(items, idx)

// permutation_text returns the comma-separated items in seeded shuffle order.
fn permutation_text(seed: i32, items: str) -> str:
    n = _item_count(items)
    if n == 0:
        return ""
    order = shuffle_order(seed, n)
    out = ""
    for i in 0..n:
        if i > 0:
            out = out + ","
        out = out + _item_at(items, parse_int(_item_at(order, i)))
    return out

// dice_roll gives a seeded roll from 1 to sides.
fn dice_roll(seed: i32, sides: i32) -> i32:
    if sides <= 0:
        return 0
    return randint(seed, 1, sides)

// bernoulli gives true with probability p.
fn bernoulli(seed: i32, p: f64) -> bool:
    if p <= 0.0:
        return false
    if p >= 1.0:
        return true
    return next_unit(seed) < p
