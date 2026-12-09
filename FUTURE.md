# Future work

Suggestions for SunKit after 4.1.0, written 2026-12-09. None is urgent. They are in the order I would take them.

## Tests and CI

1. **Run CI on pull requests.** `push-main.yaml` runs only after a push to `main`, so a break is found after it lands. Add a `pull_request` trigger.

## Accuracy

2. **Observer elevation.** Every call assumes sea level. From a ridge or summit the horizon is lower, so sunrise is earlier and sunset later, by a few minutes at 2,000 meters. This is the largest remaining real-world error. It would be an optional elevation parameter.
3. **The Earth's flattening in the Moon's parallax.** The correction treats the Earth as a sphere, which leaves about 0.016° against JPL.
4. **The Moon's actual size in the rise threshold.** It uses an average, worth under 10 seconds.

## API, for a 5.0

5. **`azimuthAngleInDegrees` and `altitudeInDegrees`.** The names are uneven. They are stored properties on `Codable` types, so renaming them changes the encoded form. `azimuth` and `altitude` are the clean names already.
6. **`MagicHour.from(altitude:)` and `SolarState.from(altitude:)`.** Initializers would be more conventional.
7. **Make `previousEvent` public** if a client needs the last sunset or similar. It exists internally.
8. **A changelog.** A `CHANGELOG.md` or GitHub release notes would keep the README's migration table from growing with each release.

## Upstream

9. **Report the 0h UT event loss to SwiftAA.** SunKit no longer uses that routine, but other SwiftAA users lose a rise, transit or set when it crosses 0h UT. New York has no sunset on August 10.

## Not planned

- **Performance.** A day of nine kinds takes about 0.4 ms. Sharing the ephemeris across kinds is not worth the complexity.
- **Returning JPL's exact minute every time.** 1,998 of 2,041 reference events are already within the rounding. The rest would need JPL's own ephemeris data.

## Done since the first list

- `getEvents` and `current` renamed to `events(of:in:coordinates:)` and `status(at:coordinates:)` in 4.1.0.
- Sun, Moon and galactic center event times checked against JPL Horizons.
- The one-day fixture and its generator retired. The tests that used it calculate the same 249 places live.
