// Booleans, comparisons, else-if chains, and constants.
const MIN_AGE = 18
const MAX_AGE = 65

age = 20

if age < MIN_AGE {
    print("too young")
} else if age > MAX_AGE {
    print("too old")
} else {
    print("age {age} is ok")
}

is_adult = age >= MIN_AGE && age <= MAX_AGE
print("adult: {is_adult}, not a child: {!(age < MIN_AGE)}")
