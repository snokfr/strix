// networkx - graph size, density, degree, and tree helpers
// Ported subset of Python's networkx library.

fn complete_edges(nodes: i64) -> i64:
    if nodes < 2:
        return 0
    return nodes * (nodes - 1) / 2

fn directed_edges(nodes: i64) -> i64:
    if nodes < 2:
        return 0
    return nodes * (nodes - 1)

fn density(nodes: i64, edges: i64) -> f64:
    if nodes < 2:
        return 0.0
    max_e = f64(nodes * (nodes - 1)) / 2.0
    return f64(edges) / max_e

fn avg_degree(nodes: i64, edges: i64) -> f64:
    if nodes <= 0:
        return 0.0
    return 2.0 * f64(edges) / f64(nodes)

fn degree_sum(edges: i64) -> i64:
    return edges * 2

fn cyclomatic(nodes: i64, edges: i64, components: i64) -> i64:
    if nodes <= 0:
        return 0
    return edges - nodes + components

fn is_tree(nodes: i64, edges: i64) -> bool:
    if nodes <= 0:
        return false
    return edges == nodes - 1

fn triangles_complete(nodes: i64) -> i64:
    if nodes < 3:
        return 0
    return nodes * (nodes - 1) * (nodes - 2) / 6

fn is_complete(nodes: i64, edges: i64) -> bool:
    if nodes < 0 || edges < 0:
        return false
    return edges == complete_edges(nodes)

fn is_regular(nodes: i64, edges: i64, degree: i64) -> bool:
    if nodes <= 0 || edges < 0 || degree < 0 || degree >= nodes:
        return false
    return edges * 2 == nodes * degree

fn is_forest(nodes: i64, edges: i64, components: i64) -> bool:
    if nodes < 0 || edges < 0 || components < 0 || components > nodes:
        return false
    if nodes == 0:
        return edges == 0 && components == 0
    if components == 0:
        return false
    return edges == nodes - components

fn density_percent(nodes: i64, edges: i64) -> f64:
    return density(nodes, edges) * 100.0

fn avg_degree_directed(nodes: i64, edges: i64) -> f64:
    if nodes <= 0:
        return 0.0
    return f64(edges) / f64(nodes)
