// sklearn - distances and score helpers
// Ported subset of the scikit-learn package.

fn euclidean2(x1: f64, y1: f64, x2: f64, y2: f64) -> f64:
    dx = x1 - x2
    dy = y1 - y2
    return sqrt(dx * dx + dy * dy)

fn manhattan2(x1: f64, y1: f64, x2: f64, y2: f64) -> f64:
    return abs(x1 - x2) + abs(y1 - y2)

fn accuracy(correct: i32, total: i32) -> f64:
    if total <= 0:
        return 0.0
    return f64(correct) / f64(total)

fn mse2(a1: f64, p1: f64, a2: f64, p2: f64) -> f64:
    d1 = a1 - p1
    d2 = a2 - p2
    return (d1 * d1 + d2 * d2) / 2.0

fn precision(tp: i32, fp: i32) -> f64:
    total = tp + fp
    if total <= 0:
        return 0.0
    return f64(tp) / f64(total)

fn recall(tp: i32, missed: i32) -> f64:
    total = tp + missed
    if total <= 0:
        return 0.0
    return f64(tp) / f64(total)

fn f1_score(prec: f64, rec: f64) -> f64:
    s = prec + rec
    if s == 0.0:
        return 0.0
    return 2.0 * prec * rec / s

fn specificity(tn: i32, fp: i32) -> f64:
    total = i64(tn) + i64(fp)
    if total <= 0:
        return 0.0
    return f64(tn) / f64(total)

fn mcc(tp: i32, tn: i32, fp: i32, fn_count: i32) -> f64:
    num = i64(tp) * i64(tn) - i64(fp) * i64(fn_count)
    a = i64(tp) + i64(fp)
    b = i64(tp) + i64(fn_count)
    c = i64(tn) + i64(fp)
    d = i64(tn) + i64(fn_count)
    den = sqrt(f64(a) * f64(b) * f64(c) * f64(d))
    if den == 0.0:
        return 0.0
    return f64(num) / den

fn mae2(a1: f64, p1: f64, a2: f64, p2: f64) -> f64:
    return (abs(a1 - p1) + abs(a2 - p2)) / 2.0

fn cosine_similarity(x1: f64, y1: f64, x2: f64, y2: f64) -> f64:
    dot = x1 * x2 + y1 * y2
    n1 = sqrt(x1 * x1 + y1 * y1)
    n2 = sqrt(x2 * x2 + y2 * y2)
    if n1 == 0.0 || n2 == 0.0:
        return 0.0
    return dot / (n1 * n2)

fn r2_score(ss_res: f64, ss_tot: f64) -> f64:
    if ss_tot == 0.0:
        return 0.0
    return 1.0 - ss_res / ss_tot
