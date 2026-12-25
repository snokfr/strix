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
