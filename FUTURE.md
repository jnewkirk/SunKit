# Future work

Suggestions for SunKit after 4.1.0, updated 2026-12-09 after Scout Kit moved to 4.1.0. None is urgent. They are in the order I would take them.

## From Scout Kit's use of 4.1.0

These are rules the app had to add on top of SunKit. Each one is a candidate to move into the package.

1. **Nights through polar night.** `nights` returns one night lasting weeks. Scout Kit cuts a night of a day or longer at each solar noon, so every window is about 24 hours and holds one stretch of astronomical darkness. SunKit could offer this directly, for example as an option on `nights`.
2. **A longest duration for `intervals`.** At high latitudes an opening can pair with a closing weeks later: daylight at Longyearbyen runs 85 days from May 10. Scout Kit filters intervals of a day or longer in three places. A `shorterThan:` parameter would replace all three.
3. **The time a body spends above an altitude.** Scout Kit builds "the galactic core above 10°" from the first rising and last setting `crossings`. An `intervals(of:above:in:coordinates:)` would return it directly.
4. **Moonless darkness.** Scout Kit finds the longest stretch of astronomical darkness with the Moon down from the Moon's rise and set events. It is a common question for night photography and could be one call.

## Tests and CI

5. **Run CI on pull requests.** `push-main.yaml` runs only after a push to `main`, so a break is found after it lands. Add a `pull_request` trigger.

## Accuracy

6. **Observer elevation.** Every call assumes sea level. From a ridge or summit the horizon is lower, so sunrise is earlier and sunset later, by a few minutes at 2,000 meters. This is the largest remaining real-world error. It would be an optional elevation parameter.
7. **The Earth's flattening in the Moon's parallax.** The correction treats the Earth as a sphere, which leaves about 0.016° against JPL.
8. **The Moon's actual size in the rise threshold.** It uses an average, worth under 10 seconds.

## API, for a 5.0

9. **`azimuthAngleInDegrees` and `altitudeInDegrees`.** The names are uneven. They are stored properties on `Codable` types, so renaming them changes the encoded form. `azimuth` and `altitude` are the clean names already.
10. **`MagicHour.from(altitude:)` and `SolarState.from(altitude:)`.** Initializers would be more conventional.
11. **A `SolunarEvent` initializer that takes a position.** A client's tests cannot build an event with a chosen altitude, because the only initializer calculates it. Scout Kit dropped an associated value to work around this.
12. **Make `previousEvent` public** if a client needs the last sunset or similar. It exists internally. Scout Kit did not need it.
13. **A changelog.** A `CHANGELOG.md` or GitHub release notes would keep the README's migration table from growing with each release.

## Upstream

14. **Report the 0h UT event loss to SwiftAA.** SunKit no longer uses that routine, but other SwiftAA users lose a rise, transit or set when it crosses 0h UT. New York has no sunset on August 10.

## Worth knowing, not a defect

- **`visibility` on the edge days.** On the first day of polar night, and the day of the first sunset after the midnight sun, the Sun still crosses the horizon, so `visibility` returns `crossesHorizon`. To ask "is this polar night", look at the length of the next night.
- **A light window can have an end and no start.** At Longyearbyen in April the Sun rises and golden hour ends, but the Sun never drops low enough overnight for golden hour to start. `intervals` rightly returns nothing; use `nextEvent` for the end.

## Not planned

- **Performance.** A day of nine kinds takes about 0.4 ms. Sharing the ephemeris across kinds is not worth the complexity.
- **Returning JPL's exact minute every time.** 1,998 of 2,041 reference events are already within the rounding. The rest would need JPL's own ephemeris data.

## Done since the first list

- `getEvents` and `current` renamed to `events(of:in:coordinates:)` and `status(at:coordinates:)` in 4.1.0.
- Sun, Moon and galactic center event times and positions checked against JPL Horizons at ten places.
- The one-day fixture and its generator retired. The tests that used it calculate the same 249 places live.
- Scout Kit moved from 3.0.1 to 4.1.0 and uses the new API throughout.
