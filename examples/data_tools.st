// Text, arrays, URLs, folders, time, and random numbers (v9.0).

names = ["Ada", "Bob", "Cy"]
print(join_text(names, ", "))
numbers = [5, 2, 9, 1]
sort(numbers)
print(numbers[0], numbers[3], sum(numbers))

line = "red,green,blue"
print(split_count(line, ","), split_get(line, ",", 1))
print(replace(line, "green", "yellow"), count(line, ","))
print(pad_start("7", 3, "0"), pad_end("hi", 5, "."))
print(url_escape("a b+c"), url_unescape("a%20b+c"))

folder = "note_folder"
make_dir(folder)
path = path_join(folder, "note.txt")
write_file(path, "hello")
print(file_size(path), file_exists(path))
print(read_dir(folder))
remove_file(path)
remove_dir(folder)

random_seed(7)
print(random_int(1, 6), random() >= 0)
print(time_ms() > 0, current_dir() != "")
print("seconds since 1970: {time_now()}")
