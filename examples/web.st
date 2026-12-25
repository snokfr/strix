// HTTP/HTTPS client: show the status, size, and first 200 characters of a page.
// Usage: web [url]   (internet calls work on Windows builds)
url = "https://example.com"
if arg_count() > 0:
    url = arg_at(0)
body = http_get(url)
code = http_status()
if code == 0:
    print("request failed:", http_error())
else:
    print("status", code, "bytes", body.len)
    print(substr(body, 0, 200))
