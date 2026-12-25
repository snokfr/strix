# Strix Libraries (v3.0.0)

Strix v3.0 comes with **160 ready-made libraries**:

| Group | Count | Folder | Names |
|-------|-------|--------|-------|
| Python-inspired | 100 | `lib/python/` | plain names such as `math`, `json`, `base64` |
| C++-inspired | 30 | `lib/cpp/` | names that start with `cpp_`, such as `cpp_algorithm` |
| C#-inspired | 30 | `lib/cs/` | names that start with `cs_`, such as `cs_linq` |

The libraries are **compact ports**: each one gives a small, useful subset of
the original library in pure Strix. They are not full copies. A few of the
hashing and cipher modules are teaching subsets and are **not** safe for real
security work.

## How to use a library

1. Write `use <name>` at the top of your file (top level, not inside a
   function or block).
2. Call a function with the library name in front: `<name>.<function>(...)`.

```strix
use math
use base64
use cs_linq

print(math.gcd(48, 18), math.isqrt(50))
print(base64.encode("strix"))
print(cs_linq.sum_to(100))
```

Output:

```text
6 7
c3RyaXg=
5050
```

Other ways to load code:

- `use "helpers.st"` loads a library file. The path is looked up next to the
  file that uses it, then in the library folders. The module name is the file
  name without `.st`: `helpers.st` is called as `helpers.fn(...)`.
- `strixc libs` lists every bundled library. `strixc libs python`,
  `strixc libs cpp`, and `strixc libs cs` list one group.
- Library files hold only top-level `fn` declarations (and `use` lines or
  structs). Top-level statements are error E0505. Library functions cannot use
  built-in names such as `sqrt` or `len` (E0508), because those names are
  always built in.
- Python's `struct` module is named **`pystruct`** here, because `struct` is a
  Strix keyword. Use `use pystruct` and `pystruct.calcsize("3i")`.
- Every library function has type notes, and there are no hidden globals.
  Functions return numbers, text, or `bool`; they do not print.
- Library functions cannot take or return arrays, and structs from libraries
  share one global type name space (use unique struct names).
- More about the rules and the error codes (E0500 to E0509) is in
  [GUIDE.md](GUIDE.md), section 21.

The rest of this page lists every library, its origin, and its functions.
Functions whose names start with `_` are helpers inside the library and are
not shown as part of the public list.


## Python-inspired (100)

