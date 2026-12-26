// periodictable - names, symbols and masses for common chemical elements
// Ported subset of Python's periodictable library.

fn symbol(z: i32) -> str:
    if z == 1:
        return "H"
    if z == 2:
        return "He"
    if z == 3:
        return "Li"
    if z == 6:
        return "C"
    if z == 7:
        return "N"
    if z == 8:
        return "O"
    if z == 10:
        return "Ne"
    if z == 11:
        return "Na"
    if z == 12:
        return "Mg"
    if z == 13:
        return "Al"
    if z == 14:
        return "Si"
    if z == 15:
        return "P"
    if z == 16:
        return "S"
    if z == 17:
        return "Cl"
    if z == 18:
        return "Ar"
    if z == 19:
        return "K"
    if z == 20:
        return "Ca"
    if z == 26:
        return "Fe"
    if z == 29:
        return "Cu"
    if z == 30:
        return "Zn"
    if z == 47:
        return "Ag"
    if z == 79:
        return "Au"
    if z == 80:
        return "Hg"
    if z == 82:
        return "Pb"
    return "?"

fn name(z: i32) -> str:
    if z == 1:
        return "Hydrogen"
    if z == 2:
        return "Helium"
    if z == 3:
        return "Lithium"
    if z == 6:
        return "Carbon"
    if z == 7:
        return "Nitrogen"
    if z == 8:
        return "Oxygen"
    if z == 10:
        return "Neon"
    if z == 11:
        return "Sodium"
    if z == 12:
        return "Magnesium"
    if z == 13:
        return "Aluminum"
    if z == 14:
        return "Silicon"
    if z == 15:
        return "Phosphorus"
    if z == 16:
        return "Sulfur"
    if z == 17:
        return "Chlorine"
    if z == 18:
        return "Argon"
    if z == 19:
        return "Potassium"
    if z == 20:
        return "Calcium"
    if z == 26:
        return "Iron"
    if z == 29:
        return "Copper"
    if z == 30:
        return "Zinc"
    if z == 47:
        return "Silver"
    if z == 79:
        return "Gold"
    if z == 80:
        return "Mercury"
    if z == 82:
        return "Lead"
    return "Unknown"

fn atomic_mass(z: i32) -> f64:
    if z == 1:
        return 1.008
    if z == 2:
        return 4.0026
    if z == 3:
        return 6.94
    if z == 6:
        return 12.011
    if z == 7:
        return 14.007
    if z == 8:
        return 15.999
    if z == 10:
        return 20.180
    if z == 11:
        return 22.990
    if z == 12:
        return 24.305
    if z == 13:
        return 26.982
    if z == 14:
        return 28.085
    if z == 15:
        return 30.974
    if z == 16:
        return 32.06
    if z == 17:
        return 35.45
    if z == 18:
        return 39.948
    if z == 19:
        return 39.098
    if z == 20:
        return 40.078
    if z == 26:
        return 55.845
    if z == 29:
        return 63.546
    if z == 30:
        return 65.38
    if z == 47:
        return 107.87
    if z == 79:
        return 196.97
    if z == 80:
        return 200.59
    if z == 82:
        return 207.2
    return 0.0

fn atomic_number(sym: str) -> i32:
    s = lower(trim(sym))
    if s == "h":
        return 1
    if s == "he":
        return 2
    if s == "li":
        return 3
    if s == "c":
        return 6
    if s == "n":
        return 7
    if s == "o":
        return 8
    if s == "ne":
        return 10
    if s == "na":
        return 11
    if s == "mg":
        return 12
    if s == "al":
        return 13
    if s == "si":
        return 14
    if s == "p":
        return 15
    if s == "s":
        return 16
    if s == "cl":
        return 17
    if s == "ar":
        return 18
    if s == "k":
        return 19
    if s == "ca":
        return 20
    if s == "fe":
        return 26
    if s == "cu":
        return 29
    if s == "zn":
        return 30
    if s == "ag":
        return 47
    if s == "au":
        return 79
    if s == "hg":
        return 80
    if s == "pb":
        return 82
    return 0

fn neutrons(z: i32) -> i32:
    // Most common isotope: mass number nearest to the atomic mass.
    if z == 1:
        return 0
    if z == 2:
        return 2
    if z == 3:
        return 4
    if z == 6:
        return 6
    if z == 7:
        return 7
    if z == 8:
        return 8
    if z == 10:
        return 10
    if z == 11:
        return 12
    if z == 12:
        return 12
    if z == 13:
        return 14
    if z == 14:
        return 14
    if z == 15:
        return 16
    if z == 16:
        return 16
    if z == 17:
        return 18
    if z == 18:
        return 22
    if z == 19:
        return 20
    if z == 20:
        return 20
    if z == 26:
        return 30
    if z == 29:
        return 35
    if z == 30:
        return 34
    if z == 47:
        return 60
    if z == 79:
        return 118
    if z == 80:
        return 122
    if z == 82:
        return 126
    return 0

fn is_known(z: i32) -> bool:
    return symbol(z) != "?"

fn symbol_valid(sym: str) -> bool:
    return atomic_number(sym) > 0

fn is_metal(z: i32) -> bool:
    if z == 3 || z == 11 || z == 12 || z == 13:
        return true
    if z == 19 || z == 20 || z == 26 || z == 29 || z == 30:
        return true
    return z == 47 || z == 79 || z == 80 || z == 82

fn mass_number(z: i32) -> i32:
    if symbol(z) == "?":
        return 0
    return z + neutrons(z)

fn neutron_ratio(z: i32) -> f64:
    if z <= 0 || symbol(z) == "?":
        return 0.0
    return f64(neutrons(z)) / f64(z)
