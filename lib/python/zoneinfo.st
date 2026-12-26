// zoneinfo - fixed time-zone offsets and text conversion
// Ported subset of Python's zoneinfo module.

fn known(zone: str) -> bool:
    if zone == "UTC" || zone == "GMT":
        return true
    if zone == "EST" || zone == "EDT" || zone == "CST" || zone == "CDT":
        return true
    if zone == "MST" || zone == "MDT" || zone == "PST" || zone == "PDT":
        return true
    if zone == "CET" || zone == "CEST" || zone == "IST" || zone == "JST":
        return true
    return zone == "AEST"

// offset_minutes gives the offset from UTC in minutes.
fn offset_minutes(zone: str) -> i32:
    if zone == "EST":
        return -300
    if zone == "EDT":
        return -240
    if zone == "CST":
        return -360
    if zone == "CDT":
        return -300
    if zone == "MST":
        return -420
    if zone == "MDT":
        return -360
    if zone == "PST":
        return -480
    if zone == "PDT":
        return -420
    if zone == "CET":
        return 60
    if zone == "CEST":
        return 120
    if zone == "IST":
        return 330
    if zone == "JST":
        return 540
    if zone == "AEST":
        return 600
    return 0

fn pad2(n: i32) -> str:
    if n < 10:
        return "0" + str(n)
    return str(n)

// format_offset turns 330 into "UTC+05:30" and -240 into "UTC-04:00".
fn format_offset(minutes: i32) -> str:
    sign = "+"
    m = minutes
    if m < 0:
        sign = "-"
        m = -m
    return "UTC{sign}{pad2(m / 60)}:{pad2(m % 60)}"

fn clock(hm: i32) -> str:
    v = hm % 1440
    if v < 0:
        v += 1440
    return "{pad2(v / 60)}:{pad2(v % 60)}"

// utc_to_zone converts a UTC clock time (hour, minute) to local time text.
fn utc_to_zone(hour: i32, minute: i32, zone: str) -> str:
    return clock(hour * 60 + minute + offset_minutes(zone))

// zone_to_utc converts a local clock time (hour, minute) to UTC time text.
fn zone_to_utc(hour: i32, minute: i32, zone: str) -> str:
    return clock(hour * 60 + minute - offset_minutes(zone))

fn zone_label(zone: str) -> str:
    if !known(zone):
        return ""
    return zone + " (" + format_offset(offset_minutes(zone)) + ")"

fn is_utc(zone: str) -> bool:
    return zone == "UTC" || zone == "GMT"

fn utc_minutes(hour: i32, minute: i32, zone: str) -> i32:
    v = (hour * 60 + minute - offset_minutes(zone)) % 1440
    if v < 0:
        v += 1440
    return v

fn local_minutes(hour: i32, minute: i32, zone: str) -> i32:
    v = (hour * 60 + minute + offset_minutes(zone)) % 1440
    if v < 0:
        v += 1440
    return v

fn same_offset(a: str, b: str) -> bool:
    return known(a) && known(b) && offset_minutes(a) == offset_minutes(b)

fn is_daylight_zone(zone: str) -> bool:
    return zone == "EDT" || zone == "CDT" || zone == "MDT" || zone == "PDT" || zone == "CEST"
