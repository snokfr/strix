// rich - terminal text helpers (Rich-inspired subset, no printing)
// Ported subset of rich.

fn panel(text: str, width: i32) -> str:
    if width < 4:
        width = 4
    inner = width - 4
    content = text
    if len(content) > inner:
        content = substr(content, 0, inner)
    pad = inner - len(content)
    top = "+" + repeat("-", width - 2) + "+"
    mid = "| " + content + repeat(" ", pad) + " |"
    return top + "\n" + mid + "\n" + top

fn bullet(text: str) -> str:
    return "- " + text

fn table_row(a: str, b: str) -> str:
    return "| " + a + " | " + b + " |"

fn heading(text: str) -> str:
    u = upper(text)
    return u + "\n" + repeat("=", len(u))

fn bar_chart(value: i32, max_value: i32, width: i32) -> str:
    if width < 1:
        width = 1
    if max_value <= 0:
        max_value = 1
    if value < 0:
        value = 0
    if value > max_value:
        value = max_value
    filled = value * width / max_value
    return repeat("#", filled)
