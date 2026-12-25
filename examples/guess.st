// Number guessing game. Type a number from 1 to 10 and press Enter.
// Run: strixc run examples/guess.st
secret = 7
tries = 0
while true {
    print("Guess a number from 1 to 10 (0 to stop):")
    guess = read_int()
    if guess == 0 {
        print("Bye!")
        break
    }
    tries += 1
    if guess == secret {
        print("Correct! You needed {tries} tries.")
        break
    } else if guess < secret {
        print("Too low. Try again.")
    } else {
        print("Too high. Try again.")
    }
}
