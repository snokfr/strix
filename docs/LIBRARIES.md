# Strix Libraries (v11.0.0)

Strix v11.0 comes with **261 ready-made libraries**:

| Group | Count | Folder | Names |
|-------|-------|--------|-------|
| Python-inspired | 201 | `lib/python/` | plain names such as `math`, `json`, `base64` |
| C++-inspired | 30 | `lib/cpp/` | names that start with `cpp_`, such as `cpp_algorithm` |
| C#-inspired | 30 | `lib/cs/` | names that start with `cs_`, such as `cs_linq` |

The libraries are **compact ports**: each one gives a small, useful subset of
the original library in pure Strix. They are not full copies. The exception is
`logging` (new in v10.0), a full stateless logging toolkit in the Python style:
levels and thresholds, UTC time text, record templates, `%`-style formatting,
JSON records, stream text, file handlers, and rotating files. It has no global
logger registry, so pass the level, template, path, and time to each call.
Its limits: timestamps are UTC; `format_message` fills only the first
placeholder; `format_values` splits values on `|` (a value cannot contain `|`,
missing values become empty text, and extra values are ignored); width and
precision flags are not supported; JSON escapes control bytes as `\u00XX` and
`%r` as `\xHH`; rotation is size-based only. GUIDE.md section 23 has all the
call rules. `hashlib`, `hmac`, and the digest calls of `cs_crypto` give real
SHA-256, SHA-1, MD5, and HMAC-SHA256 hex values. The legacy checksum calls
(djb2, FNV-1a, XOR, Caesar), `secrets` (deterministic seeds), and `zxcvbn`
(a simple password-strength heuristic) are teaching tools and are **not** safe
for real security work.

The v11.0 library pass upgrades 16 modules from tiny helper sets to fuller
architectures: `hashlib` (real SHA-256, SHA-1, MD5 plus checksums), `hmac`
(HMAC-SHA256 with verify_sha256), `cs_crypto` wrappers, `cmath` (22 complex
helpers), `statistics` (18 order and spread helpers on comma lists), `random`
(12 seeded calls), `json` (12 unescape, extractor, and array helpers),
`pathlib` (13 suffix and slash helpers), `glob` (folder matching through
read_dir), `shutil` (real text-file copy, move, touch, and byte-size calls),
`pyfiglet` (built-in 4x5 block font), `rich`, `tqdm`, `prettytable`,
`terminaltables`, and `tabulate` (general CSV-row renderers). Limits: library
calls still take and return scalars; list-style inputs use comma-separated text
(spaces are trimmed and empty fields are ignored where the library notes say
so); order statistics scan that text instead of a stored array; SHA and HMAC
calls are one-shot whole-string calls (no streaming); `glob` checks one folder
(non-recursive) with `fnmatch`; `shutil` copies text files only; tables use
simple comma cells with no quoting; `pyfiglet` draws an ASCII block font, not
FIGlet `.flf` files; `rich` and `tqdm` return text only (no colors or terminal
control); `json.unescape_string` turns surrogate halves into `?` and drops a NUL
code because Strix text cannot hold zero bytes; `shutil.copy_if_exists` gives
`true` when the source is missing (it skips the copy). GUIDE.md section 23 has
call rules and examples. Every entry's Func
tions list below matches its public exports, and `TestLibraryDocsMatchExports`
checks that architecture rule.

Some modules added in v7.0 have real limits worth knowing:

- `zlib` gives CRC32, Adler32, and Fletcher checksums only. It does not
  compress or decompress (no deflate).
- `h3` uses a simplified grid index helper, not true H3 geometry.
- `geopy` and `geographiclib` use a spherical Earth model with a series
  approximation for inverse trig; `utm` and coordinate helpers are
  approximate and cover common cases only.
- `convertdate` does Gregorian dates and Julian day numbers only (not Hebrew
  or Islamic calendars).
- `jinja2` and `chevron` substitute `{{ name }}` variables and strip tags and
  comments only; they have no loops or conditionals.
- `configparser` and `tomlkit` read simple flat sections and scalar values
  only. `xmltodict` reads simple tags and attributes.
- `locale` and `babel` group ASCII digits for a few styles; currency symbols
  are ASCII codes because Strix strings are byte-based.
- `pyfinance`, `empyrical`, `ta`, `finta`, `mibian`, and `statsmodels` use
  compact scalar formulas on numbers you pass in.
- `mimesis` and `loremipsum` are deterministic text helpers: the same seed
  always gives the same text. They have no clock or random source.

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
- Python's `struct` module is named `pystruct` here, because `struct` is a
  Strix keyword. Use `use pystruct` and `pystruct.calcsize("3i")`.
- Every library function has type notes, and there are no hidden globals.
  Functions return numbers, text, or `bool`; they do not print.
- Library functions cannot take or return arrays, and structs from libraries
  share one global type name space (use unique struct names).
- More about the rules and the error codes (E0500 to E0509) is in
  [GUIDE.md](GUIDE.md), section 23.

The rest of this page lists every library, its origin, and its functions.
Functions whose names start with `_` are helpers inside the library and are
not shown as part of the public list.

A 100-round fidelity pass (catalog, file rules, loading every library alone,
this catalog, generated symbols, and a runtime fixture) is recorded in
[FIDELITY.md](FIDELITY.md). The tool that runs it is `go run ./tools/fidelity
-rounds 100`; it lives in `tools/fidelity/`.

The v8.0 file, command-line, environment, HTTP, and window calls and the v9.0
time, random, text, array, folder, path, and URL calls are built into the
compiler. They do not add or change library modules. The v10.0 `logging`
module is a normal library: write `use logging` and pass the settings to each
call. It uses the v8.0 file calls and the v9.0 time and text calls. The v11.0
compiler built-ins (`atan`, `asin`, `acos`, `sinh`, `cosh`, `tanh`, `degrees`,
`radians`, `atan2`, `trim_start`, `trim_end`) are built in too; the v11.0
library upgrades change functions inside the existing 16 modules and add no
new catalog entries. See [GUIDE.md](GUIDE.md), sections 13, 20, 21, and 23.


## Python-inspired (201)

