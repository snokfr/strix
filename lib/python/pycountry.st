// pycountry - ISO country names, codes and capitals for common countries
// Ported subset of Python's pycountry library.

fn country_name(code: str) -> str:
    c = upper(trim(code))
    if c == "US":
        return "United States"
    if c == "GB":
        return "United Kingdom"
    if c == "CA":
        return "Canada"
    if c == "FR":
        return "France"
    if c == "DE":
        return "Germany"
    if c == "IT":
        return "Italy"
    if c == "ES":
        return "Spain"
    if c == "JP":
        return "Japan"
    if c == "CN":
        return "China"
    if c == "IN":
        return "India"
    if c == "BR":
        return "Brazil"
    if c == "MX":
        return "Mexico"
    if c == "AU":
        return "Australia"
    if c == "NZ":
        return "New Zealand"
    if c == "ZA":
        return "South Africa"
    if c == "EG":
        return "Egypt"
    if c == "RU":
        return "Russia"
    if c == "TR":
        return "Turkey"
    if c == "SA":
        return "Saudi Arabia"
    if c == "SG":
        return "Singapore"
    return ""

fn alpha3(code: str) -> str:
    c = upper(trim(code))
    if c == "US":
        return "USA"
    if c == "GB":
        return "GBR"
    if c == "CA":
        return "CAN"
    if c == "FR":
        return "FRA"
    if c == "DE":
        return "DEU"
    if c == "IT":
        return "ITA"
    if c == "ES":
        return "ESP"
    if c == "JP":
        return "JPN"
    if c == "CN":
        return "CHN"
    if c == "IN":
        return "IND"
    if c == "BR":
        return "BRA"
    if c == "MX":
        return "MEX"
    if c == "AU":
        return "AUS"
    if c == "NZ":
        return "NZL"
    if c == "ZA":
        return "ZAF"
    if c == "EG":
        return "EGY"
    if c == "RU":
        return "RUS"
    if c == "TR":
        return "TUR"
    if c == "SA":
        return "SAU"
    if c == "SG":
        return "SGP"
    return ""

fn capital(code: str) -> str:
    c = upper(trim(code))
    if c == "US":
        return "Washington, D.C."
    if c == "GB":
        return "London"
    if c == "CA":
        return "Ottawa"
    if c == "FR":
        return "Paris"
    if c == "DE":
        return "Berlin"
    if c == "IT":
        return "Rome"
    if c == "ES":
        return "Madrid"
    if c == "JP":
        return "Tokyo"
    if c == "CN":
        return "Beijing"
    if c == "IN":
        return "New Delhi"
    if c == "BR":
        return "Brasilia"
    if c == "MX":
        return "Mexico City"
    if c == "AU":
        return "Canberra"
    if c == "NZ":
        return "Wellington"
    if c == "ZA":
        return "Pretoria"
    if c == "EG":
        return "Cairo"
    if c == "RU":
        return "Moscow"
    if c == "TR":
        return "Ankara"
    if c == "SA":
        return "Riyadh"
    if c == "SG":
        return "Singapore"
    return ""

fn is_country(code: str) -> bool:
    return country_name(code) != ""

fn numeric(code: str) -> i32:
    c = upper(trim(code))
    if c == "US":
        return 840
    if c == "GB":
        return 826
    if c == "CA":
        return 124
    if c == "FR":
        return 250
    if c == "DE":
        return 276
    if c == "IT":
        return 380
    if c == "ES":
        return 724
    if c == "JP":
        return 392
    if c == "CN":
        return 156
    if c == "IN":
        return 356
    if c == "BR":
        return 76
    if c == "MX":
        return 484
    if c == "AU":
        return 36
    if c == "NZ":
        return 554
    if c == "ZA":
        return 710
    if c == "EG":
        return 818
    if c == "RU":
        return 643
    if c == "TR":
        return 792
    if c == "SA":
        return 682
    if c == "SG":
        return 702
    return 0

fn _pc_codes() -> str:
    return "US,GB,CA,FR,DE,IT,ES,JP,CN,IN,BR,MX,AU,NZ,ZA,EG,RU,TR,SA,SG"

fn code_by_name(name: str) -> str:
    target = lower(trim(name))
    codes = _pc_codes()
    n = split_count(codes, ",")
    for i in 0..n:
        code = split_get(codes, ",", i)
        if lower(country_name(code)) == target:
            return code
    return ""

fn code_by_alpha3(a3: str) -> str:
    target = upper(trim(a3))
    codes = _pc_codes()
    n = split_count(codes, ",")
    for i in 0..n:
        code = split_get(codes, ",", i)
        if alpha3(code) == target:
            return code
    return ""

fn continent(code: str) -> str:
    c = upper(trim(code))
    if c == "US" || c == "CA" || c == "MX":
        return "North America"
    if c == "BR":
        return "South America"
    if c == "GB" || c == "FR" || c == "DE" || c == "IT" || c == "ES" || c == "RU":
        return "Europe"
    if c == "JP" || c == "CN" || c == "IN" || c == "SG" || c == "SA" || c == "TR":
        return "Asia"
    if c == "AU" || c == "NZ":
        return "Oceania"
    if c == "ZA" || c == "EG":
        return "Africa"
    return ""

fn currency(code: str) -> str:
    c = upper(trim(code))
    if c == "US":
        return "USD"
    if c == "GB":
        return "GBP"
    if c == "CA":
        return "CAD"
    if c == "FR" || c == "DE" || c == "IT" || c == "ES":
        return "EUR"
    if c == "JP":
        return "JPY"
    if c == "CN":
        return "CNY"
    if c == "IN":
        return "INR"
    if c == "BR":
        return "BRL"
    if c == "MX":
        return "MXN"
    if c == "AU":
        return "AUD"
    if c == "NZ":
        return "NZD"
    if c == "ZA":
        return "ZAR"
    if c == "EG":
        return "EGP"
    if c == "RU":
        return "RUB"
    if c == "TR":
        return "TRY"
    if c == "SA":
        return "SAR"
    if c == "SG":
        return "SGD"
    return ""

fn calling_code(code: str) -> str:
    c = upper(trim(code))
    if c == "US" || c == "CA":
        return "+1"
    if c == "GB":
        return "+44"
    if c == "FR":
        return "+33"
    if c == "DE":
        return "+49"
    if c == "IT":
        return "+39"
    if c == "ES":
        return "+34"
    if c == "JP":
        return "+81"
    if c == "CN":
        return "+86"
    if c == "IN":
        return "+91"
    if c == "BR":
        return "+55"
    if c == "MX":
        return "+52"
    if c == "AU":
        return "+61"
    if c == "NZ":
        return "+64"
    if c == "ZA":
        return "+27"
    if c == "EG":
        return "+20"
    if c == "RU":
        return "+7"
    if c == "TR":
        return "+90"
    if c == "SA":
        return "+966"
    if c == "SG":
        return "+65"
    return ""

fn country_count() -> i32:
    return 20

fn all_codes() -> str:
    return _pc_codes()
