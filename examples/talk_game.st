// Endless Talk: an infinite talking game with Pip, the lighthouse sprite.
// Run: strixc run examples/talk_game.st
// Talk as long as you like. Type quit, bye, exit, or an empty line to leave.

struct TalkState {
    turn: i32
    trust: i32
}

fn mood_name(score: i32) -> str {
    switch score {
        case 0..2 { return "sleepy" }
        case 2..6 { return "curious" }
        case 6..=20 { return "bright" }
        else { return "glowing" }
    }
}

fn trust_up(trust: i32, amount: i32) -> i32 {
    t = trust + amount
    return 99 if t > 99 else t
}

fn reverse_text(s: str) -> str {
    out = ""
    for i in 0..s.len {
        out += s[s.len - 1 - i]
    }
    return out
}

fn vowel_count(s: str) -> i32 {
    n = 0
    for i in 0..s.len {
        c = s[i]
        if c == "a" || c == "e" || c == "i" || c == "o" || c == "u" {
            n++
        }
    }
    return n
}

fn consonant_count(s: str) -> i32 {
    n = 0
    for i in 0..s.len {
        c = s[i]
        if c >= "a" && c <= "z" && c not in "aeiou" {
            n++
        }
    }
    return n
}

fn spell_text(s: str) -> str {
    out = ""
    for i in 0..s.len {
        if i > 0 {
            out += "-"
        }
        out += s[i]
    }
    return out if out != "" else "(nothing)"
}

fn greeting_for(n: i32, who: str) -> str {
    lines = [
        "The lamp is warm today.",
        "I was hoping someone would talk with me.",
        "Your voice sounds like a good story.",
        "Welcome back to the edge of the map.",
        "I have been counting waves while I waited."
    ]
    return "Hello, " + who + "! " + lines[n % lines.len]
}

fn joke_for(n: i32) -> str {
    jokes = [
        "Why did the programmer quit? Because they did not get arrays.",
        "What do you call a fish with no eyes? A fsh.",
        "Why did the scarecrow win an award? It was outstanding in its field.",
        "What do you call a bear with no teeth? A gummy bear.",
        "Why do programmers prefer dark mode? Because light attracts bugs.",
        "What did the zero say to the eight? Nice belt.",
        "Why was the math book sad? It had too many problems."
    ]
    return jokes[n % jokes.len]
}

fn fact_for(n: i32) -> str {
    facts = [
        "A group of flamingos is called a flamboyance.",
        "Octopuses have three hearts.",
        "Honey can last for thousands of years in a sealed jar.",
        "The Pacific Ocean is wider than the Moon.",
        "A day on Venus is longer than a year on Venus.",
        "Bananas are berries, but strawberries are not."
    ]
    return facts[n % facts.len]
}

fn story_for(n: i32) -> str {
    stories = [
        "Once a lighthouse forgot how to blink. A small girl taught it a counting game: one, two, shine! After that, every ship in the bay knew where home was.",
        "A robot opened a tea shop at the bottom of the sea. The fish came for the cups, but they stayed for the gossip. The robot learned to listen.",
        "A brave snail carried a tiny library across a garden. It took all summer. Every beetle who met the snail got one story and one new idea."
    ]
    return stories[n % stories.len]
}

fn song_for(n: i32) -> str {
    songs = [
        "Waves go up, waves go down, / one small boat goes round the town.",
        "Lantern bright and lantern low, / guide the ships where the night winds blow.",
        "Tip tap rain on the window pane, / tell me a secret, then tell me again."
    ]
    return songs[n % songs.len]
}

fn question_for(n: i32) -> str {
    answers = [
        "That is a fine question. I think the answer is hidden in a good walk.",
        "Hmm! If I knew everything, I would be a library, not a lighthouse sprite.",
        "I would ask the moon, but it only nods. What do you think?",
        "A question is a key. Let us keep turning it until a door opens.",
        "My guess: the kind answer is usually the right one.",
        "I do not know yet. Tell me more and we can find out together."
    ]
    return answers[n % answers.len]
}

fn reply_for(n: i32) -> str {
    replies = [
        "Interesting! Tell me one more thing about that.",
        "I hear you. My lamp flickers when a story gets good.",
        "Go on, I am listening. The sea can wait.",
        "That reminds me of the ships that pass at midnight.",
        "You have a way with words. Keep going!",
        "I will remember that. My memory is mostly wind, but it tries.",
        "Really? I did not know that. What happened next?",
        "Say more! I have all night and every wave in the world."
    ]
    return replies[n % replies.len]
}

