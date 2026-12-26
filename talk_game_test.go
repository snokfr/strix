package main

import (
	"context"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"
	"time"
)

func buildTalkGame(t *testing.T, dir string) string {
	t.Helper()
	exe := filepath.Join(dir, "talk_game.exe")
	if runtime.GOOS != "windows" {
		exe = filepath.Join(dir, "talk_game")
	}
	code, _, errOut := runCLI(t, "examples/talk_game.st", "-o", exe)
	if code != 0 || errOut != "" {
		t.Fatalf("build: code=%d stderr=%q", code, errOut)
	}
	return exe
}

func runTalkGame(t *testing.T, exe, input string) string {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()
	cmd := exec.CommandContext(ctx, exe)
	cmd.Stdin = strings.NewReader(input)
	out, err := cmd.CombinedOutput()
	if ctx.Err() != nil {
		t.Fatalf("talk game did not end: %v", ctx.Err())
	}
	if err != nil {
		t.Fatalf("run: %v\n%s", err, out)
	}
	return strings.ReplaceAll(string(out), "\r\n", "\n")
}

func checkTalkOutput(t *testing.T, label, got string, wants []string) {
	t.Helper()
	for _, want := range wants {
		if !strings.Contains(got, want) {
			t.Errorf("%s: output does not contain %q\n--- output ---\n%s", label, want, got)
		}
	}
}

func checkTalkGoodbye(t *testing.T, label, got, who string) {
	t.Helper()
	want := "Pip: Goodbye, " + who + ". Come back soon; I will keep talking."
	if !strings.HasSuffix(strings.TrimSpace(got), want) {
		t.Errorf("%s: output does not end with %q\n--- output ---\n%s", label, want, got)
	}
}

// TestCLITalkGame builds the infinite talking game example once and runs
// several scripted conversations. It checks the main commands, the riddle
// round (solve, hint, wrong guesses, skip), name memory, blank-line exit,
// end-of-input exit, and consistent no-argument command messages.
func TestCLITalkGame(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	dir := t.TempDir()
	exe := buildTalkGame(t, dir)

	session := strings.Join([]string{
		"hello",
		"my name is Ada",
		"stats",
		"help",
		"riddle",
		"hint",
		"echo",
		"stats",
		"joke",
		"reverse stressed",
		"spell orbit",
		"count hello world",
		"count aB",
		"what is the moon?",
		"I feel sad today",
		"secret",
		"fact",
		"story",
		"sing",
		"about",
		"mood",
		"call me Grace",
		"reverse",
		"spell",
		"riddle",
		"wrong one",
		"wrong two",
		"skip",
		"bye",
	}, "\n") + "\n"
	got := runTalkGame(t, exe, session)
	checkTalkOutput(t, "session", got, []string{
		"ENDLESS TALK: The Infinite Game",
		"Pip: Hello, friend!",
		"Pip: Ada! What a fine name.",
		"Pip: You are Ada. Turn 3, trust 0, mood sleepy.",
		"my name is NAME or call me NAME",
		"skip, or give up",
		"quit, bye, exit, or a blank line",
		"Riddle! I speak without a mouth",
		"Hint: It copies your voice. (4 letters, starts with e)",
		"Yes, the answer is echo!",
		"Pip: You are Ada. Turn 8, trust 4, mood curious.",
		"Pip: Why did the scarecrow win an award?",
		"Pip: desserts",
		"Pip: o-r-b-i-t",
		"11 characters, 3 vowels, 7 other letters.",
		"2 characters, 1 vowel, 1 other letter.",
		"I would ask the moon",
		"Even gray days have soft edges.",
		"It is a giant tea kettle.",
		"Bananas are berries",
		"Once a lighthouse forgot how to blink.",
		"Lantern bright",
		"I am Pip, a lighthouse sprite",
		"Pip: My mood is bright. Trust is 9.",
		"Grace! What a fine name.",
		"Pip: ecarG em llac",
		"Pip: r-e-v-e-r-s-e",
		"Pip: Hint: It copies your voice.",
		"The answer was echo. Next time, Grace!",
	})
	checkTalkGoodbye(t, "session", got, "Grace")

	// A blank line ends the game, and later input is not read.
	blankGot := runTalkGame(t, exe, "echo\nhello\n\nextra after blank\n")
	checkTalkOutput(t, "blank line", blankGot, []string{
		"I have nothing to echo yet. Say something first!",
		"Pip: Hello, friend!",
	})
	if strings.Contains(blankGot, "extra after blank") {
		t.Errorf("blank line did not stop the game\n--- output ---\n%s", blankGot)
	}
	checkTalkGoodbye(t, "blank line", blankGot, "friend")

	// End of input acts like a blank line: the endless loop ends cleanly.
	eofGot := runTalkGame(t, exe, "hello\nstill here\ntired\n")
	checkTalkOutput(t, "EOF", eofGot, []string{
		"Pip: Hello, friend!",
		"Pip: Go on, I am listening.",
		"The lamp stays on for you.",
	})
	checkTalkGoodbye(t, "EOF", eofGot, "friend")

	// No-argument word commands are consistent on the first turn.
	reverseGot := runTalkGame(t, exe, "reverse\n")
	checkTalkOutput(t, "reverse", reverseGot, []string{
		"I have nothing to reverse yet. Say something first!",
	})
	checkTalkGoodbye(t, "reverse", reverseGot, "friend")

	spellGot := runTalkGame(t, exe, "spell\n")
	checkTalkOutput(t, "spell", spellGot, []string{
		"I have nothing to spell yet. Say something first!",
	})
	checkTalkGoodbye(t, "spell", spellGot, "friend")
}