- **`aniso8601`** - parse ISO 8601 dates and durations Origin: Python's aniso8601 library. Functions: `iso_year`, `iso_month`, `iso_day`, `valid_iso_date`, `parse_duration`, `format_duration`, `date_to_iso`.
- **`anytree`** - path-based tree node helpers Origin: Python's anytree library. Functions: `normalize`, `depth`, `node_name`, `parent_path`, `join_path`, `is_ancestor`, `common_ancestor`.
- **`argparse`** - tiny argument-string helpers (subset of Python's argparse) Origin: Python's argparse module. Functions: `norm_args`, `usage_line`, `flag_present`, `value_of`, `int_value`, `positional_count`.
- **`array`** - typecode facts for Python's array module Origin: Python's array module. Functions: `typecode_size`, `valid_typecode`, `bytes_needed`, `code_name`, `wrap_index`.
- **`arrow`** - friendly date text, shifting, and spans Origin: Python's arrow package. Functions: `month_short`, `humanize_days`, `shift_days`, `shift_months`, `span_days`, `is_weekend`, `format_nice`.
- **`attrs`** - record fields kept as name=value pairs Origin: Python's attrs library. Functions: `field_pair`, `has_field`, `parse_field`, `with_field`, `field_count`, `to_tuple_text`.
- **`babel`** - locale-style number grouping and compact number text Origin: Python's babel library. Functions: `group_with`, `group_int`, `group_indian`, `format_currency`, `parse_grouped`, `compact_number`.
- **`base58`** - Bitcoin-style base58 encoding for whole numbers Origin: Python's base58 library. Functions: `alphabet`, `encode_with`, `decode_with`, `encode`, `decode`, `is_valid`, `char_value`, `digit_count`.
- **`base62`** - base62 encoding for whole numbers Origin: Python's base62 library. Functions: `alphabet`, `encode_with`, `decode_with`, `encode`, `decode`, `encode_fixed`, `is_valid`, `char_value`, `digit_count`.
- **`base64`** - encode and decode text with the Base64 alphabet. Origin: Python's base64 module (byte-oriented). Functions: `encode`, `decode`, `urlsafe_encode`, `urlsafe_decode`, `is_valid`.
- **`beautifulsoup`** - small HTML text helpers (strip tags, attributes) Origin: Python's beautifulsoup4 package. Functions: `strip_tags`, `get_text`, `has_tag`, `attribute`, `count_occurrences`, `count_tag`, `text_length`.
- **`bidict`** - two-way string maps stored as "key=value,key=value" Origin: Python's bidict library. Functions: `get`, `has_key`, `has_value`, `inverse`, `size`, `keys`, `values`.
- **`binascii`** - hex conversions and the CRC-CCITT checksum. Origin: Python's binascii module. Functions: `hexlify`, `unhexlify`, `to_hex`, `from_hex`, `crc_hqx`.
- **`bisect`** - binary search over an arithmetic sequence Origin: Python's bisect library. Functions: `bisect_left_ap`, `bisect_right_ap`, `contains_ap`, `insert_index`, `search_steps`.
- **`bitarray`** - bit helpers for 31-bit whole numbers (bitarray-inspired subset) Origin: bitarray. Functions: `mask_for`, `set_bit`, `clear_bit`, `toggle_bit`, `test_bit`, `popcount`, `bit_string`.
- **`bitmath`** - binary byte unit conversions Origin: Python's bitmath library. Functions: `kib`, `mib`, `gib`, `tib`, `bytes_to_kib`, `bytes_to_mib`, `unit_factor`, `to_bytes`.
- **`bitstruct`** - bit packing, unpacking, and signed field helpers Origin: Python's bitstruct library. Functions: `mask`, `get_bits`, `set_bits`, `pack_fields`, `sign_extend`, `bit_count`, `lowest_set_bit`.
- **`boltons`** - small text and number helpers (boltons-style utilities) Origin: Python's boltons library. Functions: `is_blank`, `first_nonempty`, `strip_quotes`, `is_vowel`, `pluralize`, `chunk_text`, `byte_size_text`.
- **`box`** - records of key=value pairs separated by semicolons (box-style) Origin: Python's python-box library. Functions: `segment_key`, `segment_value`, `get_value`, `has_key`, `set_value`, `delete_key`, `keys_of`, `values_of`, `merge_records`.
- **`business_calendar`** - weekday business-day counting and stepping helpers Origin: Python's business_calendar library. Functions: `weekday_from_date`, `is_business_day`, `normalize_weekday`, `add_business_days`, `business_days_between`, `next_business_weekday`, `previous_business_weekday`, `business_days_in_year`.
- **`calendar`** - calendar arithmetic helpers Origin: Python's calendar library. Functions: `leap`, `days_in_month`, `days_in_year`, `weekday`, `month_name`.
- **`cerberus`** - validation rules that return readable errors Origin: Python's cerberus library. Functions: `only_digits`, `is_integer_text`, `is_number_text`, `is_boolean_text`, `min_length_ok`, `max_length_ok`, `validate_kind`, `error_report`.
- **`chardet`** - guess the encoding of a byte string. Origin: the chardet package (ASCII, UTF-8, Latin-1 checks). Functions: `is_ascii`, `utf8_valid`, `detect`, `count_non_ascii`, `looks_binary`, `to_ascii_safe`.
- **`chempy`** - molar mass, solution and ideal gas calculations Origin: Python's chempy library. Functions: `add_mass`, `moles`, `mass`, `concentration`, `dilution`, `ideal_gas_pressure`, `ideal_gas_volume`.
- **`chevron`** - Mustache-style templates with {{ key }} tags and comments Origin: Python's chevron library. Functions: `open_tag`, `close_tag`, `replace_all`, `has_key`, `render`, `render_two`, `strip_comments`, `escape_html`.
- **`click`** - command-line text helpers (Click-inspired subset) Origin: click. Functions: `style`, `option_line`, `command_help`, `prompt_label`, `confirm_text`, `param_count`.
- **`cmath`** - complex-number helpers given as real and imaginary decimal parts: arithmetic, polar form, exp, log, sqrt, and pow Origin: Python's cmath library. Functions: `modulus`, `polar_real`, `polar_imag`, `mul_real`, `mul_imag`, `add_real`, `add_imag`, `sub_real`, `sub_imag`, `div_real`, `div_imag`, `conjugate_real`, `conjugate_imag`, `arg`, `exp_real`, `exp_imag`, `log_real`, `log_imag`, `sqrt_real`, `sqrt_imag`, `pow_real`, `pow_imag`.
- **`codecs`** - classic text ciphers and byte helpers. Origin: Python's codecs module (rot13, caesar, rot47, vigenere-style xor). Functions: `caesar`, `rot13`, `rot47`, `xor_cipher`, `utf8_len`, `is_ascii`.
- **`collections`** - character counts and small text collections Origin: Python's collections library. Functions: `count_char`, `most_common_char`, `count_word`, `unique_chars`, `is_anagram`, `strip_char`.
- **`colorama`** - ANSI color strings (colorama-inspired subset, no printing) Origin: colorama. Functions: `paint`, `red`, `green`, `blue`, `bold`, `reset`.
- **`colorhash`** - deterministic colors from text (like colorhash) Origin: Python's colorhash library. Functions: `hash_text`, `hue_for_text`, `hex_digit`, `hex_byte`, `hex_for_text`, `rgb_text_for_text`, `hex_value`, `is_hex_color`, `hex_to_rgb_text`, `contrast_for_color`.
- **`colorsys`** - color conversions between RGB and HSV Origin: Python's colorsys library. Functions: `rgb_to_hue`, `rgb_to_luminance`, `rgb_to_saturation`, `hsv_red`, `hsv_green`, `hsv_blue`.
- **`configparser`** - Read INI-style config text: sections, keys, and values Origin: Python's configparser module. Functions: `strip_line_comment`, `section_of`, `split_key`, `split_value`, `has_section`, `has_option`, `get_value`, `list_sections`, `list_options`, `count_options`.
- **`construct`** - integer byte packing and unpacking helpers Origin: Python's construct library. Functions: `u16_be`, `u16_le`, `u32_be`, `u32_le`, `bytes_needed`, `byte_at`, `sign_extend_u8`.
- **`convertdate`** - Gregorian calendar dates and Julian day numbers Origin: Python's convertdate library. Functions: `gregorian_to_jd`, `is_leap_year`, `days_in_month`, `days_between`, `jd_to_year`, `jd_to_month`, `jd_to_day`.
- **`copy`** - copy and replace helpers for text and bounds Origin: Python's copy library. Functions: `clone_text`, `clamp_copy`, `sign_copy`, `replace_copy`, `fill_text`.
- **`croniter`** - cron field matching and alignment helpers Origin: Python's croniter library. Functions: `nth_field`, `atom_matches`, `field_matches`, `valid_field`, `step_value`, `cron_matches`.
- **`csv`** - read and write simple comma-separated rows. Origin: Python's csv module. Functions: `escape_field`, `field_count`, `get_field`, `get_last_field`, `join_fields`.
- **`dateparser`** - Parse common date formats and do simple date arithmetic Origin: Python's dateparser library. Functions: `month_number`, `month_name`, `is_leap_year`, `days_in_month`, `pad2`, `pad4`, `make_iso`, `three_parts`, `parse_date`, `days_from_civil`, `date_serial`, `days_between`.
- **`datetime`** - date arithmetic and ISO date text helpers Origin: Python's datetime module. Functions: `floor_div`, `pad2`, `pad4`, `leap`, `days_from_civil`, `civil_from_days`, `parse_date`, `add_days`, `days_between`, `weekday_name`.
- **`dateutil`** - flexible date text helpers Origin: Python's dateutil package. Functions: `pad2`, `days_in_month`, `is_valid_date`, `format_date`, `normalize_date`, `add_months`, `relative_days`, `weekday_of`.
- **`decimal`** - money and fixed-place decimal helpers Origin: Python's decimal library. Functions: `round_places`, `to_cents`, `from_cents`, `add_cents`, `percent_of`, `apply_discount`.
- **`deepdiff`** - report where two texts differ Origin: Python's deepdiff library. Functions: `first_diff`, `common_prefix`, `common_suffix`, `changed_chars`, `line_delta`, `diff_summary`.
- **`difflib`** - compare two strings and score how alike they are. Origin: Python's difflib module (simplified ratio). Functions: `ratio`, `quick_ratio`, `partial_ratio`, `is_similar`, `best_match`, `compare`.
- **`docopt`** - Read simple usage text and command-line argument text Origin: Python's docopt library. Functions: `first_line`, `usage_line`, `command_name`, `usage_tokens`, `token_end`, `skip_spaces`, `take_token`, `positionals`, `get_positional`, `has_option`, `get_option`.
- **`docutils`** - reStructuredText text helpers Origin: Python's docutils library. Functions: `rst_escape`, `section_title`, `is_adornment`, `bullet_list`, `numbered_list`, `literal_block`, `definition_term`.
- **`email`** - email address text helpers Origin: Python's email package. Functions: `at_index`, `has_space`, `local_of`, `domain_of`, `is_valid`, `normalize`, `mailbox`.
- **`email_validator`** - detailed email address validation text helpers Origin: Python's email_validator package. Functions: `validate`, `is_valid`, `split_at`, `normalize_valid`, `is_disposable`, `is_role`.
- **`empyrical`** - common performance and drawdown metrics Origin: Python's empyrical library. Functions: `total_return`, `annual_return`, `annual_volatility`, `sharpe_ratio`, `sortino_ratio`, `max_drawdown`, `calmar_ratio`.
- **`faker`** - deterministic fake names, emails, cities, phones, and sentences. Origin: the Faker package (seeded, repeatable data). Functions: `fake_name`, `fake_email`, `fake_city`, `fake_phone`, `fake_sentence`, `fake_bool`.
- **`filetype`** - Detect file kinds from magic bytes in text data Origin: Python's filetype library. Functions: `lower_trim`, `kind`, `extension`, `is_archive`, `is_document`, `is_image`.
- **`finta`** - momentum, range and channel indicators Origin: Python's finta library. Functions: `sma`, `ema`, `roc`, `rsi`, `true_range`, `typical_price`, `bollinger_band`.
- **`fnmatch`** - file name matching with "*" and "?" Origin: Python's fnmatch module. Functions: `match_at`, `match`, `match_casefold`, `filter_match`, `has_wildcard`, `match_ext`.
- **`fractions`** - exact fractions kept as a numerator and a denominator Origin: Python's fractions library. Functions: `gcd_i`, `reduce_num`, `reduce_den`, `add_num`, `add_den`, `compare`.
- **`frozendict`** - immutable string maps stored as "key=value,key=value" Origin: Python's frozendict library. Functions: `get`, `has_key`, `has_pair`, `put_new`, `remove_key`, `merge`, `hash_code`, `size`.
- **`functools`** - small function-combining helpers Origin: Python's functools library. Functions: `identity`, `apply_op`, `apply_twice`, `apply_times`, `pipeline`.
- **`fuzzywuzzy`** - fuzzy text matching scores from 0 to 100 Origin: Python's fuzzywuzzy library. Functions: `lev_rec`, `scaled_ratio`, `ratio_score`, `partial_score`, `best_score`, `best_match`, `normalize_spaces`, `token_ratio`, `weighted_score`.
- **`geographiclib`** - WGS84 constants and distance unit helpers Origin: Python's geographiclib library. Functions: `equatorial_radius_km`, `polar_radius_km`, `flattening`, `distance_km`, `km_to_miles`, `miles_to_km`, `meters_to_feet`, `feet_to_meters`.
- **`geopy`** - latitude/longitude distance and bearing helpers Origin: Python's geopy library (spherical Earth model). Functions: `deg_to_rad`, `rad_to_deg`, `atan_approx`, `atan2_approx`, `asin_approx`, `haversine_km`, `haversine_miles`, `initial_bearing`, `destination_lat`, `destination_lon`.
- **`getopt`** - tiny command-line string helpers (Python getopt-inspired subset) Origin: Python's getopt module. Functions: `is_space`, `normalize_args`, `find_flag`, `has_option`, `option_arg`, `positional_count`, `first_positional`.
- **`glob`** - pattern matching over comma-separated name lists, paths, and real folder listings (read_dir) Origin: Python's glob module. Functions: `has_magic`, `filter_names`, `first_match`, `count_matches`, `match_path`, `match_folder`, `count_folder`, `first_folder`.
- **`gmpy2`** - 64-bit integer math (gcd, primes, roots, inverses) Origin: the gmpy2 package. Functions: `gcd64`, `lcm64`, `powmod`, `is_prime64`, `isqrt64`, `modinv`.
- **`graphlib`** - graph size and shape formulas Origin: Python's graphlib library. Functions: `max_edges`, `max_directed_edges`, `edge_density_percent`, `triangles_complete`, `is_complete`, `is_tree`.
- **`h3`** - simplified grid cell index helpers with resolution numbering Origin: Python's h3 library (simple grid indexing, not true H3 geometry). Functions: `encode_cell`, `resolution`, `row`, `col`, `is_valid`, `parent`, `ring_size`, `grid_distance`.
- **`hashids`** - alphabet-based number encoding and decoding helpers Origin: Python's hashids library. Functions: `encode_one`, `decode_one`, `alphabet_ok`, `encode_pair`, `pair_part`, `checksum_char`, `verify_code`.
- **`hashlib`** - SHA-256, SHA-1, and MD5 hex digests plus checksums (CRC-32, Adler-32, FNV-1a, djb2, sdbm), all in pure Strix Origin: Python's hashlib module. Functions: `sha256_hex`, `sha1_hex`, `md5_hex`, `crc32_hex`, `adler32`, `adler32_hex`, `fnv1a32`, `djb2`, `sdbm`.
- **`heapdict`** - binary min-heap index and shape helpers Origin: Python's heapdict library. Functions: `parent_index`, `left_child`, `right_child`, `children_count`, `last_parent`, `leaf_count`, `heap_height`, `depth_of`.
- **`heapq`** - index arithmetic for a binary heap Origin: Python's heapq library. Functions: `parent`, `left_child`, `right_child`, `heap_depth`, `sift_up_steps`, `sift_down_steps`.
- **`hmac`** - real HMAC-SHA256 hex tags with verify_sha256, plus legacy keyed teaching helpers Origin: Python's hmac module: HMAC-SHA256 and keyed FNV-style helpers. Functions: `hmac_sha256_hex`, `verify_sha256`, `sign`, `verify`, `digest_hex`, `derive_key`, `xor_tag`.
- **`holidays`** - Gregorian calendar and fixed holiday date math Origin: Python's holidays library. Functions: `is_leap_year`, `days_in_month`, `weekday`, `easter_month`, `easter_day`, `nth_weekday`.
- **`html`** - escape, unescape, and strip HTML tags. Origin: Python's html module. Functions: `escape_html`, `unescape_html`, `strip_tags`, `tag_name`, `word_count`.
- **`humanfriendly`** - parse and format sizes, timespans and numbers Origin: Python's humanfriendly library. Functions: `size_multiplier`, `parse_size`, `format_size`, `format_timespan`, `parse_boolean`, `group_number`, `format_number`.
- **`humanize`** - make numbers and text friendly for people. Origin: the humanize package. Functions: `intcomma`, `intword`, `naturalsize`, `ordinal`, `truncate_words`, `oxford_comma`.
- **`imghdr`** - Detect common image formats from the first bytes of data Origin: Python's imghdr module. Functions: `is_png`, `is_jpeg`, `what`, `is_image`, `extension_of`.
- **`inflect`** - English plurals, articles, ordinals, and snake_case names. Origin: the inflect package. Functions: `pluralize`, `singularize`, `article`, `ordinal`, `underscore`.
- **`inflection`** - English plural and case helpers for identifiers and words Origin: Python's inflection library. Functions: `is_vowel`, `pluralize`, `singularize`, `camelize`, `underscore`, `humanize`, `ordinalize`.
- **`ipaddress`** - IPv4 address text helpers Origin: Python's ipaddress module. Functions: `ipv4_value`, `is_ipv4`, `ipv4_to_int`, `int_to_ipv4`, `is_private`, `is_loopback`, `same_subnet`.
- **`iso4217`** - ISO currency names, symbols and minor units for common currencies Origin: Python's iso4217 library. Functions: `currency_name`, `symbol`, `minor_units`, `is_currency`, `numeric`.
- **`isodate`** - ISO 8601 durations, date validation, and calendar helpers Origin: Python's isodate library. Functions: `is_digit_c`, `days_in_month`, `is_valid_date`, `parse_duration`, `format_duration`, `days_from_civil`, `weekday`.
- **`itertools`** - counting and range products Origin: Python's itertools library. Functions: `factorial`, `npr`, `ncr`, `sum_range`, `product_range`, `count_pairs`.
- **`jellyfish`** - string distance and similarity helpers Origin: Python's jellyfish library. Functions: `levenshtein_distance`, `hamming_distance`, `similarity`, `longest_common_prefix`, `longest_common_suffix`, `is_anagram`.
- **`jinja2`** - Small text templates with {{ name }} placeholders Origin: Python's Jinja2 template library. Functions: `braces`, `close_braces`, `replace_all`, `has_var`, `render`, `render_two`, `strip_blocks`, `escape_html`, `render_escaped`.
- **`json`** - quote, validate, unescape, and read JSON text with typed extractors and top-level array helpers. Origin: Python's json module. Functions: `escape_string`, `quote`, `unescape_string`, `is_valid`, `kind`, `extract_string`, `extract_value`, `extract_int`, `extract_float`, `extract_bool`, `array_length`, `array_item`.
- **`jsonschema`** - helper checks for JSON text and schema-like rules Origin: Python's jsonschema library. Functions: `json_escape`, `looks_like_object`, `looks_like_array`, `braces_balanced`, `has_field`, `is_number_text`, `is_json_scalar`.
- **`locale`** - number grouping and decimal separators for common locales Origin: Python's locale library. Functions: `decimal_separator`, `thousands_separator`, `group_with`, `format_localized`, `localized_decimal`, `format_currency_localized`.
- **`logging`** - full stateless Python-style logging toolkit: levels, UTC time text, record templates, %-formatting, JSON lines, filters, stream, file, and size-based rotating handlers (no global logger registry) Origin: Python's logging module. Functions: `notset_level`, `debug_level`, `info_level`, `warning_level`, `error_level`, `critical_level`, `level_number`, `level_number_or`, `level_name`, `is_valid_level`, `level_values`, `is_enabled`, `is_enabled_name`, `format_time`, `format_asctime`, `now_text`, `now_seconds_text`, `basic_format`, `default_format`, `format_basic`, `format_message`, `format_values`, `format_record`, `format_record_named`, `format_json`, `log_line`, `debug`, `info`, `warning`, `warn`, `error`, `critical`, `fatal`, `emit_if`, `emit_named_if`, `filter_record`, `stream_simple`, `stream_named`, `stream_record`, `stream_json`, `append_line`, `log_file`, `log_file_named`, `log_now`, `log_at`, `rotate_file`, `log_rotating`, `log_rotating_simple`.
- **`loguru`** - log level helpers and one-line log records Origin: Python's loguru library. Functions: `level_number`, `level_name`, `is_error`, `should_log`, `log_line`, `log_record`, `stack_line`.
- **`loremipsum`** - classic placeholder text helpers Origin: Python's loremipsum library. Functions: `classic_word`, `lorem_words`, `paragraph`, `word_count`, `char_count`, `sentence_count`.
- **`markdown`** - tiny Markdown text to HTML helpers Origin: Python's markdown package. Functions: `heading_level`, `heading`, `replace_all`, `to_html`, `strip_heading_marks`, `strip_markdown`, `html_escape`, `bold`, `has_heading`.
- **`markupsafe`** - Escape and clean text for safe HTML output Origin: Python's MarkupSafe library. Functions: `replace_all`, `escape`, `unescape`, `strip_tags`, `url_encode`, `linebreaks`.
- **`math`** - small math helpers Origin: Python's math library. Functions: `pi`, `gcd`, `lcm`, `isqrt`, `hypot`.
- **`metaphone`** - Soundex and simplified Metaphone phonetic codes Origin: Python's metaphone library. Functions: `soundex_digit`, `soundex_code`, `metaphone_code`, `phonetic_match`, `vowel_count`, `consonant_count`.
- **`mibian`** - Black-Scholes option prices and deltas Origin: Python's mibian library. Functions: `norm_cdf`, `d1`, `call_price`, `put_price`, `call_delta`, `put_delta`.
- **`mimesis`** - deterministic fake words, names and colors from a seed Origin: Python's mimesis library. Functions: `syllable`, `fake_word`, `fake_name`, `hex_digit`, `fake_color`, `pseudo_int`, `fake_sentence`.
- **`mimetypes`** - Guess MIME types from file extensions and back Origin: Python's mimetypes module. Functions: `extension_of`, `guess_type`, `extension_for`, `is_image`, `is_text`, `strip_extension`, `add_extension`.
- **`mistune`** - small Markdown-to-HTML helper functions Origin: Python's mistune library. Functions: `escape_html`, `strong`, `emphasis`, `code_span`, `link`, `heading`, `paragraph`.
- **`more_itertools`** - counting helpers (more-itertools-inspired subset) Origin: more-itertools. Functions: `triangular`, `window_count`, `chunk_count`, `combinations_count`, `permutations_count`.
- **`mpmath`** - series and iterative algorithms for decimal math Origin: the mpmath package. Functions: `pi_leibniz`, `pi_nilakantha`, `exp_series`, `sin_series`, `cos_series`, `newton_sqrt`.
- **`multidict`** - multi-value string maps stored as "key=value,key=value" Origin: Python's multidict library. Functions: `has_key`, `all_values`, `count_values`, `add_pair`, `remove_key`, `keys`, `key_count`.
- **`networkx`** - graph size, density, degree, and tree helpers Origin: Python's networkx library. Functions: `complete_edges`, `directed_edges`, `density`, `avg_degree`, `degree_sum`, `cyclomatic`, `is_tree`, `triangles_complete`.
- **`num2words`** - turn whole numbers into English words. Origin: the num2words package (0 to 2,147,483,647). Functions: `to_words`, `ordinal_words`, `digits_to_words`, `currency_words`, `approx_words`.
- **`numbers`** - whole-number tests and digit helpers Origin: Python's numbers library. Functions: `is_even`, `is_odd`, `sign`, `digit_sum`, `reverse_digits`, `is_prime`.
- **`numpy`** - scalar helpers for small vectors and arrays Origin: the numpy package. Functions: `dot2`, `norm2`, `clip`, `linspace_step`, `avg3`, `argmax3`.
- **`numpy_financial`** - time value of money formulas Origin: the numpy_financial package. Functions: `fv`, `pv`, `pmt`, `nper`, `compound_interest`, `effective_rate`.
- **`operator`** - apply an operator chosen by its name Origin: Python's operator library. Functions: `apply_i32`, `apply_decimal`, `compare_i32`, `clamp_i32`, `in_range`.
- **`optparse`** - Read command-line flags and option values from argument text Origin: Python's optparse module. Functions: `normalize_flag`, `token_end`, `skip_spaces`, `take_token`, `has_flag`, `option_value`, `count_flags`, `list_flags`, `format_help`.
- **`ordered_set`** - ordered sets stored as comma-separated items Origin: Python's ordered-set library. Functions: `has_item`, `add_item`, `remove_item`, `size`, `index_of_item`, `at_index`, `union`.
- **`pandas`** - column statistics helpers for single values Origin: the pandas package. Functions: `mean_growth`, `percentage_change`, `weighted_mean2`, `rolling_mean3`, `rank_value`, `is_na_marker`.
- **`parsedatetime`** - parse and format simple human time spans Origin: Python's parsedatetime library. Functions: `unit_multiplier`, `parse_duration_seconds`, `format_duration`, `is_duration_text`, `duration_to_minutes`.
- **`pathlib`** - path text helpers: file name, folder, extension, suffix change, slash style, and hidden names. Origin: Python's pathlib module. Functions: `is_sep`, `basename`, `dirname`, `dot_index`, `extension`, `stem`, `join`, `is_absolute`, `with_suffix`, `as_posix`, `is_hidden`, `part_count`, `change_folder`.
- **`pathvalidate`** - Check and clean file names and relative paths Origin: Python's pathvalidate package. Functions: `bad_name_char`, `is_valid_filename`, `sanitize_filename`, `is_valid_extension`, `ensure_extension`, `strip_extension`, `is_safe_relative_path`.
- **`pendulum`** - date seasons, ages, and simple period helpers Origin: Python's pendulum package. Functions: `season`, `quarter`, `days_in_month`, `age_on`, `add_years`, `is_leap_year`.
- **`periodictable`** - names, symbols and masses for common chemical elements Origin: Python's periodictable library. Functions: `symbol`, `name`, `atomic_mass`, `atomic_number`, `neutrons`.
- **`phonenumbers`** - phone number text helpers (simple, offline) Origin: Python's phonenumbers package. Functions: `digits_only`, `us_digits`, `is_valid_us`, `format_national`, `format_international`, `is_uk_mobile`, `country_code`.
- **`pint`** - common unit conversions Origin: the pint package. Functions: `c_to_f`, `f_to_c`, `km_to_miles`, `miles_to_km`, `kg_to_pounds`, `pounds_to_kg`.
- **`platform`** - platform facts from Python's platform module Origin: Python's platform module. Functions: `system`, `release`, `machine`, `processor`, `architecture`, `line`.
- **`posixpath`** - POSIX-style path text helpers Origin: Python's posixpath module. Functions: `is_absolute`, `normalize`, `split_ext`, `common_prefix`, `parts_count`, `strip_trailing`.
- **`pprint`** - pretty-printing helpers (Python pprint-inspired subset) Origin: Python's pprint module. Functions: `repr_str`, `indent_lines`, `wrap_text`, `pretty_pair`, `align_columns`.
- **`prettyprinter`** - readable text formatting helpers Origin: Python's prettyprinter library. Functions: `quote_text`, `format_bool`, `format_percent`, `truncate_middle`, `abbreviate`, `indent_lines`, `format_key_value`.
- **`prettytable`** - plain text tables: two-column helpers plus a general CSV-row renderer with alignment. Origin: prettytable. Functions: `fit`, `separator`, `row2`, `header2`, `table2`, `align_cell`, `render`.
- **`progressbar`** - text progress bars, timers, and spinner frames Origin: Python's progressbar library. Functions: `clamp_percent`, `bar`, `bar_dots`, `percent_of`, `elapsed_text`, `eta_text`, `spinner_frame`, `counter_text`.
- **`pycountry`** - ISO country names, codes and capitals for common countries Origin: Python's pycountry library. Functions: `country_name`, `alpha3`, `capital`, `is_country`, `numeric`.
- **`pydantic`** - small field validation helpers that give a reason text Origin: Python's pydantic package. Functions: `field_ok`, `check_required`, `check_length`, `check_range`, `check_email`, `check_url`, `check_ipv4`.
- **`pydash`** - utility functions for text and numbers Origin: Python's pydash library. Functions: `is_empty`, `default_to`, `dup`, `clamp_num`, `digit_sum`, `pad_left`, `pad_right`.
- **`pyfiglet`** - simple text banners plus a built-in 4x5 block font for A-Z, 0-9, and punctuation Origin: pyfiglet. Functions: `border`, `stretch`, `repeat_line`, `full_banner`, `banner_with`, `banner`.
- **`pyfinance`** - return, growth and risk measures for simple investments Origin: Python's pyfinance library. Functions: `simple_return`, `log_return`, `cagr`, `real_return`, `risk_premium`, `sharpe_ratio`, `compound_value`.
- **`pygments`** - tiny token classifiers (Pygments-inspired subset) Origin: Pygments. Functions: `is_keyword`, `is_digit_char`, `is_alpha_char`, `is_number`, `is_identifier`, `token_kind`.
- **`pyparsing`** - tiny scanning helpers (pyparsing-inspired subset) Origin: pyparsing. Functions: `skip_spaces`, `read_integer`, `read_identifier`, `count_digits`, `scan_keyword`.
- **`pyrsistent`** - persistent vector helpers on comma-separated text Origin: Python's pyrsistent library. Functions: `list_len`, `list_get`, `list_append`, `list_set`, `list_without`, `list_reverse`, `pvector_hash`.
- **`pystruct`** - byte sizes and item counts for Python's struct format strings Origin: Python's struct module. Functions: `char_size`, `is_endian`, `is_digit_char`, `calcsize`, `valid_format`, `count_items`.
- **`pytimeparse`** - parse and format short time spans Origin: Python's pytimeparse library. Functions: `unit_seconds`, `parse_time_seconds`, `parse_minutes`, `pad2`, `format_hms`, `format_iso_duration`, `is_time_text`.
- **`pytrie`** - prefix checks and longest-prefix helpers for string keys Origin: Python's pytrie library. Functions: `is_prefix`, `split_prefix`, `longest_common_prefix`, `has_key`, `prefix_matches`, `common_prefix_all`, `prefix_depth`.
- **`pytz`** - time-zone names and UTC offsets Origin: Python's pytz package. Functions: `is_valid_zone`, `offset_for`, `common_timezones`, `pad2`, `local_time`, `abbreviation`.
- **`pyyaml`** - read and write simple key: value YAML lines. Origin: the PyYAML package. Functions: `get_value`, `has_key`, `scalar_to_bool`, `quote_scalar`, `is_null`, `to_number`.
- **`quantities`** - common length, mass, temperature, and volume conversions Origin: Python's quantities library. Functions: `km_to_miles`, `miles_to_km`, `kg_to_pounds`, `pounds_to_kg`, `celsius_to_fahrenheit`, `fahrenheit_to_celsius`, `liters_to_gallons`.
- **`quopri`** - Encode and decode quoted-printable text Origin: Python's quopri module. Functions: `hex_digit`, `hex_value`, `encode`, `decode`, `is_encoded`, `quote_byte`.
- **`radon`** - source code metrics: lines and cyclomatic complexity Origin: Python's radon library. Functions: `line_count`, `count_kind`, `blank_lines`, `comment_lines`, `code_lines`, `flat_lower`, `count_word`, `cyclomatic_complexity`, `is_simple`.
- **`random`** - deterministic pseudo-random numbers, floats, ranges, choices, weights, and shuffles without hidden state Origin: Python's random library. Functions: `next_seed`, `next_unit`, `randint`, `randfloat`, `randrange`, `coin_flip`, `shuffle_index`, `seed_from_text`, `choice`, `weighted_index`, `gauss`, `shuffle_order`.
- **`rapidfuzz`** - fast similarity scores between short texts Origin: Python's rapidfuzz library. Functions: `lev_rec`, `distance`, `ratio`, `partial_ratio`, `zeros`, `mark_at`, `jaro`, `jaro_winkler`, `hamming`.
- **`re`** - small pattern and character-class helpers. Origin: Python's re module. Functions: `is_digit`, `is_alpha`, `matches`, `find_number`, `find_word`, `count_digits`.
- **`regex`** - word, number, and escaped-pattern helpers. Origin: the regex package (word and number scanning). Functions: `is_word`, `is_number`, `escape_meta`, `find_all_digits`, `contains_word`, `count_word`.
- **`reprlib`** - short repr helpers (Python reprlib-inspired subset) Origin: Python's reprlib module. Functions: `repr_text`, `shorten`, `repr_bool`, `default_maxlen`, `items_summary`.
- **`requests`** - offline request text helpers (URLs, headers, status codes) Origin: Python's requests package. Functions: `hex_digit`, `is_safe`, `encode_query`, `header_value`, `status_class`, `is_success`, `join_query`, `has_json_content_type`.
- **`rich`** - terminal text helpers: panels, rules, tables, trees, bullet lists, and bar charts (no printing) Origin: rich. Functions: `panel`, `bullet`, `table_row`, `heading`, `bar_chart`, `rule`, `render_panel`, `render_table`, `render_tree`, `bullet_list`.
- **`roman`** - Roman numeral text conversion Origin: Python's roman package. Functions: `to_roman`, `letter_value`, `from_roman`, `is_roman`, `add_roman`.
- **`schema`** - small scalar validation rules Origin: Python's schema library. Functions: `required`, `length_between`, `in_choices`, `is_numeric_text`, `is_integer_text`, `in_range`, `int_text_in_range`.
- **`scipy`** - numerical integration and statistics helpers Origin: the scipy package. Functions: `trapezoid`, `simpson`, `sigmoid`, `softplus`, `zscore`, `gaussian`.
- **`secrets`** - deterministic pseudo-random tokens for tests and examples. Origin: Python's secrets module (seeded LCG, not for real security). Functions: `token`, `token_hex`, `token_urlsafe`, `randbelow`, `compare_digest`.
- **`semver`** - Parse, compare, and bump semantic version strings Origin: Python's semver package. Functions: `all_digits`, `core_part`, `prerelease`, `seg`, `valid`, `switch_sep`, `major`, `minor`, `patch`, `compare`, `bump_major`, `bump_minor`, `bump_patch`.
- **`shlex`** - shell-like quoting helpers (Python shlex-inspired subset) Origin: Python's shlex module. Functions: `is_safe_char`, `quote`, `unquote`, `is_quoted`, `word_count`, `first_word`.
- **`shortuuid`** - short alphabet encoding and UUID text formatting Origin: Python's shortuuid library. Functions: `alphabet`, `encode`, `decode`, `is_valid`, `is_hex_char`, `uuid_like`, `compact`, `seeded_token`.
- **`shutil`** - real file copy, move, touch, and byte-size calls plus file name and size text helpers Origin: Python's shutil module. Functions: `copy_name`, `duplicate_name`, `exists_in`, `disk_usage_text`, `is_empty_list`, `copy_file`, `copy_if_exists`, `move_file`, `touch_file`, `file_bytes`.
- **`sklearn`** - distances and score helpers Origin: the scikit-learn package. Functions: `euclidean2`, `manhattan2`, `accuracy`, `mse2`, `precision`, `recall`.
- **`slugify`** - URL-friendly slugs (python-slugify-inspired subset) Origin: python-slugify. Functions: `is_alnum_ascii`, `slug_with`, `slugify`, `is_slug`, `title_from_slug`.
- **`sortedcontainers`** - sorted-range helpers (sortedcontainers-inspired subset) Origin: sortedcontainers. Functions: `insert_pos`, `count_less`, `contains_value`, `value_at`, `median_value`.
- **`soundex`** - Soundex phonetic codes for English names Origin: Python's soundex library. Functions: `soundex_digit`, `is_hw`, `soundex_code`, `soundex_short`, `same_soundex`, `is_soundex_code`.
- **`sqlparse`** - Small SQL text helpers: keywords, comments, and formatting Origin: Python's sqlparse library. Functions: `is_word_c`, `is_keyword`, `normalize_space`, `strip_comments`, `format_sql`, `keyword_count`, `quote_ident`.
- **`statistics`** - mean, spread, middle, and order statistics for comma-separated number lists plus the three-value helpers Origin: Python's statistics library. Functions: `mean3`, `variance3`, `stddev3`, `median3`, `range3`, `value_count`, `mean`, `fmean`, `geometric_mean`, `harmonic_mean`, `median`, `mode`, `variance`, `pvariance`, `stdev`, `pstdev`, `range_span`, `quantile`.
- **`statsmodels`** - summary statistics and simple linear regression helpers Origin: Python's statsmodels library. Functions: `mean`, `variance`, `covariance`, `correlation`, `ols_slope`, `ols_intercept`, `residual`.
- **`string`** - constants and text helpers from Python's string module. Origin: Python's string module. Functions: `ascii_lowercase`, `ascii_uppercase`, `digits`, `hexdigits`, `punctuation`, `capwords`.
- **`stringcase`** - Convert text between snake, camel, kebab, and title case Origin: Python's stringcase library. Functions: `is_upper_c`, `is_lower_c`, `is_sep_c`, `to_snake`, `to_camel`, `to_pascal`, `to_kebab`, `to_title`.
- **`structlog`** - structured key=value log records Origin: Python's structlog library. Functions: `level_number`, `is_error`, `needs_quote`, `quote_value`, `key_value`, `event_record`, `render_pairs`.
- **`sympy`** - scalar algebra helpers Origin: the sympy package. Functions: `poly2_eval`, `poly2_discriminant`, `deriv_poly2_slope`, `factor_count`, `divisors_count`, `is_perfect_square`.
- **`sys`** - version and size facts from Python's sys module Origin: Python's sys module. Functions: `version`, `api_version`, `byteorder`, `max_int_bits`, `float_digits`, `implementation`.
- **`ta`** - moving averages and momentum helpers Origin: Python's ta library. Functions: `sma`, `ema`, `macd`, `momentum`, `roc`, `rsi`, `stoch`.
- **`tablib`** - export text rows as CSV, TSV, HTML, Markdown, LaTeX, JSON Origin: Python's tablib library. Functions: `esc_html`, `csv_escape`, `csv_row`, `tsv_row`, `html_row`, `markdown_row`, `latex_row`, `json_array`.
- **`tabulate`** - align text into plain, pipe, or grid tables with per-column widths and alignments. Origin: the tabulate package. Functions: `pad_right`, `pad_left`, `center_text`, `format_row2`, `format_row3`, `table2`, `align_text`, `format_table`.
- **`termcolor`** - ANSI terminal colors for text Origin: Python's termcolor library. Functions: `color_index`, `color_code`, `bg_color_code`, `is_color_name`, `wrap_ansi`, `colored`, `on_color`, `bold`, `strip_ansi`.
- **`terminaltables`** - ASCII table borders and rows with a general ascii, double, hash, or markdown renderer Origin: Python's terminaltables library. Functions: `fill_char`, `pad_cell`, `border_with`, `width_safe`, `row_with`, `ascii_border`, `ascii_row`, `double_border`, `double_row`, `hash_border`, `table`, `markdown_table`, `render`.
- **`textblob`** - small lexicon sentiment scores for text Origin: Python's textblob library. Functions: `word_score`, `polarity`, `subjectivity`, `classify`, `is_positive`, `word_count`.
- **`textdistance`** - string distance and similarity metrics Origin: Python's textdistance library. Functions: `lev_rec`, `levenshtein`, `hamming`, `common_substring_len`, `unique_chars`, `jaccard`, `ratio`, `zeros`, `mark_at`, `dice_coefficient`.
- **`textstat`** - readability scores from words, sentences and syllables Origin: Python's textstat library. Functions: `is_vowel_char`, `syllable_count`, `word_count`, `sentence_count`, `total_syllables`, `flesch_reading_ease`, `flesch_kincaid_grade`.
- **`textwrap`** - wrap, fill, shorten, and indent text. Origin: Python's textwrap module. Functions: `wrap_lines`, `fill_text`, `shorten`, `indent_text`, `dedent_text`.
- **`time`** - time-of-day and epoch text helpers Origin: Python's time module. Functions: `leap`, `days_in_month`, `pad2`, `seconds_to_hms`, `hms_to_seconds`, `epoch_to_date`, `date_to_epoch`, `epoch_hms`.
- **`toml`** - read and write simple TOML key = value lines. Origin: Python's tomllib/toml handling. Functions: `strip_comment`, `get_value`, `get_section_value`, `parse_bool`, `parse_number`, `quote_string`.
- **`tomlkit`** - Read values and sections from TOML-style config text Origin: Python's tomlkit library. Functions: `strip_comment`, `section_name`, `key_of`, `raw_value`, `has_key`, `get_raw`, `get_string`, `get_int`, `get_bool`, `get_value`, `list_sections`.
- **`toolz`** - small functional helpers (toolz-inspired subset) Origin: toolz. Functions: `identity`, `clamp`, `between`, `lerp`, `sum_to`, `sign_of`.
- **`tqdm`** - progress bar text with rates, elapsed time, and ETA estimates (no printing) Origin: tqdm. Functions: `bar`, `percent_text`, `clock`, `rate_text`, `progress_line`, `elapsed_text`, `eta_text`, `rate_text_ms`, `format_progress`, `format_progress_label`.
- **`traitlets`** - config trait helpers: booleans, identifiers, bounded ints Origin: Python's traitlets library. Functions: `is_bool_text`, `to_bool`, `is_letter`, `is_digit`, `is_identifier`, `clamp_int`, `is_int_text`, `int_text_in_range`, `is_choice`.
- **`types`** - type-tag helpers inspired by Python's types module Origin: Python's types module. Functions: `kind_of`, `is_numeric`, `is_scalar`, `rank_of`, `describe`.
- **`ulid`** - Crockford base32 time and counter encoding helpers Origin: Python's python-ulid library. Functions: `alphabet`, `char_value`, `encode_fixed`, `encode_time`, `encode_counter`, `decode_counter`, `is_valid`, `increment`.
- **`unicodedata`** - character classes and simple Latin-1 folding. Origin: Python's unicodedata module (ASCII and Latin-1 range). Functions: `is_letter`, `is_upper`, `is_lower`, `category`, `fold_ascii`.
- **`unidecode`** - ASCII transliteration for common accents (Unidecode-inspired subset) Origin: Unidecode. Functions: `replace_all`, `to_ascii`, `is_ascii`, `ascii_length`.
- **`uritools`** - Split URI strings into scheme, host, port, path, and query Origin: Python's uritools library. Functions: `scheme`, `after_scheme`, `authority`, `host`, `port`, `without_query`, `path`, `query`, `query_param`, `is_absolute`.
- **`urllib`** - URL quoting and query string text helpers Origin: Python's urllib package. Functions: `hex_digit`, `hex_val`, `is_unreserved`, `quote`, `unquote`, `quote_plus`, `query_value`, `join_url`.
- **`urllib3`** - URL splitting and HTTP status text helpers (offline) Origin: Python's urllib3 package. Functions: `scheme_of`, `host_of`, `port_of`, `is_digits`, `status_text`, `is_success`, `is_redirect`.
- **`user_agents`** - Read browser, operating system, and device from user-agent text Origin: Python's user-agents library. Functions: `browser`, `os_name`, `is_mobile`, `is_bot`, `version_of`, `device_type`, `browser_version`.
- **`utm`** - UTM zone, latitude band, and EPSG code helpers Origin: Python's utm library. Functions: `zone_letter`, `zone_for_longitude`, `central_meridian`, `hemisphere`, `valid_utm`, `zone_designator`, `epsg_code`.
- **`uu`** - Encode and decode text in uuencode form (6-bit groups of 3 bytes) Origin: Python's uu module. Functions: `uu_char`, `encode_line`, `encode`, `decode`, `encoded_len`.
- **`uuid`** - deterministic UUID text values for examples and tests. Origin: Python's uuid module. Functions: `uuid_from_int`, `uuid_from_str`, `uuid4`, `nil_uuid`, `is_valid`, `version_of`.
- **`validators`** - checks for common text formats Origin: Python's validators package. Functions: `is_digit_char`, `is_alpha_char`, `is_hex_char`, `is_email`, `is_url`, `is_int_text`, `is_float_text`, `is_hex_text`, `is_alpha`.
- **`voluptuous`** - coercion and range checks for small schemas Origin: Python's voluptuous library. Functions: `valid_int_text`, `coerce_int`, `as_bool`, `is_positive`, `is_non_negative`, `clamp_value`, `match_text`, `validate_range_text`.
- **`wcwidth`** - terminal display width (wcwidth-inspired subset) Origin: wcwidth. Functions: `char_width`, `text_width`, `pad_right`, `pad_left`, `truncate_width`, `is_wide`.
- **`webcolors`** - CSS color names, hex values, and RGB channel helpers Origin: Python's webcolors library. Functions: `hex_digit_value`, `is_hex_color`, `normalize_hex`, `name_to_hex`, `channel`, `hex_to_rgb_text`, `hex_digit`, `rgb_to_hex`.
- **`word2number`** - turn English number words into whole numbers. Origin: the word2number package. Functions: `word_to_number`, `is_number_word`, `digits_from_words`, `number_words_sum`, `number_words_cmp`.
- **`xml`** - Escape text and build simple XML tags and attributes Origin: Python's xml package. Functions: `replace_all`, `escape_text`, `unescape_text`, `is_valid_tag`, `tag`, `self_closing`, `attr`, `strip_tags`.
- **`xmltodict`** - Read text out of simple XML and wrap XML fragments Origin: Python's xmltodict library. Functions: `find_after`, `tag_close`, `tag_open`, `get_text`, `has_tag`, `count_tag`, `get_attr`, `wrap`.
- **`yarl`** - Build and change URL strings from parts Origin: Python's yarl library. Functions: `build_url`, `is_https`, `strip_query`, `join_url`, `encode_component`, `add_query`, `parse_host`.
- **`zlib`** - CRC32, Adler32, and Fletcher16 checksum helpers Origin: Python's zlib library (checksum functions only, no deflate). Functions: `to_hex`, `crc32`, `crc32_hex`, `adler32`, `adler32_hex`, `fletcher16`, `verify_crc`.
- **`zoneinfo`** - fixed time-zone offsets and text conversion Origin: Python's zoneinfo module. Functions: `known`, `offset_minutes`, `pad2`, `format_offset`, `clock`, `utc_to_zone`, `zone_to_utc`, `zone_label`.
- **`zxcvbn`** - password strength estimate from length and character classes Origin: Python's zxcvbn library. Functions: `char_pool_size`, `entropy_bits`, `is_common_password`, `score`, `feedback`, `crack_time_label`.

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
- **`cs_crypto`** - real SHA-256, SHA-1, MD5, and HMAC-SHA256 digests plus simple educational text ciphers. Origin: .NET System.Security.Cryptography helpers through hashlib and hmac; djb2, FNV-1a, XOR and Caesar stay educational. Functions: `djb2_hash`, `fnv1a_hash`, `xor_text`, `caesar_text`, `sha256_hex`, `sha1_hex`, `md5_hex`, `hmac_sha256_hex`.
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

