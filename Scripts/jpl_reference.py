import json
import math
import sys
import urllib.parse
import urllib.request
from datetime import datetime, timedelta, timezone

PLACES = [
    ("Bend", 44.0582, -121.3153),
    ("Fairbanks", 64.8378, -147.7164),
    ("Honolulu", 21.3069, -157.8583),
    ("Longyearbyen", 78.22, 15.63),
    ("New York", 40.7128, -74.006),
    ("Queenstown", -45.0312, 168.6626),
    ("Reykjavik", 64.1466, -21.9426),
    ("Singapore", 1.3521, 103.8198),
    ("Sydney", -33.8688, 151.2093),
    ("Torres del Paine", -50.9423, -73.4068),
]

DAYS = ["2026-01-03", "2026-03-20", "2026-05-09", "2026-06-21",
        "2026-08-12", "2026-09-22", "2026-11-06", "2026-12-21"]

SUN = "10"
MOON = "301"

SUN_RISING = {100: -18.0, 200: -12.0, 201: -12.0, 300: -6.0, 301: -6.0, 302: -6.0,
              400: -4.0, 401: -4.0, 500: -0.833, 501: -0.833, 600: 6.0}

SUN_SETTING = {800: 6.0, 900: -0.833, 901: -0.833, 1000: -4.0, 1001: -4.0, 1100: -6.0,
               1101: -6.0, 1102: -6.0, 1200: -12.0, 1201: -12.0, 1300: -18.0}

SOLAR_NOON = 700

REFRACTION = 0.5667
MOON_HORIZON = -(REFRACTION + 0.2725 * 0.9507)
MOONRISE = 2000
MOON_TRANSIT = 2100
MOONSET = 2200

GALACTIC_CENTER_HORIZON = -REFRACTION
GALACTIC_CENTER_RISE = 2300
GALACTIC_CENTER_TRANSIT = 2400
GALACTIC_CENTER_SET = 2500
GALACTIC_CENTER_RIGHT_ASCENSION = (17 + 45 / 60 + 40 / 3600) * 15
GALACTIC_CENTER_DECLINATION = -(29 + 0 / 60 + 28 / 3600)


def sexagesimal(text):
    text = text.strip()
    sign = -1.0 if text.startswith("-") else 1.0
    parts = text.lstrip("+-").split()
    return sign * (float(parts[0]) + float(parts[1]) / 60 + float(parts[2]) / 3600)


def fetch(body, latitude, longitude, day):
    start = datetime.strptime(day, "%Y-%m-%d")
    stop = start + timedelta(days=1)
    parameters = {
        "format": "text",
        "COMMAND": "'%s'" % body,
        "OBJ_DATA": "'NO'",
        "MAKE_EPHEM": "'YES'",
        "EPHEM_TYPE": "'OBSERVER'",
        "CENTER": "'coord@399'",
        "COORD_TYPE": "'GEODETIC'",
        "SITE_COORD": "'%s,%s,0'" % (longitude, latitude),
        "START_TIME": "'%s 00:00'" % start.strftime("%Y-%m-%d"),
        "STOP_TIME": "'%s 00:00'" % stop.strftime("%Y-%m-%d"),
        "STEP_SIZE": "'1 m'",
        "QUANTITIES": "'4,7,42'",
        "APPARENT": "'AIRLESS'",
        "CSV_FORMAT": "'YES'",
    }
    url = "https://ssd.jpl.nasa.gov/api/horizons.api?" + urllib.parse.urlencode(parameters)
    with urllib.request.urlopen(url, timeout=120) as response:
        text = response.read().decode()

    samples = []
    inside = False
    for line in text.splitlines():
        if line.startswith("$$SOE"):
            inside = True
        elif line.startswith("$$EOE"):
            inside = False
        elif inside:
            fields = line.split(",")
            moment = datetime.strptime(fields[0].strip(), "%Y-%b-%d %H:%M").replace(tzinfo=timezone.utc)
            samples.append({
                "time": moment.timestamp(),
                "azimuth": float(fields[3]),
                "altitude": float(fields[4]),
                "hour_angle": sexagesimal(fields[6]) * 15,
                "sidereal_time": sexagesimal(fields[5]) * 15,
            })
    if len(samples) != 1441:
        raise SystemExit("Horizons returned %d rows for %s on %s" % (len(samples), body, day))
    return samples


def wrapped(angle):
    angle = math.fmod(angle, 360)
    if angle > 180:
        angle -= 360
    elif angle <= -180:
        angle += 360
    return angle


