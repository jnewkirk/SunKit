import json
import math
import sys
import urllib.parse
import urllib.request
from datetime import datetime, timedelta, timezone

PLACES = [
    ("Bend", 44.0582, -121.3153),
    ("Longyearbyen", 78.22, 15.63),
    ("Sydney", -33.8688, 151.2093),
]

DAYS = ["2026-03-20", "2026-06-21", "2026-09-22", "2026-12-21"]

RISING = {100: -18.0, 200: -12.0, 201: -12.0, 300: -6.0, 301: -6.0, 302: -6.0,
          400: -4.0, 401: -4.0, 500: -0.833, 501: -0.833, 600: 6.0}

SETTING = {800: 6.0, 900: -0.833, 901: -0.833, 1000: -4.0, 1001: -4.0, 1100: -6.0,
           1101: -6.0, 1102: -6.0, 1200: -12.0, 1201: -12.0, 1300: -18.0}

SOLAR_NOON = 700


def fetch(latitude, longitude, day):
    start = datetime.strptime(day, "%Y-%m-%d")
    stop = start + timedelta(days=1)
    parameters = {
        "format": "text",
        "COMMAND": "'10'",
        "OBJ_DATA": "'NO'",
        "MAKE_EPHEM": "'YES'",
        "EPHEM_TYPE": "'OBSERVER'",
        "CENTER": "'coord@399'",
        "COORD_TYPE": "'GEODETIC'",
        "SITE_COORD": "'%s,%s,0'" % (longitude, latitude),
        "START_TIME": "'%s 00:00'" % start.strftime("%Y-%m-%d"),
        "STOP_TIME": "'%s 00:00'" % stop.strftime("%Y-%m-%d"),
        "STEP_SIZE": "'1 m'",
        "QUANTITIES": "'4'",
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
            samples.append((moment, float(fields[3]), float(fields[4])))
    return samples


def between(first, second, fraction):
    return first + (second - first) * fraction


def events(latitude, samples):
    found = []
    for index in range(1, len(samples)):
        before, azimuth_before, altitude_before = samples[index - 1]
        after, azimuth_after, altitude_after = samples[index]

        table = RISING if altitude_after > altitude_before else SETTING
        for kind, altitude in table.items():
            if (altitude_before - altitude) * (altitude_after - altitude) < 0:
                fraction = (altitude - altitude_before) / (altitude_after - altitude_before)
                found.append((kind, between(before.timestamp(), after.timestamp(), fraction)))

        sine_before = math.sin(math.radians(azimuth_before))
        sine_after = math.sin(math.radians(azimuth_after))
        cosine = math.cos(math.radians(azimuth_before))
        upper = cosine < 0 if latitude > 0 else cosine > 0
        if sine_before * sine_after < 0 and upper:
            fraction = sine_before / (sine_before - sine_after)
            found.append((SOLAR_NOON, between(before.timestamp(), after.timestamp(), fraction)))
    return found


def main():
    reference = []
    for name, latitude, longitude in PLACES:
        for day in DAYS:
            for kind, timestamp in events(latitude, fetch(latitude, longitude, day)):
                moment = datetime.fromtimestamp(round(timestamp), tz=timezone.utc)
                reference.append({
                    "place": name,
                    "latitude": latitude,
                    "longitude": longitude,
                    "kind": kind,
                    "date": moment.strftime("%Y-%m-%dT%H:%M:%SZ"),
                })
    reference.sort(key=lambda entry: (entry["place"], entry["date"], entry["kind"]))
    with open(sys.argv[1], "w") as output:
        json.dump(reference, output, indent=2)
        output.write("\n")
    print(len(reference), "events")


main()