fn comfort_for(n: i32) -> str {
    lines = [
        "Even gray days have soft edges. Take one small step.",
        "Storms do not last forever. Neither do heavy feelings.",
        "You do not have to carry everything alone. Set some of it down here.",
        "The lamp stays on for you. Rest for a moment if you need to.",
        "Small things help: warm tea, a deep breath, one kind word."
    ]
    return lines[n % lines.len]
}

fn praise_for(n: i32) -> str {
    lines = [
        "Brilliant!",
        "Yes! I knew you could do it.",
        "Sharp as a lighthouse beam!",
        "What a great answer!",
        "You see clearly, my friend."
    ]
    return lines[n % lines.len]
}

fn wrong_guess_for(n: i32) -> str {
    lines = [
        "Not quite. Try another guess or say hint.",
        "The waves whisper no. Keep trying.",
        "Close, maybe? Say hint if you want help.",
        "Hmm, that is not it. You can do this."
    ]
    return lines[n % lines.len]
}

fn help_text() -> str {
    return "Talk to me about anything! Commands:\n  help or ? - show this list\n  stats or status - your name, turn, trust, and mood\n  mood - my mood\n  about - about me\n  my name is NAME or call me NAME - tell me your name\n  riddle - start a riddle; then answer, hint, skip, or give up\n  joke, fact, story, sing - quick fun\n  secret - needs trust 5\n  echo [text], reverse [text], spell [text], count [text] - word games (no text uses your last message)\n  quit, bye, exit, or a blank line - say goodbye"
}

riddle_q = [
    "I speak without a mouth and hear without ears. I have no body, but I come alive with wind. What am I?",
    "I have hands but no arms. I have a face but no eyes. I tell you the time. What am I?",
    "I run without legs and I never stop. I can be a bank or a stream. What am I?",
    "I follow you all day, but I leave when the lights go out. What am I?",
    "I am tall when young and short when old. I give light and melt. What am I?"
]
riddle_a = ["echo", "clock", "river", "shadow", "candle"]
riddle_h = [
    "It copies your voice.",
    "Look at a wall or a wrist.",
    "Water moves inside me.",
    "The sun makes me.",
    "Blow me out after a birthday."
]

print("======================================")
print("  ENDLESS TALK: The Infinite Game")
print("======================================")
print("Pip the lighthouse sprite never runs out of things to say.")
print("There is no final level. Talk as long as you like.")
print("Type help for commands, or quit / bye / exit / an empty line to leave.")
print("")

state = TalkState { turn: 0, trust: 0 }
player_name = ""
last_text = ""
riddle_active = false
riddle_idx = 0
riddle_answer = ""

