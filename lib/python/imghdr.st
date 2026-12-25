// imghdr - Detect common image formats from the first bytes of data
// Ported subset of Python's imghdr module.

fn is_png(data: str) -> bool:
    if len(data) < 8:
        return false
    return ord(char_at(data, 0)) == 137 && substr(data, 1, 3) == "PNG"

fn is_jpeg(data: str) -> bool:
    if len(data) < 3:
        return false
    return ord(char_at(data, 0)) == 255 && ord(char_at(data, 1)) == 216 && ord(char_at(data, 2)) == 255

fn what(data: str) -> str:
    if is_png(data):
        return "png"
    if is_jpeg(data):
        return "jpeg"
    if starts_with(data, "GIF87a") || starts_with(data, "GIF89a"):
        return "gif"
    if starts_with(data, "BM"):
        return "bmp"
    if starts_with(data, "RIFF") && len(data) >= 12 && substr(data, 8, 4) == "WEBP":
        return "webp"
    if starts_with(data, "II*") || starts_with(data, "MM"):
        if len(data) >= 4 && (ord(char_at(data, 2)) == 42 || ord(char_at(data, 3)) == 42):
            return "tiff"
    return ""

fn is_image(data: str) -> bool:
    return what(data) != ""

fn extension_of(kind: str) -> str:
    k = lower(trim(kind))
    if k == "jpeg":
        return "jpg"
    if k == "tiff":
        return "tif"
    if k == "png" || k == "gif" || k == "bmp" || k == "webp":
        return k
    return ""
