package main

import (
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"
)

// TestCLIv12LibraryFeatures builds and runs a program that exercises a broad
// sample of the v12.0 library expansion across all ten library batches:
// text/regex, colors, CSV, fuzzy matching, collections, validators, algorithm
// helpers, encoding, dates, IP addresses, JSON, math, fractions, Roman
// numerals, money, bit sets, and table sizing. It checks exact output lines.
func TestCLIv12LibraryFeatures(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	dir := t.TempDir()
	src := `use re
use webcolors
use cs_char
use cs_uri
use csv
use textdistance
use collections
use cpp_compare
use validators
use cpp_algorithm
use cs_string
use base64
use string
use semver
use cpp_string
use cs_linq
use cs_collections
use platform
use calendar
use datetime
use ipaddress
use json
use math
use fractions
use roman
use cs_decimal
use cs_timespan
use prettytable
use cpp_bitset
print(re.digits_only("a1b22c"), re.normalize_spaces("  a   b  "))
print(webcolors.invert_hex("#000000"), cs_char.hex_value("f"))
print(cs_uri.query_param("https://x.test/a?k=v&z=1", "k"))
print(csv.field_index("id,name,city", "city"), csv.row_sum_numeric("1,2.5,3"))
print(textdistance.lcs_length("abcde", "ace"), collections.most_common_word("b a a c"))
print(cpp_compare.median3_i32(3, 1, 2), validators.is_ipv4("192.168.1.1"), validators.is_ipv4("999.1.1.1"))
print(cpp_algorithm.clamp_decimal(5.0, 1.0, 3.0), cs_string.extract_digits("a1b23"))
print(base64.pad_base64("YQ"), base64.encoded_length(3), string.swap_case("aBc"))
print(semver.is_stable("1.2.3"), semver.is_stable("1.2.3-beta"))
print(cpp_string.is_palindrome("Racecar"), cpp_string.strip_prefix("foobar", "foo"))
print(cs_linq.sum_multiples(10, 3), cs_linq.product_to(5))
print(calendar.quarter(5), calendar.month_short(12))
print(datetime.month_name(12), datetime.add_months("2024-01-31", 1))
print(ipaddress.address_count(24), ipaddress.address_class("10.0.0.1"))
jd = chr(123) + " " + chr(34) + "a" + chr(34) + " : [ 1, 2 ] " + chr(125)
print(json.minify(jd))
print(math.factorial(5), math.comb(5, 2), math.is_prime(7))
print(fractions.to_decimal(1, 4), roman.roman_multiply("X", 3))
print(cs_decimal.format_money(1234), cs_timespan.hours_component(3661), cs_timespan.seconds_component(3661))
print(prettytable.table_width("4,3"), prettytable.row_count("a,b" + chr(10) + "c,d"))
print(cpp_bitset.bit_to_text(5, 4))
print(math.isqrt(2147483647), platform.compiler())
print(math.comb(62, 31), math.comb(66, 33))
print(cs_collections.capacity_for_load(2000000000, 75), cs_linq.count_multiples_range(-5, 5, 3), cs_linq.count_multiples_range(-2147483647, 2147483647, 1))
`
	srcPath := writeFile(t, dir, "v12_use.st", src)
	exe := filepath.Join(dir, "v12_use.exe")
	if runtime.GOOS != "windows" {
		exe = filepath.Join(dir, "v12_use")
	}
	code, _, errOut := runCLI(t, srcPath, "-o", exe)
	if code != 0 || errOut != "" {
		t.Fatalf("build: code=%d stderr=%q", code, errOut)
	}
	cmd := exec.Command(exe)
	out, err := cmd.CombinedOutput()
	if err != nil {
		t.Fatalf("run: %v\n%s", err, out)
	}
	got := strings.ReplaceAll(string(out), "\r\n", "\n")
	want := strings.Join([]string{
		"122 a b",
		"#ffffff 15",
		"v",
		"2 6.5",
		"3 a",
		"2 true false",
		"3 123",
		"YQ== 4 AbC",
		"true false",
		"true bar",
		"18 120",
		"2 Dec",
		"December 2024-02-29",
		"256 A",
		`{"a":[1,2]}`,
		"120 10 true",
		"0.25 XXX",
		"$12.34 1 1",
		"14 2",
		"0101",
		"46340 strixc 12.0.0",
		"465428353255261088 7219428434016265740",
		"-1 3 -1",
	}, "\n") + "\n"
	if got != want {
		t.Errorf("output differs\n--- got ---\n%s--- want ---\n%s", got, want)
	}
}
