// graphlib - graph size and shape formulas
// Ported subset of Python's graphlib library.

fn max_edges(n: i32) -> i64:
    if n < 2:
        return 0
    return i64(n) * i64(n - 1) / 2

fn max_directed_edges(n: i32) -> i64:
    if n < 2:
        return 0
    return i64(n) * i64(n - 1)

fn edge_density_percent(n: i32, edges: i32) -> f64:
    top = max_edges(n)
    if top <= 0:
        return 0.0
    return f64(edges) * 100.0 / f64(top)

fn triangles_complete(n: i32) -> i64:
    if n < 3:
        return 0
    return i64(n) * i64(n - 1) * i64(n - 2) / 6

fn is_complete(n: i32, edges: i32) -> bool:
    return n >= 1 && i64(edges) == max_edges(n)

fn is_tree(n: i32, edges: i32) -> bool:
    return n >= 1 && i64(edges) == i64(n - 1)
