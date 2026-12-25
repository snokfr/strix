// A small window app: type a name, click Greet, close the window to stop.
// Needs Windows. Build it and run the .exe; a console window stays open too.
opened = gui_open("Strix says hello", 420, 220)
if !opened:
    print("could not open a window")
    exit(1)
gui_label(20, 20, "Your name:")
name_box = gui_entry(20, 48, 360, "")
greet_button = gui_button(20, 90, 110, 32, "Greet")
result = gui_label(20, 140, "Type a name and click Greet.")
while true:
    event = gui_wait()
    if event == 0:
        break
    if event == greet_button:
        name = gui_text(name_box)
        if name == "":
            name = "world"
        gui_set_text(result, "Hello, {name}!")
gui_close()
