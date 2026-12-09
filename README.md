# SunKit

SunKit is a Swift package for Sun, Moon and galactic center events: rise, set and transit times, twilight, blue hour and golden hour, Moon phases, and positions in the sky. It is built on [SwiftAA](https://github.com/onekiloparsec/SwiftAA).

[![](https://img.shields.io/endpoint.svg?url=https://actions-badge.atrox.dev/jnewkirk/SunKit/badge%3Fref%3Dmain&amp;label=build)](https://actions-badge.atrox.dev/jnewkirk/SunKit/goto?ref=main)

![MIT License](https://img.shields.io/badge/License-MIT-green.svg)

![Swift 6.0](https://img.shields.io/badge/Swift-6.0-orange?logo=swift)

![GitHub tag (latest SemVer)](https://img.shields.io/github/v/tag/jnewkirk/SunKit?label=Version)

![Platforms: iOS | macOS](https://img.shields.io/badge/platforms-iOS%20|%20macOS-blue?logo=apple)

![SPM Compatible](https://img.shields.io/badge/SPM-Compatible-orange?logo=swift)

## Installation

```swift
.package(url: "https://github.com/jnewkirk/SunKit", from: "4.1.0")
```

SunKit needs iOS 17 or macOS 12.

## Usage

```swift
import CoreLocation
import SunKit

let bend = CLLocationCoordinate2D(latitude: 44.0582, longitude: -121.3153)
let day = DateInterval(start: startOfDay, duration: 86400)

let events = Solunar.events(of: [.sunrise, .sunset, .moonrise], in: day, coordinates: bend)
let sunrise = Solunar.nextEvent(of: [.sunrise], from: .now, coordinates: bend)
let nights = Solunar.nights(from: .now, coordinates: bend, count: 3)
let moon = Solunar.position(of: .moon, at: .now, coordinates: bend)
let phase = LunarPhase.current(at: .now, on: day)
```

| Call | Returns |
| --- | --- |
| `Solunar.events(of:in:coordinates:)` | Every event of the given kinds in an interval, in order |
| `Solunar.nextEvent(of:from:coordinates:within:)` | The first event of any of the given kinds at or after a date |
| `Solunar.nights(from:coordinates:count:within:)` | Sunset to the next sunrise |
| `Solunar.darkness(from:coordinates:count:within:)` | Astronomical dusk to astronomical dawn |
| `Solunar.intervals(opening:closing:in:coordinates:)` | Any opening kind paired with the closing kind that follows it, such as blue hour or golden hour |
| `Solunar.crossings(of:altitude:in:coordinates:)` | When a body crosses an altitude, rising or setting |
| `Solunar.position(of:at:coordinates:)` | A body's azimuth and altitude |
| `Solunar.visibility(of:on:coordinates:)` | Whether a body crosses the horizon in a day, stays up or stays down |
| `Solunar.status(at:coordinates:)` | The Sun's and Moon's positions and states at a moment |
| `LunarPhase.current(at:on:)` | The Moon's phase for a day |

A body is `.sun`, `.moon` or `.galacticCenter`.

## Rules

### Times

- Every time is rounded to the minute.
- An event belongs to an interval when `start <= time < end`. Intervals that meet end to start return each event once.
- A search with a `within` bound looks that many days ahead, 400 by default, and returns `nil` or fewer results when nothing is found.

### Intervals

- `nights`, `darkness` and `intervals` return whole intervals. One already in progress at the date is included with its real start; one that ends at the date is not.
- An opening is paired with a closing only when no other opening comes between them. At high latitudes in summer the Sun can reach the start of blue hour without reaching its end; that dusk is left out.
- A polar night is one long night.

### Altitudes

- Azimuth is measured in degrees clockwise from north.
- Altitudes are for an observer on the ground, without refraction. The Moon's altitude includes parallax.
- Rise and set happen when the upper edge of the Sun or Moon is on the horizon, with standard refraction: an altitude of -0.833° for the Sun and -0.826° for the Moon. The galactic center uses -0.567°.
- `SolunarEventKind.definingAltitude` gives the altitude for each kind that has one.
- The altitude of a transit event is the body's highest altitude for that pass.

### Moon phase

- A day is New Moon, First Quarter, Full Moon or Last Quarter when the phase's exact moment falls in that day.
- Any other day is named by the next of those four: Waxing Crescent before First Quarter, Waxing Gibbous before Full Moon, Waning Gibbous before Last Quarter, Waning Crescent before New Moon.
- The caller supplies the day as a `DateInterval`, so the same moment can be a different phase day in different time zones.

## Moving from 3.x to 4.1

| 3.x | 4.1 |
| --- | --- |
| `Solunar.getEvents(interval:coordinates:events:)` | `Solunar.events(of:in:coordinates:)` |
| `Solunar.current(date:coordinates:)` | `Solunar.status(at:coordinates:)` |
| `Solunar.nextSunrise(date:coordinates:)` | `Solunar.nextEvent(of: [.sunrise], from:coordinates:)`, which returns an optional |
| `Solunar.nextSunset(date:coordinates:)` | `Solunar.nextEvent(of: [.sunset], from:coordinates:)`, which returns an optional |
| `SolunarEvent(date, kind, coordinates)` | `SolunarEvent(date:kind:coordinates:)` |
| `LunarState` | `HorizonState` |
| `.moonApex`, `.galacticCenterApex` | `.moonTransit`, `.galacticCenterTransit` |
| `SolunarEventKind.lunarEvents` with six kinds | `lunarEvents` with the three Moon kinds, and `galacticEvents` |
| `SolunarStatus.moonPhase` | `LunarPhase.current(at:on:)` |
| `LunarPhase.rawValue` for display | `LunarPhase.name` |
| `SolarState.blueHourDawn`, `blueHourDusk`, `goldenHourDawn`, `goldenHourDusk` | Removed; they were never returned. Use `MagicHour` |

Other changes since 3.x:

- Moon altitudes are up to 1° lower, most near the horizon, because they now include parallax.
- Some moonrise and moonset times move by one minute.
- `SolunarEventKind.moonrise.definingAltitude` is -0.826°, not 0.125°.
- The raw values of `SolunarEventKind` are unchanged, so stored kinds still decode. The raw values of `LunarPhase` changed from display text to the case names, so stored phases do not.

## Accuracy

The tests compare SunKit with [JPL Horizons](https://ssd.jpl.nasa.gov/horizons/) at ten places on eight days of 2026. The places are Bend, Fairbanks, Honolulu, New York, Longyearbyen, Reykjavik, Singapore, Sydney, Queenstown and Torres del Paine:

- All 2,041 Sun, Moon and galactic center events are within 48 seconds of the reference time, and 1,998 are within 30 seconds, which is the rounding to the minute.
- Sun and Moon times come from JPL's positions. Galactic center times come from JPL's sidereal time and the point's fixed coordinates.
- At each of those events the body's altitude is within 0.013° of the reference, and its azimuth within 0.014° measured across the sky.

`Scripts/jpl_reference.py` regenerates the reference file. The Regenerate JPL Reference scheme runs it from Xcode.

## Dependencies

### SwiftAA

- Provides the underlying astronomical algorithms.
- License: [MIT](https://github.com/onekiloparsec/SwiftAA/blob/master/LICENSE)
- Repo: https://github.com/onekiloparsec/SwiftAA
