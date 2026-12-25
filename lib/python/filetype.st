// filetype - Detect file kinds from magic bytes in text data
// Ported subset of Python's filetype library.

fn lower_trim(s: str) -> str:
    return lower(trim(s))

fn kind(data: str) -> str:
    if len(data) == 0:
        return ""
    if len(data) >= 4 && ord(char_at(data, 0)) == 137 && substr(data, 1, 3) == "PNG":
        return "png"
    if len(data) >= 3 && ord(char_at(data, 0)) == 255 && ord(char_at(data, 1)) == 216 && ord(char_at(data, 2)) == 255:
        return "jpeg"
    if starts_with(data, "GIF87a") || starts_with(data, "GIF89a"):
        return "gif"
    if len(data) >= 4 && substr(data, 0, 4) == "%PDF":
        return "pdf"
    if len(data) >= 4 && substr(data, 0, 2) == "PK" && ord(char_at(data, 2)) == 3 && ord(char_at(data, 3)) == 4:
        return "zip"
    if len(data) >= 2 && ord(char_at(data, 0)) == 31 && ord(char_at(data, 1)) == 139:
        return "gzip"
    if starts_with(data, chr(127) + "ELF"):
        return "elf"
    if len(data) >= 4 && ord(char_at(data, 0)) == 0 && substr(data, 1, 3) == "asm":
        return "wasm"
    if len(data) >= 12 && substr(data, 0, 4) == "RIFF" && substr(data, 8, 4) == "WEBP":
        return "webp"
    if len(data) >= 4 && starts_with(data, "II*") && ord(char_at(data, 3)) == 0:
        return "tiff"
    low = lower_trim(data)
    if starts_with(low, "<!doctype html") || starts_with(low, "<html"):
        return "html"
    if starts_with(low, "<?xml"):
        return "xml"
    if starts_with(data, chr(123)):
        return "json"
    if starts_with(data, "[") && ends_with(trim(data), "]"):
        return "json"
    return "unknown"

fn extension(data: str) -> str:
    k = kind(data)
    if k == "jpeg":
        return ".jpg"
    if k == "tiff":
        return ".tif"
    if k == "unknown" || k == "":
        return ""
    return "." + k

fn is_archive(data: str) -> bool:
    k = kind(data)
    return k == "zip" || k == "gzip"

fn is_document(data: str) -> bool:
    k = kind(data)
    return k == "pdf" || k == "html" || k == "xml" || k == "json"

fn is_image(data: str) -> bool:
    k = kind(data)
    if k == "png" || k == "jpeg" || k == "gif" || k == "webp" || k == "tiff":
        return true
    return false
