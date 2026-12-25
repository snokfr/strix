// Files and command-line arguments: keep a small text note.
// Usage: files [path] [text to add]
path = "strix_notes.txt"
if arg_count() > 0:
    path = arg_at(0)
if arg_count() > 1:
    ok = append_file(path, arg_at(1) + "\n")
    if !ok:
        print("could not write", path)
        exit(1)
if file_exists(path):
    text = read_file(path)
    print("--- {path} ---")
    print(text)
else:
    print("no file yet:", path)
