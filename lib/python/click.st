// click - command-line text helpers (Click-inspired subset)
// Ported subset of click.

fn style(text: str, color: i32) -> str:
    esc = chr(27)
    return esc + "[" + str(color) + "m" + text + esc + "[0m"

fn option_line(flag: str, help: str) -> str:
    return "  {flag}  {help}"

fn command_help(name: str, desc: str) -> str:
    return "Usage: {name} [OPTIONS]\n\n  {desc}"

fn prompt_label(text: str, default: str) -> str:
    if len(default) > 0:
        return "{text} [{default}]: "
    return "{text}: "

fn confirm_text(question: str, default_yes: bool) -> str:
    if default_yes:
        return "{question} [Y/n]: "
    return "{question} [y/N]: "

fn param_count(line: str) -> i32:
    count = 0
    inword = false
    for i in 0..len(line):
        c = char_at(line, i)
        if c == " " || c == "\t":
            inword = false
        elif !inword:
            count += 1
            inword = true
    return count

fn success(text: str) -> str:
    return style(text, 32)

fn error(text: str) -> str:
    return style(text, 31)

fn warning(text: str) -> str:
    return style(text, 33)

fn info(text: str) -> str:
    return style(text, 36)

fn usage_line(name: str, args: str) -> str:
    a = trim(args)
    if a == "":
        return "Usage: " + name
    return "Usage: " + name + " " + a
