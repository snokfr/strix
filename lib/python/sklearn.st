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
