// bitmath - binary byte unit conversions
// Ported subset of Python's bitmath library.

fn kib(n: f64) -> f64:
    return n * 1024.0

fn mib(n: f64) -> f64:
    return n * 1048576.0

fn gib(n: f64) -> f64:
    return n * 1073741824.0

fn tib(n: f64) -> f64:
    return n * 1099511627776.0

fn bytes_to_kib(bytes: f64) -> f64:
    return bytes / 1024.0

fn bytes_to_mib(bytes: f64) -> f64:
    return bytes / 1048576.0

fn unit_factor(unit: str) -> i64:
    if unit == "B" {
        return i64(1)
    }
    if unit == "KiB" {
        return i64(1024)
    }
    if unit == "MiB" {
        return i64(1048576)
    }
    if unit == "GiB" {
        return i64(1073741824)
    }
    if unit == "TiB" {
        return i64(1099511627776)
    }
    return i64(-1)

fn to_bytes(value: f64, unit: str) -> f64:
    f = unit_factor(unit)
    if f < 0 {
        return -1.0
    }
    return value * f64(f)

fn pib(n: f64) -> f64:
    return n * 1125899906842624.0

fn bytes_to_gib(bytes: f64) -> f64:
    return bytes / 1073741824.0

fn bytes_to_tib(bytes: f64) -> f64:
    return bytes / 1099511627776.0

fn bytes_to_pib(bytes: f64) -> f64:
    return bytes / 1125899906842624.0

fn kib_to_bytes(n: f64) -> f64:
    return n * 1024.0

fn mib_to_bytes(n: f64) -> f64:
    return n * 1048576.0

fn gib_to_bytes(n: f64) -> f64:
    return n * 1073741824.0

fn tib_to_bytes(n: f64) -> f64:
    return n * 1099511627776.0