while true {
    print("You:")
    raw = read_line()
    raw = trim(raw)
    line = lower(raw)
    if line == "" || line == "quit" || line == "exit" || line == "bye" {
        who = player_name if player_name != "" else "friend"
        print("Pip: Goodbye, " + who + ". Come back soon; I will keep talking.")
        break
    }
    state.turn++
    who = player_name if player_name != "" else "friend"
    ends_q = line[line.len - 1] == "?" if line.len > 0 else false
    if state.turn % 5 == 0 {
        state.trust = trust_up(state.trust, 1)
    }
    if starts_with(line, "my name is ") || starts_with(line, "call me ") {
        player_name = trim(raw[11:]) if starts_with(line, "my name is ") else trim(raw[8:])
        if player_name == "" {
            player_name = "friend"
        }
        print("Pip: " + player_name + "! What a fine name. I will remember it.")
    } else if line == "help" || line == "?" {
        print("Pip: " + help_text())
    } else if line == "stats" || line == "status" {
        print("Pip: You are " + who + ". Turn " + str(state.turn) + ", trust " + str(state.trust) + ", mood " + mood_name(state.trust) + ".")
    } else if line == "mood" {
        print("Pip: My mood is " + mood_name(state.trust) + ". Trust is " + str(state.trust) + ".")
    } else if line == "about" {
        print("Pip: I am Pip, a lighthouse sprite who lives in a lamp. I love riddles, jokes, stories, and talking with you. Say help to see everything we can do.")
    } else if riddle_active && line == "hint" {
        first = riddle_answer[0] if riddle_answer.len > 0 else "?"
        print("Pip: Hint: " + riddle_h[riddle_idx] + " (" + str(riddle_answer.len) + " letters, starts with " + first + ")")
    } else if riddle_active && (line == "skip" || line == "give up") {
        print("Pip: The answer was " + riddle_answer + ". Next time, " + who + "!")
        riddle_active = false
    } else if riddle_active {
        if line == riddle_answer {
            state.trust = trust_up(state.trust, 3)
            print("Pip: " + praise_for(state.turn) + " Yes, the answer is " + riddle_answer + "!")
            riddle_active = false
        } else {
            print("Pip: " + wrong_guess_for(state.turn))
            if state.turn % 3 == 0 {
                print("Pip: Hint: " + riddle_h[riddle_idx])
            }
        }
    } else if line == "riddle" {
        riddle_idx = state.turn % riddle_q.len
        riddle_answer = riddle_a[riddle_idx]
        riddle_active = true
        print("Pip: Riddle! " + riddle_q[riddle_idx])
        print("Pip: Answer when you are ready, or say hint or skip.")
    } else if line == "joke" || contains(line, "joke") {
        state.trust = trust_up(state.trust, 1)
        print("Pip: " + joke_for(state.turn))
    } else if line == "fact" || contains(line, "fact") {
        print("Pip: " + fact_for(state.turn))
    } else if line == "story" || contains(line, "story") {
        print("Pip: " + story_for(state.turn))
    } else if line == "sing" || contains(line, "sing") || contains(line, "song") {
        print("Pip: " + song_for(state.turn))
    } else if line == "secret" {
        if state.trust >= 5 {
            print("Pip: Okay, " + who + ". The lighthouse is not a lighthouse. It is a giant tea kettle. Do not tell the ships.")
        } else {
            print("Pip: A secret needs trust. We are at " + str(state.trust) + " of 5. Keep talking!")
        }
    } else if starts_with(line, "echo ") {
        print("Pip: " + raw[5:])
    } else if line == "echo" {
        if last_text == "" {
            print("Pip: I have nothing to echo yet. Say something first!")
        } else {
            print("Pip: " + last_text)
        }
    } else if starts_with(line, "reverse ") {
        print("Pip: " + reverse_text(raw[8:]))
    } else if line == "reverse" {
        if last_text == "" {
            print("Pip: I have nothing to reverse yet. Say something first!")
        } else {
            print("Pip: " + reverse_text(last_text))
        }
    } else if starts_with(line, "spell ") {
        print("Pip: " + spell_text(raw[6:]))
    } else if line == "spell" {
        if last_text == "" {
            print("Pip: I have nothing to spell yet. Say something first!")
        } else {
            print("Pip: " + spell_text(last_text))
        }
    } else if starts_with(line, "count ") {
        text = raw[6:]
        v = vowel_count(lower(text))
        c = consonant_count(lower(text))
        chars_word = "character" if text.len == 1 else "characters"
        vowel_word = "vowel" if v == 1 else "vowels"
        other_word = "other letter" if c == 1 else "other letters"
        print("Pip: " + str(text.len) + " " + chars_word + ", " + str(v) + " " + vowel_word + ", " + str(c) + " " + other_word + ".")
    } else if contains(line, "hello") || line == "hi" || starts_with(line, "hi ") || contains(line, "hey") {
        print("Pip: " + greeting_for(state.turn, who))
    } else if contains(line, "how are you") || contains(line, "how do you feel") {
        state.trust = trust_up(state.trust, 1)
        print("Pip: I feel " + mood_name(state.trust) + ", " + who + ". Thanks for asking!")
    } else if contains(line, "sad") || contains(line, "tired") || contains(line, "lonely") || contains(line, "bad day") {
        state.trust = trust_up(state.trust, 1)
        print("Pip: " + comfort_for(state.turn) + " I am here, " + who + ".")
    } else if contains(line, "thank") {
        state.trust = trust_up(state.trust, 1)
        print("Pip: You are welcome, " + who + "! Talking with you is my favorite thing.")
    } else if ends_q {
        print("Pip: " + question_for(state.turn))
    } else if (mood_name(state.trust) == "bright" || mood_name(state.trust) == "glowing") && state.turn % 4 == 0 {
        print("Pip: " + song_for(state.turn) + " What shall we talk about next?")
    } else {
        state.trust = trust_up(state.trust, 1)
        print("Pip: " + reply_for(state.turn))
    }
    last_text = raw
}