def precessed(right_ascension, declination, timestamp):
    centuries = (timestamp - 946728000) / (36525 * 86400)
    zeta = math.radians((2306.2181 * centuries + 0.30188 * centuries ** 2 + 0.017998 * centuries ** 3) / 3600)
    zed = math.radians((2306.2181 * centuries + 1.09468 * centuries ** 2 + 0.018203 * centuries ** 3) / 3600)
    theta = math.radians((2004.3109 * centuries - 0.42665 * centuries ** 2 - 0.041833 * centuries ** 3) / 3600)
    alpha = math.radians(right_ascension)
    delta = math.radians(declination)
    first = math.cos(delta) * math.sin(alpha + zeta)
    second = math.cos(theta) * math.cos(delta) * math.cos(alpha + zeta) - math.sin(theta) * math.sin(delta)
    third = math.sin(theta) * math.cos(delta) * math.cos(alpha + zeta) + math.cos(theta) * math.sin(delta)
    return math.degrees(math.atan2(first, second) + zed) % 360, math.degrees(math.asin(third))


def galactic_center(latitude, samples):
    middle = samples[len(samples) // 2]["time"]
    right_ascension, declination = precessed(GALACTIC_CENTER_RIGHT_ASCENSION, GALACTIC_CENTER_DECLINATION, middle)
    phi = math.radians(latitude)
    delta = math.radians(declination)
    converted = []
    for sample in samples:
        hour_angle = wrapped(sample["sidereal_time"] - right_ascension)
        angle = math.radians(hour_angle)
        sine = math.sin(phi) * math.sin(delta) + math.cos(phi) * math.cos(delta) * math.cos(angle)
        azimuth = math.degrees(math.atan2(math.sin(angle), math.cos(angle) * math.sin(phi) - math.tan(delta) * math.cos(phi))) + 180
        converted.append({"time": sample["time"], "azimuth": azimuth % 360,
                          "altitude": math.degrees(math.asin(sine)), "hour_angle": hour_angle})
    return converted


def between(first, second, fraction):
    return first + (second - first) * fraction


def events(samples, rising, setting, transit, transit_minimum):
    crossings = []
    for index in range(1, len(samples)):
        before = samples[index - 1]
        after = samples[index]

        table = rising if after["altitude"] > before["altitude"] else setting
        for kind, altitude in table.items():
            if (before["altitude"] - altitude) * (after["altitude"] - altitude) < 0:
                fraction = (altitude - before["altitude"]) / (after["altitude"] - before["altitude"])
                crossings.append((kind, between(before["time"], after["time"], fraction)))

        if before["hour_angle"] < 0 <= after["hour_angle"] and after["hour_angle"] - before["hour_angle"] < 180:
            fraction = -before["hour_angle"] / (after["hour_angle"] - before["hour_angle"])
            altitude = between(before["altitude"], after["altitude"], fraction)
            if transit_minimum is None or altitude >= transit_minimum:
                crossings.append((transit, between(before["time"], after["time"], fraction)))

    found = []
    for kind, timestamp in crossings:
        nearest = samples[int((round(timestamp) - samples[0]["time"] + 30) // 60)]
        found.append((kind, timestamp, nearest["azimuth"], nearest["altitude"]))
    return found


def main():
    reference = []
    for name, latitude, longitude in PLACES:
        for day in DAYS:
            sun = fetch(SUN, latitude, longitude, day)
            moon = fetch(MOON, latitude, longitude, day)
            found = events(sun, SUN_RISING, SUN_SETTING, SOLAR_NOON, None)
            found += events(moon, {MOONRISE: MOON_HORIZON}, {MOONSET: MOON_HORIZON}, MOON_TRANSIT, None)
            found += events(galactic_center(latitude, sun),
                            {GALACTIC_CENTER_RISE: GALACTIC_CENTER_HORIZON},
                            {GALACTIC_CENTER_SET: GALACTIC_CENTER_HORIZON},
                            GALACTIC_CENTER_TRANSIT, GALACTIC_CENTER_HORIZON)
            for kind, timestamp, azimuth, altitude in found:
                moment = datetime.fromtimestamp(round(timestamp), tz=timezone.utc)
                reference.append({
                    "place": name,
                    "latitude": latitude,
                    "longitude": longitude,
                    "kind": kind,
                    "date": moment.strftime("%Y-%m-%dT%H:%M:%SZ"),
                    "azimuth": round(azimuth, 6),
                    "altitude": round(altitude, 6),
                })
            print(name, day, len(found), flush=True)
    reference.sort(key=lambda entry: (entry["place"], entry["date"], entry["kind"]))
    with open(sys.argv[1], "w") as output:
        json.dump(reference, output, indent=2)
        output.write("\n")
    print(len(reference), "events")


main()