- **`argparse`** - Tiny argument-string helpers (subset of Python's argparse) Origin: Python's argparse module. Functions: `norm_args`, `usage_line`, `flag_present`, `value_of`, `int_value`, `positional_count`.
- **`array`** - Typecode facts for Python's array module Origin: Python's array module. Functions: `typecode_size`, `valid_typecode`, `bytes_needed`, `code_name`, `wrap_index`.
- **`arrow`** - Friendly date text, shifting, and spans Origin: Python's arrow package. Functions: `month_short`, `humanize_days`, `shift_days`, `shift_months`, `span_days`, `is_weekend`, `format_nice`.
- **`base64`** - Encode and decode text with the Base64 alphabet. Origin: Python's base64 module (byte-oriented). Functions: `encode`, `decode`, `urlsafe_encode`, `urlsafe_decode`, `is_valid`.
- **`beautifulsoup`** - Small HTML text helpers (strip tags, attributes) Origin: Python's beautifulsoup4 package. Functions: `strip_tags`, `get_text`, `has_tag`, `attribute`, `count_occurrences`, `count_tag`, `text_length`.
- **`binascii`** - Hex conversions and the CRC-CCITT checksum. Origin: Python's binascii module. Functions: `hexlify`, `unhexlify`, `to_hex`, `from_hex`, `crc_hqx`.
- **`bisect`** - Binary search over an arithmetic sequence Origin: Python's bisect library. Functions: `bisect_left_ap`, `bisect_right_ap`, `contains_ap`, `insert_index`, `search_steps`.
- **`bitarray`** - Bit helpers for 31-bit whole numbers (bitarray-inspired subset) Origin: bitarray. Functions: `mask_for`, `set_bit`, `clear_bit`, `toggle_bit`, `test_bit`, `popcount`, `bit_string`.
- **`calendar`** - Calendar arithmetic helpers Origin: Python's calendar library. Functions: `leap`, `days_in_month`, `days_in_year`, `weekday`, `month_name`.
- **`chardet`** - Guess the encoding of a byte string. Origin: the chardet package (ASCII, UTF-8, Latin-1 checks). Functions: `is_ascii`, `utf8_valid`, `detect`, `count_non_ascii`, `looks_binary`, `to_ascii_safe`.
- **`click`** - Command-line text helpers (Click-inspired subset) Origin: click. Functions: `style`, `option_line`, `command_help`, `prompt_label`, `confirm_text`, `param_count`.
- **`cmath`** - Helpers for complex numbers given as two decimal parts Origin: Python's cmath library. Functions: `modulus`, `polar_real`, `polar_imag`, `mul_real`, `mul_imag`.
- **`codecs`** - Classic text ciphers and byte helpers. Origin: Python's codecs module (rot13, caesar, rot47, vigenere-style xor). Functions: `caesar`, `rot13`, `rot47`, `xor_cipher`, `utf8_len`, `is_ascii`.
- **`collections`** - Character counts and small text collections Origin: Python's collections library. Functions: `count_char`, `most_common_char`, `count_word`, `unique_chars`, `is_anagram`, `strip_char`.
- **`colorama`** - ANSI color strings (colorama-inspired subset, no printing) Origin: colorama. Functions: `paint`, `red`, `green`, `blue`, `bold`, `reset`.
- **`colorsys`** - Color conversions between RGB and HSV Origin: Python's colorsys library. Functions: `rgb_to_hue`, `rgb_to_luminance`, `rgb_to_saturation`, `hsv_red`, `hsv_green`, `hsv_blue`.
- **`copy`** - Copy and replace helpers for text and bounds Origin: Python's copy library. Functions: `clone_text`, `clamp_copy`, `sign_copy`, `replace_copy`, `fill_text`.
- **`csv`** - Read and write simple comma-separated rows. Origin: Python's csv module. Functions: `escape_field`, `field_count`, `get_field`, `get_last_field`, `join_fields`.
- **`datetime`** - Date arithmetic and ISO date text helpers Origin: Python's datetime module. Functions: `floor_div`, `pad2`, `pad4`, `leap`, `days_from_civil`, `civil_from_days`, `parse_date`, `add_days`, `days_between`, `weekday_name`.
- **`dateutil`** - Flexible date text helpers Origin: Python's dateutil package. Functions: `pad2`, `days_in_month`, `is_valid_date`, `format_date`, `normalize_date`, `add_months`, `relative_days`, `weekday_of`.
- **`decimal`** - Money and fixed-place decimal helpers Origin: Python's decimal library. Functions: `round_places`, `to_cents`, `from_cents`, `add_cents`, `percent_of`, `apply_discount`.
- **`difflib`** - Compare two strings and score how alike they are. Origin: Python's difflib module (simplified ratio). Functions: `ratio`, `quick_ratio`, `partial_ratio`, `is_similar`, `best_match`, `compare`.
- **`email`** - Email address text helpers Origin: Python's email package. Functions: `at_index`, `has_space`, `local_of`, `domain_of`, `is_valid`, `normalize`, `mailbox`.
- **`email_validator`** - Detailed email address validation text helpers Origin: Python's email_validator package. Functions: `validate`, `is_valid`, `split_at`, `normalize_valid`, `is_disposable`, `is_role`.
- **`faker`** - Deterministic fake names, emails, cities, phones, and sentences. Origin: the Faker package (seeded, repeatable data). Functions: `fake_name`, `fake_email`, `fake_city`, `fake_phone`, `fake_sentence`, `fake_bool`.
- **`fnmatch`** - File name matching with "*" and "?" Origin: Python's fnmatch module. Functions: `match_at`, `match`, `match_casefold`, `filter_match`, `has_wildcard`, `match_ext`.
- **`fractions`** - Exact fractions kept as a numerator and a denominator Origin: Python's fractions library. Functions: `gcd_i`, `reduce_num`, `reduce_den`, `add_num`, `add_den`, `compare`.
- **`functools`** - Small function-combining helpers Origin: Python's functools library. Functions: `identity`, `apply_op`, `apply_twice`, `apply_times`, `pipeline`.
- **`getopt`** - Tiny command-line string helpers (Python getopt-inspired subset) Origin: Python's getopt module. Functions: `is_space`, `normalize_args`, `find_flag`, `has_option`, `option_arg`, `positional_count`, `first_positional`.
- **`glob`** - Pattern matching over comma-separated file name lists (offline) Origin: Python's glob module. Functions: `has_magic`, `filter_names`, `first_match`, `count_matches`, `match_path`.
- **`gmpy2`** - 64-bit integer math (gcd, primes, roots, inverses) Origin: the gmpy2 package. Functions: `gcd64`, `lcm64`, `powmod`, `is_prime64`, `isqrt64`, `modinv`.
- **`graphlib`** - Graph size and shape formulas Origin: Python's graphlib library. Functions: `max_edges`, `max_directed_edges`, `edge_density_percent`, `triangles_complete`, `is_complete`, `is_tree`.
- **`hashlib`** - Checksum digests (non-cryptographic subset). Origin: Python's hashlib module: CRC-32, Adler-32, FNV-1a, djb2, sdbm. Functions: `crc32_hex`, `adler32`, `adler32_hex`, `fnv1a32`, `djb2`, `sdbm`.
- **`heapq`** - Index arithmetic for a binary heap Origin: Python's heapq library. Functions: `parent`, `left_child`, `right_child`, `heap_depth`, `sift_up_steps`, `sift_down_steps`.
- **`hmac`** - Keyed message tags (non-cryptographic teaching subset). Origin: Python's hmac module: keyed FNV-style mixing. Functions: `sign`, `verify`, `digest_hex`, `derive_key`, `xor_tag`.
- **`html`** - Escape, unescape, and strip HTML tags. Origin: Python's html module. Functions: `escape_html`, `unescape_html`, `strip_tags`, `tag_name`, `word_count`.
- **`humanize`** - Make numbers and text friendly for people. Origin: the humanize package. Functions: `intcomma`, `intword`, `naturalsize`, `ordinal`, `truncate_words`, `oxford_comma`.
- **`inflect`** - English plurals, articles, ordinals, and snake_case names. Origin: the inflect package. Functions: `pluralize`, `singularize`, `article`, `ordinal`, `underscore`.
- **`ipaddress`** - IPv4 address text helpers Origin: Python's ipaddress module. Functions: `ipv4_value`, `is_ipv4`, `ipv4_to_int`, `int_to_ipv4`, `is_private`, `is_loopback`, `same_subnet`.
- **`itertools`** - Counting and range products Origin: Python's itertools library. Functions: `factorial`, `npr`, `ncr`, `sum_range`, `product_range`, `count_pairs`.
- **`json`** - Quote, validate, and read simple JSON text. Origin: Python's json module. Functions: `escape_string`, `quote`, `is_valid`, `kind`, `extract_string`, `extract_int`.
- **`markdown`** - Tiny Markdown text to HTML helpers Origin: Python's markdown package. Functions: `heading_level`, `heading`, `replace_all`, `to_html`, `strip_heading_marks`, `strip_markdown`, `html_escape`, `bold`, `has_heading`.
- **`math`** - Small math helpers Origin: Python's math library. Functions: `pi`, `gcd`, `lcm`, `isqrt`, `hypot`.
- **`more_itertools`** - Counting helpers (more-itertools-inspired subset) Origin: more-itertools. Functions: `triangular`, `window_count`, `chunk_count`, `combinations_count`, `permutations_count`.
- **`mpmath`** - Series and iterative algorithms for decimal math Origin: the mpmath package. Functions: `pi_leibniz`, `pi_nilakantha`, `exp_series`, `sin_series`, `cos_series`, `newton_sqrt`.
- **`num2words`** - Turn whole numbers into English words. Origin: the num2words package (0 to 2,147,483,647). Functions: `to_words`, `ordinal_words`, `digits_to_words`, `currency_words`, `approx_words`.
- **`numbers`** - Whole-number tests and digit helpers Origin: Python's numbers library. Functions: `is_even`, `is_odd`, `sign`, `digit_sum`, `reverse_digits`, `is_prime`.
- **`numpy`** - Scalar helpers for small vectors and arrays Origin: the numpy package. Functions: `dot2`, `norm2`, `clip`, `linspace_step`, `avg3`, `argmax3`.
- **`numpy_financial`** - Time value of money formulas Origin: the numpy_financial package. Functions: `fv`, `pv`, `pmt`, `nper`, `compound_interest`, `effective_rate`.
- **`operator`** - Apply an operator chosen by its name Origin: Python's operator library. Functions: `apply_i32`, `apply_decimal`, `compare_i32`, `clamp_i32`, `in_range`.
- **`pandas`** - Column statistics helpers for single values Origin: the pandas package. Functions: `mean_growth`, `percentage_change`, `weighted_mean2`, `rolling_mean3`, `rank_value`, `is_na_marker`.
- **`pathlib`** - Path text helpers (file name, folder, extension, join) Origin: Python's pathlib module. Functions: `is_sep`, `basename`, `dirname`, `dot_index`, `extension`, `stem`, `join`, `is_absolute`.
- **`pendulum`** - Date seasons, ages, and simple period helpers Origin: Python's pendulum package. Functions: `season`, `quarter`, `days_in_month`, `age_on`, `add_years`, `is_leap_year`.
- **`phonenumbers`** - Phone number text helpers (simple, offline) Origin: Python's phonenumbers package. Functions: `digits_only`, `us_digits`, `is_valid_us`, `format_national`, `format_international`, `is_uk_mobile`, `country_code`.
- **`pint`** - Common unit conversions Origin: the pint package. Functions: `c_to_f`, `f_to_c`, `km_to_miles`, `miles_to_km`, `kg_to_pounds`, `pounds_to_kg`.
- **`platform`** - Platform facts from Python's platform module Origin: Python's platform module. Functions: `system`, `release`, `machine`, `processor`, `architecture`, `line`.
- **`posixpath`** - POSIX-style path text helpers Origin: Python's posixpath module. Functions: `is_absolute`, `normalize`, `split_ext`, `common_prefix`, `parts_count`, `strip_trailing`.
- **`pprint`** - Pretty-printing helpers (Python pprint-inspired subset) Origin: Python's pprint module. Functions: `repr_str`, `indent_lines`, `wrap_text`, `pretty_pair`, `align_columns`.
- **`prettytable`** - Plain text tables (PrettyTable-inspired subset) Origin: prettytable. Functions: `fit`, `separator`, `row2`, `header2`, `table2`.
- **`pydantic`** - Small field validation helpers that give a reason text Origin: Python's pydantic package. Functions: `field_ok`, `check_required`, `check_length`, `check_range`, `check_email`, `check_url`, `check_ipv4`.
- **`pyfiglet`** - Simple text banners (pyfiglet-inspired subset) Origin: pyfiglet. Functions: `border`, `stretch`, `repeat_line`, `full_banner`.
- **`pygments`** - Tiny token classifiers (Pygments-inspired subset) Origin: Pygments. Functions: `is_keyword`, `is_digit_char`, `is_alpha_char`, `is_number`, `is_identifier`, `token_kind`.
- **`pyparsing`** - Tiny scanning helpers (pyparsing-inspired subset) Origin: pyparsing. Functions: `skip_spaces`, `read_integer`, `read_identifier`, `count_digits`, `scan_keyword`.
- **`pystruct`** - Byte sizes and item counts for Python's struct format strings Origin: Python's struct module. Functions: `char_size`, `is_endian`, `is_digit_char`, `calcsize`, `valid_format`, `count_items`.
- **`pytz`** - Time-zone names and UTC offsets Origin: Python's pytz package. Functions: `is_valid_zone`, `offset_for`, `common_timezones`, `pad2`, `local_time`, `abbreviation`.
- **`pyyaml`** - Read and write simple key: value YAML lines. Origin: the PyYAML package. Functions: `get_value`, `has_key`, `scalar_to_bool`, `quote_scalar`, `is_null`, `to_number`.
- **`random`** - Deterministic pseudo-random numbers without hidden state Origin: Python's random library. Functions: `next_seed`, `next_unit`, `randint`, `shuffle_index`, `seed_from_text`.
- **`re`** - Small pattern and character-class helpers. Origin: Python's re module. Functions: `is_digit`, `is_alpha`, `matches`, `find_number`, `find_word`, `count_digits`.
- **`regex`** - Word, number, and escaped-pattern helpers. Origin: the regex package (word and number scanning). Functions: `is_word`, `is_number`, `escape_meta`, `find_all_digits`, `contains_word`, `count_word`.
- **`reprlib`** - Short repr helpers (Python reprlib-inspired subset) Origin: Python's reprlib module. Functions: `repr_text`, `shorten`, `repr_bool`, `default_maxlen`, `items_summary`.
- **`requests`** - Offline request text helpers (URLs, headers, status codes) Origin: Python's requests package. Functions: `hex_digit`, `is_safe`, `encode_query`, `header_value`, `status_class`, `is_success`, `join_query`, `has_json_content_type`.
- **`rich`** - Terminal text helpers (Rich-inspired subset, no printing) Origin: rich. Functions: `panel`, `bullet`, `table_row`, `heading`, `bar_chart`.
- **`roman`** - Roman numeral text conversion Origin: Python's roman package. Functions: `to_roman`, `letter_value`, `from_roman`, `is_roman`, `add_roman`.
- **`scipy`** - Numerical integration and statistics helpers Origin: the scipy package. Functions: `trapezoid`, `simpson`, `sigmoid`, `softplus`, `zscore`, `gaussian`.
- **`secrets`** - Deterministic pseudo-random tokens for tests and examples. Origin: Python's secrets module (seeded LCG, not for real security). Functions: `token`, `token_hex`, `token_urlsafe`, `randbelow`, `compare_digest`.
- **`shlex`** - Shell-like quoting helpers (Python shlex-inspired subset) Origin: Python's shlex module. Functions: `is_safe_char`, `quote`, `unquote`, `is_quoted`, `word_count`, `first_word`.
- **`shutil`** - File name and size text helpers (offline) Origin: Python's shutil module. Functions: `copy_name`, `duplicate_name`, `exists_in`, `disk_usage_text`, `is_empty_list`.
- **`sklearn`** - Distances and score helpers Origin: the scikit-learn package. Functions: `euclidean2`, `manhattan2`, `accuracy`, `mse2`, `precision`, `recall`.
- **`slugify`** - URL-friendly slugs (python-slugify-inspired subset) Origin: python-slugify. Functions: `is_alnum_ascii`, `slug_with`, `slugify`, `is_slug`, `title_from_slug`.
- **`sortedcontainers`** - Sorted-range helpers (sortedcontainers-inspired subset) Origin: sortedcontainers. Functions: `insert_pos`, `count_less`, `contains_value`, `value_at`, `median_value`.
- **`statistics`** - Mean, spread, and middle of three values Origin: Python's statistics library. Functions: `mean3`, `variance3`, `stddev3`, `median3`, `range3`.
- **`string`** - Constants and text helpers from Python's string module. Origin: Python's string module. Functions: `ascii_lowercase`, `ascii_uppercase`, `digits`, `hexdigits`, `punctuation`, `capwords`.
- **`sympy`** - Scalar algebra helpers Origin: the sympy package. Functions: `poly2_eval`, `poly2_discriminant`, `deriv_poly2_slope`, `factor_count`, `divisors_count`, `is_perfect_square`.
- **`sys`** - Version and size facts from Python's sys module Origin: Python's sys module. Functions: `version`, `api_version`, `byteorder`, `max_int_bits`, `float_digits`, `implementation`.
- **`tabulate`** - Align text into simple plain-text table cells. Origin: the tabulate package. Functions: `pad_right`, `pad_left`, `center_text`, `format_row2`, `format_row3`, `table2`.
- **`textwrap`** - Wrap, fill, shorten, and indent text. Origin: Python's textwrap module. Functions: `wrap_lines`, `fill_text`, `shorten`, `indent_text`, `dedent_text`.
- **`time`** - Time-of-day and epoch text helpers Origin: Python's time module. Functions: `leap`, `days_in_month`, `pad2`, `seconds_to_hms`, `hms_to_seconds`, `epoch_to_date`, `date_to_epoch`, `epoch_hms`.
- **`toml`** - Read and write simple TOML key = value lines. Origin: Python's tomllib/toml handling. Functions: `strip_comment`, `get_value`, `get_section_value`, `parse_bool`, `parse_number`, `quote_string`.
- **`toolz`** - Small functional helpers (toolz-inspired subset) Origin: toolz. Functions: `identity`, `clamp`, `between`, `lerp`, `sum_to`, `sign_of`.
- **`tqdm`** - Progress bar text (tqdm-inspired subset, no printing) Origin: tqdm. Functions: `bar`, `percent_text`, `clock`, `rate_text`, `progress_line`.
- **`types`** - Type-tag helpers inspired by Python's types module Origin: Python's types module. Functions: `kind_of`, `is_numeric`, `is_scalar`, `rank_of`, `describe`.
- **`unicodedata`** - Character classes and simple Latin-1 folding. Origin: Python's unicodedata module (ASCII and Latin-1 range). Functions: `is_letter`, `is_upper`, `is_lower`, `category`, `fold_ascii`.
- **`unidecode`** - ASCII transliteration for common accents (Unidecode-inspired subset) Origin: Unidecode. Functions: `replace_all`, `to_ascii`, `is_ascii`, `ascii_length`.
- **`urllib`** - URL quoting and query string text helpers Origin: Python's urllib package. Functions: `hex_digit`, `hex_val`, `is_unreserved`, `quote`, `unquote`, `quote_plus`, `query_value`, `join_url`.
- **`urllib3`** - URL splitting and HTTP status text helpers (offline) Origin: Python's urllib3 package. Functions: `scheme_of`, `host_of`, `port_of`, `is_digits`, `status_text`, `is_success`, `is_redirect`.
- **`uuid`** - Deterministic UUID text values for examples and tests. Origin: Python's uuid module. Functions: `uuid_from_int`, `uuid_from_str`, `uuid4`, `nil_uuid`, `is_valid`, `version_of`.
- **`validators`** - Checks for common text formats Origin: Python's validators package. Functions: `is_digit_char`, `is_alpha_char`, `is_hex_char`, `is_email`, `is_url`, `is_int_text`, `is_float_text`, `is_hex_text`, `is_alpha`.
- **`wcwidth`** - Terminal display width (wcwidth-inspired subset) Origin: wcwidth. Functions: `char_width`, `text_width`, `pad_right`, `pad_left`, `truncate_width`, `is_wide`.
- **`word2number`** - Turn English number words into whole numbers. Origin: the word2number package. Functions: `word_to_number`, `is_number_word`, `digits_from_words`, `number_words_sum`, `number_words_cmp`.
- **`zoneinfo`** - Fixed time-zone offsets and text conversion Origin: Python's zoneinfo module. Functions: `known`, `offset_minutes`, `pad2`, `format_offset`, `clock`, `utc_to_zone`, `zone_to_utc`, `zone_label`.

## C++-inspired (30)

- **`cpp_algorithm`** - Sorting and searching helpers on numbers and text Origin: C++ <algorithm>. Functions: `clamp_val`, `median3`, `lex_cmp`, `digit_count`, `is_sorted_digits`.
- **`cpp_bitset`** - Bit get, set, clear, toggle and count on 63-bit sets Origin: C++ <bitset>. Functions: `bit_get`, `bit_set`, `bit_clear`, `bit_toggle`, `bit_count`, `bit_lowest`.
- **`cpp_charconv`** - Number and text conversion in bases 2 to 36 Origin: C++ <charconv>. Functions: `digit_val`, `int_to_base`, `base_to_int`, `parse_i64`, `is_number`.
- **`cpp_chrono`** - Calendar checks and duration conversions Origin: C++ <chrono>. Functions: `leap_year`, `days_in_month`, `day_of_year`, `hours_to_ms`, `seconds_to_ms`, `ms_to_seconds`.
- **`cpp_cmath`** - Angles, logarithms, closeness and sign helpers Origin: C++ <cmath>. Functions: `deg_to_rad`, `rad_to_deg`, `log_base`, `is_close`, `signum`, `wrap_angle`.
- **`cpp_compare`** - Three-way comparisons and range checks Origin: C++ <compare>. Functions: `cmp_i32`, `cmp_i64`, `cmp_decimal`, `cmp_str`, `sign_of`, `between`.
- **`cpp_complex`** - Complex number arithmetic using real and imaginary parts Origin: C++ <complex>. Functions: `c_mag`, `c_add_real`, `c_add_imag`, `c_mul_real`, `c_mul_imag`, `c_pow_mag`.
- **`cpp_concepts`** - Predicate checks for values Origin: C++ <concepts>. Functions: `same_sign`, `strictly_increasing3`, `strictly_decreasing3`, `is_between`, `all_positive3`, `any_zero3`.
- **`cpp_exception`** - Error codes and error text Origin: C++ <exception>. Functions: `error_text`, `is_ok`, `describe_code`, `guard_index`, `first_error`, `status_word`.
- **`cpp_format`** - Padding and number text formatting Origin: C++ <format>. Functions: `pad_left`, `pad_right`, `format_int_width`, `thousands_sep`, `binary_text`, `hex_text`.
- **`cpp_functional`** - Operator and predicate helpers Origin: C++ <functional>. Functions: `apply_op`, `apply_compare`, `both_true`, `either_true`, `logical_xor`.
- **`cpp_iomanip`** - Decimal text, percent text and simple bar text Origin: C++ <iomanip>. Functions: `fixed2`, `percent`, `fixed_digits`, `bar_text`, `sign_text`.
- **`cpp_ios`** - Line counting, status text and indenting Origin: C++ <ios>. Functions: `count_lines`, `strip_cr`, `stream_status`, `is_eof_text`, `indent_text`.
- **`cpp_iterator`** - Index stepping and wrapping helpers Origin: C++ <iterator>. Functions: `cyclic_next`, `cyclic_prev`, `clamp_index`, `steps_to`, `last_char`.
- **`cpp_limits`** - Numeric limits and range checks Origin: C++ <limits>. Functions: `int_max`, `int_min`, `i64_max`, `i64_min`, `double_epsilon`, `is_in_i32_range`.
- **`cpp_locale`** - Character class checks Origin: C++ <locale>. Functions: `is_upper_char`, `is_lower_char`, `is_digit_char`, `is_space_char`, `is_vowel_char`, `char_class`.
- **`cpp_memory`** - Alignment and offset helpers Origin: C++ <memory>. Functions: `align_up`, `align_down`, `is_aligned`, `page_count`, `offset_of_index`.
- **`cpp_numeric`** - Gcd, lcm, ranges and dot products Origin: C++ <numeric>. Functions: `gcd`, `lcm`, `sum_range`, `product_range`, `dot3`, `mean3`.
- **`cpp_optional`** - Values that may be missing Origin: C++ <optional>. Functions: `or_default_int`, `or_default_text`, `has_text`, `pick_value`, `coalesce3`.
- **`cpp_random`** - Repeatable pseudo-random numbers from a seed Origin: C++ <random>. Functions: `lcg_next`, `lcg_range`, `dice_roll`, `shuffle_index`, `coin_flip`.
- **`cpp_ratio`** - Fraction values, arithmetic and comparison Origin: C++ <ratio>. Functions: `gcd64`, `ratio_value`, `ratio_add`, `ratio_mul`, `ratio_less`, `ratio_equal`, `ratio_reduce_num`, `ratio_reduce_den`.
- **`cpp_regex`** - Text pattern checks and a simple wildcard matcher Origin: C++ <regex>. Functions: `is_digits`, `is_hex`, `count_digits`, `is_identifier`, `wildcard_match`.
- **`cpp_span`** - Index range checks and text slices Origin: C++ <span>. Functions: `index_in_span`, `span_overlap`, `span_contains`, `span_len_from_ends`, `span_middle`, `slice_text`.
- **`cpp_sstream`** - Word and text stream helpers Origin: C++ <sstream>. Functions: `append_number`, `count_words`, `first_word`, `last_word`, `split_part`.
- **`cpp_string`** - Letter counting, checking and word case helpers Origin: C++ <string>. Functions: `count_char`, `is_numeric`, `is_alpha`, `capitalize`, `title_case`.
- **`cpp_tuple`** - Fixed groups of three values Origin: C++ <tuple>. Functions: `tuple_sum3`, `tuple_product3`, `tuple_max3`, `tuple_min3`, `tuple_middle3`, `tuple_compare3`.
- **`cpp_type_traits`** - Value classification predicates Origin: C++ <type_traits>. Functions: `fits_in_i32`, `is_power_of_two`, `is_even`, `is_odd`, `is_negative`, `is_number_text`.
- **`cpp_utility`** - Pair and range helpers Origin: C++ <utility>. Functions: `pair_sum`, `pair_gap`, `pair_max`, `pair_min`, `in_range`.
- **`cpp_valarray`** - Numeric operations on short lists of values Origin: C++ <valarray>. Functions: `val_sum4`, `val_mean4`, `val_dot4`, `val_norm4`, `val_max4`, `val_min4`.
- **`cpp_variant`** - Helpers for a value that is a number or text Origin: C++ <variant>. Functions: `convert_to_text`, `convert_to_int`, `variant_is_number`, `variant_score`, `variant_text`.

## C#-inspired (30)

- **`cs_array`** - Index and range helpers Origin: .NET System.Array helpers. Functions: `reverse_index`, `rotate_index`, `grow_capacity`, `sum_range`, `count_multiples`, `clamp_index`.
- **`cs_bitconverter`** - Bit packing helpers Origin: .NET BitConverter. Functions: `pack_bytes`, `unpack_byte`, `swap_endian32`, `high_word`, `low_word`, `sign_extend_byte`.
- **`cs_buffer`** - Block and alignment helpers Origin: .NET System.Buffer alignment helpers. Functions: `round_up`, `align_down`, `bytes_remaining`, `block_index`, `offset_in_block`, `clamp_length`.
- **`cs_char`** - Character checks and simple case changes Origin: .NET Char. Functions: `char_code`, `char_is_digit`, `char_is_letter`, `char_is_upper`, `char_is_lower`, `char_to_lower`, `char_to_upper`, `digit_value`.
- **`cs_collections`** - Hash and key packing helpers Origin: .NET System.Collections.Generic hashing helpers. Functions: `pair_key`, `pair_first`, `pair_second`, `combine_hash`, `next_capacity`.
- **`cs_comparer`** - Three-way comparisons Origin: .NET System.Collections.Generic.Comparer. Functions: `compare_ints`, `compare_strings`, `compare_lengths`, `compare_bools`.
- **`cs_convert`** - Number base conversions Origin: .NET Convert. Functions: `base_digit_char`, `digit_of_char`, `to_base`, `from_base`, `to_hex`, `to_binary`, `hex_to_int`, `bool_text`.
- **`cs_crypto`** - Simple hashes and text ciphers Origin: .NET System.Security.Cryptography helpers (educational, non-cryptographic). Functions: `djb2_hash`, `fnv1a_hash`, `xor_text`, `caesar_text`.
- **`cs_datetime`** - Calendar helpers Origin: .NET DateTime calendar methods. Functions: `is_leap_year`, `days_in_month`, `days_in_year`, `day_of_year`, `weekday_name`, `month_name`.
- **`cs_decimal`** - Money rounding helpers Origin: .NET System.Decimal money arithmetic. Functions: `round_to_cents`, `dollars_to_cents`, `cents_to_dollars`, `percent_of`, `apply_percent`.
- **`cs_double`** - Decimal number helpers Origin: .NET System.Double helpers. Functions: `approx_equal`, `is_integer_value`, `clamp_float`, `lerp`, `round_digits`.
- **`cs_encoding`** - Byte and text encodings Origin: .NET System.Text.Encoding helpers (ASCII bytes, hex, base64). Functions: `ascii_sum`, `hex_digit`, `hex_encode`, `hex_value`, `hex_decode`, `base64_value`, `base64_char`, `base64_encode`, `base64_decode`.
- **`cs_globalization`** - Number and word formatting Origin: .NET System.Globalization formatting helpers. Functions: `group_digits`, `pad_number`, `format_cents`, `ordinal`, `plural_word`.
- **`cs_guid`** - GUID text helpers Origin: .NET Guid formatting and checks. Functions: `hex_nibble`, `next_value`, `short_guid`, `guid_from`, `is_hex_char`, `is_guid_shape`, `empty_guid`.
- **`cs_int32`** - Whole number digit helpers Origin: .NET System.Int32 helpers. Functions: `magnitude_i32`, `is_even`, `is_odd`, `digit_sum`, `digit_count`, `reverse_digits`.
- **`cs_int64`** - Big whole number helpers Origin: .NET System.Int64 helpers. Functions: `sum_digits64`, `reverse64`, `is_palindrome_number`, `gcd64`, `pow10`.
- **`cs_json`** - JSON text helpers Origin: .NET System.Text.Json writer helpers (scalar values). Functions: `json_escape`, `json_string`, `json_bool`, `json_number`, `json_pair`, `is_json_null`.
- **`cs_linq`** - Scalar sequence aggregates Origin: .NET LINQ aggregate operators. Functions: `sum_to`, `sum_of_squares`, `count_divisible`, `count_between`, `first_divisible`, `average_even`.
- **`cs_math`** - Basic numeric helpers Origin: .NET Math. Functions: `sign`, `clamp`, `max3`, `min3`, `is_power_of_two`, `big_pow`, `degrees_to_radians`, `radians_to_degrees`.
- **`cs_numerics`** - Small vector helpers Origin: .NET System.Numerics.Vector2 and Vector3 math. Functions: `dot2`, `dot3`, `length2`, `length3`, `determinant2`, `distance2`.
- **`cs_path`** - File path text helpers Origin: .NET System.IO.Path (handles `/` and `\` separators). Functions: `last_separator`, `file_name`, `dir_name`, `extension`, `file_stem`, `join2`.
- **`cs_progress`** - Progress bar text helpers Origin: .NET progress reporting helpers. Functions: `percent_done`, `filled_blocks`, `progress_bar`, `spinner_frame`, `eta_seconds`.
- **`cs_random`** - Seeded pseudo-random helpers Origin: .NET Random (stateless: pass the seed along). Functions: `next_seed`, `next_unit`, `next_between`, `coin_flip`, `pick_digit`.
- **`cs_regex`** - Simple text pattern checks Origin: .NET Regex (common whole-text patterns, no backtracking). Functions: `is_digits`, `is_alpha`, `is_alpha_num`, `is_identifier`, `is_hex_char`, `matches_hex`, `count_digits`.
- **`cs_string`** - Text helpers Origin: .NET String methods. Functions: `is_blank`, `count_char`, `pad_left`, `pad_right`, `remove_spaces`, `title_case`, `truncate_text`, `count_words`.
- **`cs_stringbuilder`** - String building helpers Origin: .NET System.Text.StringBuilder. Functions: `repeat_char`, `join_two`, `join_three`, `append_line`, `indent_lines`, `remove_prefix`, `remove_suffix`.
- **`cs_text`** - Word and line helpers Origin: .NET System.Text text utilities. Functions: `reverse_words`, `clean_lower`, `is_palindrome`, `count_words`, `initials`, `count_lines`, `kebab_case`.
- **`cs_timespan`** - Time span arithmetic and formatting Origin: .NET TimeSpan. Functions: `total_seconds`, `total_minutes`, `seconds_of_day`, `two_digits`, `format_clock`, `format_days`.
- **`cs_uri`** - URI text helpers Origin: .NET Uri parsing (text only, no network access). Functions: `last_slash`, `scheme_of`, `is_absolute_uri`, `is_https`, `file_name_of`, `extension_of`, `host_of`.
- **`cs_xml`** - XML text helpers Origin: .NET System.Xml writer escaping helpers. Functions: `xml_escape`, `xml_attr`, `xml_element`, `xml_self_closing`, `is_xml_decl`.

