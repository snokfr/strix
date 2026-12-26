// mimetypes - Guess MIME types from file extensions and back
// Ported subset of Python's mimetypes module.

fn extension_of(filename: str) -> str:
    // Returns the extension without the dot, in lowercase, or "".
    t = trim(filename)
    dot = len(t) - 1 - index_of(reverse(t), ".")
    if dot <= 0 || dot >= len(t) - 1:
        return ""
    // Ignore dots in folder names (before the last slash).
    rev = reverse(t)
    slash_rev = index_of(rev, "/")
    if slash_rev >= 0:
        slash = len(t) - 1 - slash_rev
        if dot < slash:
            return ""
    return lower(substr(t, dot + 1, len(t) - dot - 1))

fn guess_type(filename: str) -> str:
    e = extension_of(filename)
    if e == "txt" || e == "md" || e == "log":
        return "text/plain"
    if e == "html" || e == "htm":
        return "text/html"
    if e == "css":
        return "text/css"
    if e == "csv":
        return "text/csv"
    if e == "js" || e == "mjs":
        return "text/javascript"
    if e == "json":
        return "application/json"
    if e == "xml":
        return "application/xml"
    if e == "pdf":
        return "application/pdf"
    if e == "zip":
        return "application/zip"
    if e == "gz":
        return "application/gzip"
    if e == "png":
        return "image/png"
    if e == "jpg" || e == "jpeg":
        return "image/jpeg"
    if e == "gif":
        return "image/gif"
    if e == "svg":
        return "image/svg+xml"
    if e == "webp":
        return "image/webp"
    if e == "bmp":
        return "image/bmp"
    if e == "mp3":
        return "audio/mpeg"
    if e == "wav":
        return "audio/wav"
    if e == "mp4":
        return "video/mp4"
    if e == "webm":
        return "video/webm"
    if e == "wasm":
        return "application/wasm"
    return "application/octet-stream"

fn extension_for(mime: str) -> str:
    m = lower(trim(mime))
    if m == "text/plain":
        return ".txt"
    if m == "text/html":
        return ".html"
    if m == "text/css":
        return ".css"
    if m == "text/csv":
        return ".csv"
    if m == "text/javascript":
        return ".js"
    if m == "application/json":
        return ".json"
    if m == "application/xml":
        return ".xml"
    if m == "application/pdf":
        return ".pdf"
    if m == "application/zip":
        return ".zip"
    if m == "image/png":
        return ".png"
    if m == "image/jpeg":
        return ".jpg"
    if m == "image/gif":
        return ".gif"
    if m == "image/svg+xml":
        return ".svg"
    if m == "image/webp":
        return ".webp"
    if m == "audio/mpeg":
        return ".mp3"
    if m == "audio/wav":
        return ".wav"
    if m == "video/mp4":
        return ".mp4"
    return ""

fn is_image(mime: str) -> bool:
    return starts_with(lower(trim(mime)), "image/")

fn is_text(mime: str) -> bool:
    m = lower(trim(mime))
    if starts_with(m, "text/"):
        return true
    return m == "application/json" || m == "application/xml" || m == "application/javascript"

fn strip_extension(filename: str) -> str:
    t = trim(filename)
    e = extension_of(t)
    if e == "":
        return t
    return substr(t, 0, len(t) - len(e) - 1)

fn add_extension(name: str, ext: str) -> str:
    e = trim(ext)
    while starts_with(e, "."):
        e = substr(e, 1, len(e) - 1)
    if e == "":
        return name
    if ends_with(name, "." + e):
        return name
    return name + "." + e

fn is_audio(mime: str) -> bool:
    return starts_with(lower(trim(mime)), "audio/")

fn is_video(mime: str) -> bool:
    return starts_with(lower(trim(mime)), "video/")

fn is_archive(mime: str) -> bool:
    m = lower(trim(mime))
    return m == "application/zip" || m == "application/gzip" || m == "application/x-tar" || m == "application/x-7z-compressed"

fn guess_or(filename: str, fallback: str) -> str:
    t = guess_type(filename)
    if t == "application/octet-stream":
        return fallback
    return t

fn media_kind(filename: str) -> str:
    m = guess_type(filename)
    if is_image(m):
        return "image"
    if is_audio(m):
        return "audio"
    if is_video(m):
        return "video"
    if is_text(m):
        return "text"
    if is_archive(m):
        return "archive"
    return "other"
