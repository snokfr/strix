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

fn cycle_rank(n: i32, edges: i32, components: i32) -> i64:
    if n < 0 || edges < 0 || components < 0:
        return 0
    return i64(edges) - i64(n) + i64(components)

fn avg_degree(n: i32, edges: i32) -> f64:
    if n <= 0:
        return 0.0
    return 2.0 * f64(edges) / f64(n)

fn directed_density(n: i32, edges: i32) -> f64:
    top = max_directed_edges(n)
    if top <= 0:
        return 0.0
    return f64(edges) * 100.0 / f64(top)

fn max_bipartite_edges(a: i32, b: i32) -> i64:
    if a < 0 || b < 0:
        return 0
    return i64(a) * i64(b)

fn is_forest(n: i32, edges: i32, components: i32) -> bool:
    if n < 1 || components < 1 || components > n:
        return false
    return i64(edges) == i64(n) - i64(components)

fn path_edges(n: i32) -> i64:
    if n < 1:
        return 0
    return i64(n - 1)
