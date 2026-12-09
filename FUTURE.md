# Future work

Suggestions for SunKit after 4.1.0, written 2026-12-09. None is urgent. They are in the order I would take them.

## Tests and CI

1. **Run CI on pull requests.** `push-main.yaml` runs only after a push to `main`, so a break is found after it lands. Add a `pull_request` trigger.
2. **Check Moon and galactic center event times against JPL.** Sun event times and the Moon's position are pinned to JPL Horizons. Moonrise, moonset, the Moon's transit and the galactic center events are still checked only against SunKit itself. `Scripts/sun_reference.py` would extend to them with small changes.
3. **Retire the one-day fixture.** `testSolunarData.json` holds 249 places on 2025-03-28 and only proves SunKit agrees with its past self. Each behavior change rewrites it. The JPL reference and the year-long property tests cover what it was for.
4. **Let the Regenerate Test Data scheme run only the generator.** It runs the whole suite today, because the test selections tried in the scheme file ran nothing. Xcode's Edit Scheme may write a selection that works. This goes away if item 3 is done.

## Accuracy

5. **Observer elevation.** Every call assumes sea level. From a ridge or summit the horizon is lower, so sunrise is earlier and sunset later, by a few minutes at 2,000 meters. This is the largest remaining real-world error. It would be an optional elevation parameter.
6. **The Earth's flattening in the Moon's parallax.** The correction treats the Earth as a sphere, which leaves about 0.016° against JPL.
7. **The Moon's actual size in the rise threshold.** It uses an average, worth under 10 seconds.

## API, for a 5.0

8. **`azimuthAngleInDegrees` and `altitudeInDegrees`.** The names are uneven. They are stored properties on `Codable` types, so renaming them changes the encoded form. `azimuth` and `altitude` are the clean names already.
9. **`MagicHour.from(altitude:)` and `SolarState.from(altitude:)`.** Initializers would be more conventional.
10. **Make `previousEvent` public** if a client needs the last sunset or similar. It exists internally.
11. **A changelog.** A `CHANGELOG.md` or GitHub release notes would keep the README's migration table from growing with each release.

## Upstream

12. **Report the 0h UT event loss to SwiftAA.** SunKit no longer uses that routine, but other SwiftAA users lose a rise, transit or set when it crosses 0h UT. New York has no sunset on August 10.

## Not planned

- **Performance.** A day of nine kinds takes about 0.4 ms. Sharing the ephemeris across kinds is not worth the complexity.
- **Returning JPL's exact minute every time.** 223 of 226 Sun events already match. The rest would need JPL's own ephemeris data.

## Done since the first list

- `getEvents` and `current` renamed to `events(of:in:coordinates:)` and `status(at:coordinates:)` in 4.1.0.
- Sun event times checked against JPL Horizons.
