// user_agents - Read browser, operating system, and device from user-agent text
// Ported subset of Python's user-agents library.

fn browser(ua: str) -> str:
    if contains(ua, "Edg/"):
        return "Edge"
    if contains(ua, "OPR/") || contains(ua, "Opera"):
        return "Opera"
    if contains(ua, "Firefox/"):
        return "Firefox"
    if contains(ua, "Chrome/"):
        return "Chrome"
    if contains(ua, "Safari/"):
        return "Safari"
    if contains(ua, "curl/"):
        return "curl"
    if contains(ua, "PostmanRuntime/"):
        return "Postman"
    return "Unknown"

fn os_name(ua: str) -> str:
    if contains(ua, "Windows NT"):
        return "Windows"
    if contains(ua, "Android"):
        return "Android"
    if contains(ua, "iPhone") || contains(ua, "iPad"):
        return "iOS"
    if contains(ua, "Mac OS X") || contains(ua, "Macintosh"):
        return "macOS"
    if contains(ua, "CrOS"):
        return "ChromeOS"
    if contains(ua, "Linux"):
        return "Linux"
    return "Unknown"

fn is_mobile(ua: str) -> bool:
    if contains(ua, "Mobile") || contains(ua, "Android") || contains(ua, "iPhone"):
        return true
    return contains(ua, "Windows Phone")

fn is_bot(ua: str) -> bool:
    low = lower(ua)
    if contains(low, "bot") || contains(low, "spider") || contains(low, "crawl"):
        return true
    return contains(low, "slurp") || contains(low, "mediapartners")

fn version_of(ua: str, token: str) -> str:
    p = index_of(ua, token + "/")
    if p < 0:
        return ""
    start = p + len(token) + 1
    out = ""
    i = start
    while i < len(ua):
        c = char_at(ua, i)
        o = ord(c)
        if (o >= 48 && o <= 57) || c == "." || c == "_":
            if c == "_":
                out += "."
            else:
                out += c
            i += 1
        else:
            break
    return out

fn device_type(ua: str) -> str:
    if is_bot(ua):
        return "bot"
    if contains(ua, "iPad") || contains(ua, "Tablet"):
        return "tablet"
    if is_mobile(ua):
        return "mobile"
    return "desktop"

fn browser_version(ua: str) -> str:
    b = browser(ua)
    if b == "Edge":
        return version_of(ua, "Edg")
    if b == "Opera":
        return version_of(ua, "OPR")
    if b == "Unknown":
        return ""
    return version_of(ua, b)
