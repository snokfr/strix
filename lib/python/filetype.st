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

// magic_at is true when `magic` bytes appear at `offset` in data.
fn magic_at(data: str, offset: i32, magic: str) -> bool:
    if offset < 0 || magic == "" || offset + len(magic) > len(data):
        return false
    for i in 0..len(magic):
        if ord(char_at(data, offset + i)) != ord(char_at(magic, i)):
            return false
    return true

// magic_kind detects extra audio, video, archive, and database signatures.
// It gives "" when no signature matches.
fn magic_kind(data: str) -> str:
    n = len(data)
    if n >= 2 && starts_with(data, "BM"):
        return "bmp"
    if n >= 4 && ord(char_at(data, 0)) == 0 && ord(char_at(data, 1)) == 0 && ord(char_at(data, 2)) == 1 && ord(char_at(data, 3)) == 0:
        return "ico"
    if starts_with(data, "ID3"):
        return "mp3"
    if n >= 2 && ord(char_at(data, 0)) == 255 && (ord(char_at(data, 1)) == 251 || ord(char_at(data, 1)) == 243 || ord(char_at(data, 1)) == 242):
        return "mp3"
    if starts_with(data, "OggS"):
        return "ogg"
    if starts_with(data, "fLaC"):
        return "flac"
    if n >= 12 && substr(data, 0, 4) == "RIFF" && substr(data, 8, 4) == "WAVE":
        return "wav"
    if n >= 12 && substr(data, 0, 4) == "RIFF" && substr(data, 8, 4) == "AVI ":
        return "avi"
    if n >= 12 && substr(data, 4, 4) == "ftyp":
        return "mp4"
    if starts_with(data, "Rar!"):
        return "rar"
    if n >= 6 && ord(char_at(data, 0)) == 55 && ord(char_at(data, 1)) == 122 && ord(char_at(data, 2)) == 188 && ord(char_at(data, 3)) == 175 && ord(char_at(data, 4)) == 39 && ord(char_at(data, 5)) == 28:
        return "7z"
    if starts_with(data, "BZh"):
        return "bz2"
    if n >= 5 && ord(char_at(data, 0)) == 253 && ord(char_at(data, 1)) == 55 && ord(char_at(data, 2)) == 122 && ord(char_at(data, 3)) == 88 && ord(char_at(data, 4)) == 90:
        return "xz"
    if starts_with(data, "SQLite format 3"):
        return "sqlite"
    if n >= 4 && ord(char_at(data, 0)) == 26 && ord(char_at(data, 1)) == 69 && ord(char_at(data, 2)) == 223 && ord(char_at(data, 3)) == 163:
        return "webm"
    return ""

// magic_extension gives a file extension for magic_kind results.
fn magic_extension(data: str) -> str:
    k = magic_kind(data)
    if k == "" || k == "webm":
        if k == "webm":
            return ".webm"
        return ""
    return "." + k

// is_audio is true for mp3, ogg, flac, and wav signatures.
fn is_audio(data: str) -> bool:
    k = magic_kind(data)
    return k == "mp3" || k == "ogg" || k == "flac" || k == "wav"

// is_video is true for mp4, avi, and webm signatures.
fn is_video(data: str) -> bool:
    k = magic_kind(data)
    return k == "mp4" || k == "avi" || k == "webm"

// is_svg_text is true when trimmed text starts with an <svg> tag.
fn is_svg_text(data: str) -> bool:
    return starts_with(lower(trim_start(data)), "<svg")

// mime_type gives a MIME type from kind or magic_kind bytes.
fn mime_type(data: str) -> str:
    k = kind(data)
    if k == "png":
        return "image/png"
    if k == "jpeg":
        return "image/jpeg"
    if k == "gif":
        return "image/gif"
    if k == "webp":
        return "image/webp"
    if k == "tiff":
        return "image/tiff"
    if k == "pdf":
        return "application/pdf"
    if k == "zip":
        return "application/zip"
    if k == "gzip":
        return "application/gzip"
    if k == "json":
        return "application/json"
    if k == "html":
        return "text/html"
    if k == "xml":
        return "application/xml"
    if k == "wasm":
        return "application/wasm"
    if k == "elf":
        return "application/x-executable"
    mk = magic_kind(data)
    if mk == "bmp":
        return "image/bmp"
    if mk == "ico":
        return "image/x-icon"
    if mk == "mp3":
        return "audio/mpeg"
    if mk == "ogg":
        return "audio/ogg"
    if mk == "flac":
        return "audio/flac"
    if mk == "wav":
        return "audio/wav"
    if mk == "avi":
        return "video/x-msvideo"
    if mk == "mp4":
        return "video/mp4"
    if mk == "webm":
        return "video/webm"
    if mk == "rar":
        return "application/vnd.rar"
    if mk == "7z":
        return "application/x-7z-compressed"
    if mk == "bz2":
        return "application/x-bzip2"
    if mk == "xz":
        return "application/x-xz"
    if mk == "sqlite":
        return "application/vnd.sqlite3"
    return "application/octet-stream"
