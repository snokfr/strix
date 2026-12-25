// Libraries: import modules with `use name`, then call `name.fn(...)`.
use math
use statistics
use base64
use hashlib
use json
use roman
use num2words
use validators
use calendar
use pystruct
use markdown
use cpp_algorithm
use cpp_numeric
use cpp_bitset
use cs_linq
use cs_string
use cs_convert
use cs_uri

print("gcd:", math.gcd(48, 18), "isqrt:", math.isqrt(50))
print("stats:", statistics.mean3(2.0, 4.0, 9.0), statistics.median3(2.0, 4.0, 9.0))
print("base64:", base64.encode("strix"), base64.decode("c3RyaXg="))
print("crc32:", hashlib.crc32_hex("123456789"))
doc = "\{\"name\":\"Ada\",\"age\":36}"
print("json:", json.is_valid(doc), json.extract_string(doc, "name"), json.extract_int(doc, "age", 0))
print("roman:", roman.to_roman(1994), roman.from_roman("MCMXCIV"))
print("words:", num2words.to_words(1234))
print("valid:", validators.is_email("ada@example.com"), validators.is_url("https://example.com"))
print("calendar:", calendar.leap(2024), calendar.days_in_month(2024, 2), calendar.month_name(12))
print("struct:", pystruct.calcsize("3i"), pystruct.count_items("3i2h"))
print("md:", markdown.heading("# Hi"))
print("cpp:", cpp_algorithm.clamp_val(120, 0, 100), cpp_algorithm.digit_count(90210), cpp_numeric.sum_range(1, 100), cpp_bitset.bit_count(i64(255)))
print("cs:", cs_linq.sum_to(100), cs_string.pad_left("7", 3, "0"), cs_convert.to_hex(255), cs_uri.host_of("https://example.com/a/b.txt"))
if !contains("hello", "zzz"):
    print("not contains: ok")
