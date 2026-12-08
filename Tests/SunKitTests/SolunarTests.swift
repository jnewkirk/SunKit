import Foundation
import CoreLocation
import Testing
@testable import SunKit

struct SolunarTests {
    struct MagicHour {
        var testData: [TestSolunarData] = []

        internal init() {
            testData = TestSolunarData.load()
        }

        @Test
        func goldenHourDawn() throws {
            for testLocation in testData {
                let start = testLocation.events.first(.goldenHourDawnStart)
                let end = testLocation.events.first(.goldenHourDawnEnd)
                if let start, let end {
                    let solunarStatus = Solunar.current(
                        date: start.date.midpoint(end.date),
                        coordinates: testLocation.locationDescriptor.coordinate
                    )
                    #expect (solunarStatus.magicHour == .goldenHour)
                } else {
                    Issue.record("\(testLocation.locationDescriptor.name), \(start), \(end)")
                }
            }
        }

        @Test
        func goldenHourDusk() throws {
            for testLocation in testData {
                if let start = testLocation.events.first(.goldenHourDuskStart), let end = testLocation.events.first(.goldenHourDuskEnd) {
                    let solunarStatus = Solunar.current(
                        date: start.date.midpoint(end.date),
                        coordinates: testLocation.locationDescriptor.coordinate
                    )
                    #expect (solunarStatus.magicHour == .goldenHour)
                } else {
                    Issue.record("\(testLocation.locationDescriptor.name)")
                }
            }
        }

        @Test
        func blueHourDawn() throws {
            for testLocation in testData {
                if let start = testLocation.events.first(.blueHourDawnStart), let end = testLocation.events.first(.blueHourDawnEnd) {
                    let solunarStatus = Solunar.current(
                        date: start.date.midpoint(end.date),
                        coordinates: testLocation.locationDescriptor.coordinate
                    )
                    #expect (solunarStatus.magicHour == .blueHour)
                } else {
                    Issue.record("\(testLocation.locationDescriptor.name)")
                }
            }
        }

        @Test
        func blueHourDusk() throws {
            for testLocation in testData {
                if let start = testLocation.events.first(.blueHourDuskStart), let end = testLocation.events.first(.blueHourDuskEnd) {
                    let solunarStatus = Solunar.current(
                        date: start.date.midpoint(end.date),
                        coordinates: testLocation.locationDescriptor.coordinate
                    )
                    #expect (solunarStatus.magicHour == .blueHour)
                } else {
                    Issue.record("\(testLocation.locationDescriptor.name)")
                }
            }
        }

        @Test
        func nighttime() throws {
            for testLocation in testData {
                if let start = testLocation.events.first(.astronomicalDawnStart) {
                    let solunarStatus = Solunar.current(
                        date: start.date,
                        coordinates: testLocation.locationDescriptor.coordinate
                    )
                    #expect (solunarStatus.magicHour == nil)
                } else {
                    Issue.record("\(testLocation.locationDescriptor.name)")
                }
            }
        }

        @Test
        func daytime() throws {
            for testLocation in testData {
                if let start = testLocation.events.first(.solarNoon) {
                    let solunarStatus = Solunar.current(
                        date: start.date,
                        coordinates: testLocation.locationDescriptor.coordinate
                    )
                    #expect (solunarStatus.magicHour == nil)
                } else {
                    Issue.record("\(testLocation.locationDescriptor.name)")
                }
            }
        }
    }

    struct SolarStateTests {
        var testData: [TestSolunarData] = []

        internal init() {
            testData = TestSolunarData.load()
        }

        func solarState(_ start: Date?, _ end: Date?, _ coordinates: CLLocationCoordinate2D) -> SolarState? {
            guard let start, let end else { return nil }
            let solunarStatus = Solunar.current(
                date: start.midpoint(end),
                coordinates: coordinates
            )
            return solunarStatus.solarState
        }

        @Test
        func night() throws {
            for testLocation in testData {
                if let start = testLocation.events.first(.astronomicalDawnStart) {
                    let solunarStatus = Solunar.current(
                        date: start.date.add(minutes: -5),
                        coordinates: testLocation.locationDescriptor.coordinate
                    )
                    #expect (solunarStatus.solarState == .night)
                } else {
                    Issue.record("\(testLocation.locationDescriptor.name)")
                }
            }
        }

        @Test
        func astronomicalTwilightDawn() throws {
            for testLocation in testData {
                if let start = testLocation.events.first(.astronomicalDawnStart), let end = testLocation.events.first(.astronomicalDawnEnd) {
                    let coordinates = testLocation.locationDescriptor.coordinate

                    #expect (solarState(start.date, end.date, coordinates) == .astronomicalTwilight)
                } else {
                    Issue.record("\(testLocation.locationDescriptor.name)")
                }
            }
        }

        @Test
        func astronomicalTwilightDusk() throws {
            for testLocation in testData {
                if let start = testLocation.events.first(.astronomicalDuskStart), let end = testLocation.events.first(.astronomicalDuskEnd) {
                    let coordinates = testLocation.locationDescriptor.coordinate

                    #expect (solarState(start.date, end.date, coordinates) == .astronomicalTwilight)
                } else {
                    Issue.record("\(testLocation.locationDescriptor.name)")
                }
            }
        }

        @Test
        func nauticalTwilightDawn() throws {
            for testLocation in testData {
                if let start = testLocation.events.first(.nauticalDawnStart), let end = testLocation.events.first(.nauticalDawnEnd) {
                    let coordinates = testLocation.locationDescriptor.coordinate

                    #expect (solarState(start.date, end.date, coordinates) == .nauticalTwilight)
                } else {
                    Issue.record("\(testLocation.locationDescriptor.name)")
                }
            }
        }

        @Test
        func nauticalTwilightDusk() throws {
            for testLocation in testData {
                if let start = testLocation.events.first(.nauticalDuskStart), let end = testLocation.events.first(.nauticalDuskEnd) {
                    let coordinates = testLocation.locationDescriptor.coordinate

                    #expect (solarState(start.date, end.date, coordinates) == .nauticalTwilight)
                } else {
                    Issue.record("\(testLocation.locationDescriptor.name)")
                }
            }
        }

        @Test
        func civilTwilightDawn() throws {
            for testLocation in testData {
                if let start = testLocation.events.first(.civilDawnStart), let end = testLocation.events.first(.civilDawnEnd) {
                    let coordinates = testLocation.locationDescriptor.coordinate

                    #expect (solarState(start.date, end.date, coordinates) == .civilTwilight)
                } else {
                    Issue.record("\(testLocation.locationDescriptor.name)")
                }
            }
        }

        @Test
        func civilTwilightDusk() throws {
            for testLocation in testData {
                if let start = testLocation.events.first(.civilDuskStart), let end = testLocation.events.first(.civilDuskEnd) {
                    let coordinates = testLocation.locationDescriptor.coordinate

                    #expect (solarState(start.date, end.date, coordinates) == .civilTwilight)
                } else {
                    Issue.record("\(testLocation.locationDescriptor.name)")
                }
            }
        }

        @Test
        func daylight() throws {
            for testLocation in testData {
                if let start = testLocation.events.first(.sunrise) {
                    let solunarStatus = Solunar.current(
                        date: start.date.add(minutes: 5),
                        coordinates: testLocation.locationDescriptor.coordinate
                    )
                    #expect (solunarStatus.solarState == .daylight)
                }
            }
        }

        @Test
        func sunAzimuthAndAltitude() throws {
            for testLocation in testData {
                if let start = testLocation.events.first(.solarNoon) {
                    let solunarStatus = Solunar.current(date: start.date, coordinates: testLocation.locationDescriptor.coordinate)
                    #expect (solunarStatus.sunAltitudeInDegrees == start.altitudeInDegrees)
                    #expect (solunarStatus.sunAzimuthAngleInDegrees == start.azimuthAngleInDegrees)
                }
            }
        }

        @Test
        func moonAzimuthAndAltitude() throws {
            for testLocation in testData {
                if let start = testLocation.events.first(.moonApex) {
                    let solunarStatus = Solunar.current(date: start.date, coordinates: testLocation.locationDescriptor.coordinate)
                    #expect (solunarStatus.moonAltitudeInDegrees == start.altitudeInDegrees)
                    #expect (solunarStatus.moonAzimuthAngleInDegrees == start.azimuthAngleInDegrees)
                }
            }
        }
    }

    struct MoonStateTests {
        let testData: [TestSolunarData]

        internal init() {
            testData = TestSolunarData.load()
        }

        @Test
        func moonrise() throws {
            for testLocation in testData {
                if let moonrise = testLocation.events.first(.moonrise) {
                    let solunarStatus = Solunar.current(
                        date: moonrise.date.add(minutes: 5),
                        coordinates: testLocation.locationDescriptor.coordinate
                    )
                    #expect (solunarStatus.moonState == .risen)
                }
            }
        }

        @Test
        func moonset() throws {
            for testLocation in testData {
                if let moonset = testLocation.events.first(.moonset) {
                    let solunarStatus = Solunar.current(
                        date: moonset.date.add(minutes: 5),
                        coordinates: testLocation.locationDescriptor.coordinate
                    )
                    #expect (solunarStatus.moonState == .set)
                }
            }
        }
    }

    struct GalacticCenterStateTests {
        let testData: [TestSolunarData]

        internal init() {
            testData = TestSolunarData.load()
        }

        @Test
        func galacticCenterRise() throws {
            for testLocation in testData {
                if let rise = testLocation.events.first(.galacticCenterRise) {
                    let solunarStatus = Solunar.current(
                        date: rise.date.add(minutes: 5),
                        coordinates: testLocation.locationDescriptor.coordinate
                    )
                    #expect (solunarStatus.galacticCenterState == .risen)
                }
            }
        }

        @Test
        func galacticCenterSet() throws {
            for testLocation in testData {
                if let set = testLocation.events.first(.galacticCenterSet) {
                    let solunarStatus = Solunar.current(
                        date: set.date.add(minutes: 5),
                        coordinates: testLocation.locationDescriptor.coordinate
                    )
                    #expect (solunarStatus.galacticCenterState == .set)
                }
            }
        }
    }

    struct MoonPhase {
        @Test
        func full() {
            let solunarStatus = Solunar.current(
                date: "2026-04-02T00:11:00Z".toDate()!,
                coordinates: Constant.puyallup
            )
            #expect(.full == solunarStatus.moonPhase)
            #expect(100 == (solunarStatus.moonIllumination * 100.0).rounded())
        }

        @Test
        func new() {
            let solunarStatus = Solunar.current(
                date: "2026-03-19T01:23:00Z".toDate()!,
                coordinates: Constant.puyallup
            )
            #expect(.new == solunarStatus.moonPhase)
            #expect(0 == (solunarStatus.moonIllumination * 100.0).rounded())
        }

        @Test
        func firstQuarter() {
            let solunarStatus = Solunar.current(
                date: "2026-03-25T19:17:00Z".toDate()!,
                coordinates: Constant.puyallup
            )
            #expect(.firstQuarter == solunarStatus.moonPhase)
            #expect(50 == (solunarStatus.moonIllumination * 100.0).rounded())
        }

        @Test
        func lastQuarter() {
            let solunarStatus = Solunar.current(
                date: "2026-03-11T09:38:00Z".toDate()!,
                coordinates: Constant.puyallup
            )
            #expect(.lastQuarter == solunarStatus.moonPhase)
            #expect(50 == (solunarStatus.moonIllumination * 100.0).rounded())
        }

        @Test
        func waxingGibbous() {
            let solunarStatus = Solunar.current(
                date: "2026-02-27T21:10:00Z".toDate()!,
                coordinates: Constant.puyallup
            )
            #expect(.waxingGibbous == solunarStatus.moonPhase)
            #expect(85 == (solunarStatus.moonIllumination * 100.0).rounded())
        }

        @Test
        func waningGibbous() {
            let solunarStatus = Solunar.current(
                date: "2026-03-04T21:10:00Z".toDate()!,
                coordinates: Constant.puyallup
            )
            #expect(.waningGibbous == solunarStatus.moonPhase)
            #expect(98 == (solunarStatus.moonIllumination * 100.0).rounded())
        }

        @Test
        func waningCrescent() {
            let solunarStatus = Solunar.current(
                date: "2026-03-12T21:10:00Z".toDate()!,
                coordinates: Constant.puyallup
            )
            #expect(.waningCrescent == solunarStatus.moonPhase)
            #expect(36 == (solunarStatus.moonIllumination * 100.0).rounded())
        }

        @Test
        func waxingCrescent() {
            let solunarStatus = Solunar.current(
                date: "2026-03-20T21:10:00Z".toDate()!,
                coordinates: Constant.puyallup
            )
            #expect(.waxingCrescent == solunarStatus.moonPhase)
            #expect(4 == (solunarStatus.moonIllumination * 100.0).rounded())
        }

        @Test
        func monthFullOfPhases() {
            let date = "2026-04-16T00:00:00Z".toDate()!
            let interval = DateInterval(start: date, end: date.add(days: 30))
            let phases = Solunar.getEvents(interval: interval, coordinates: Constant.puyallup, events: SolunarEventKind.moonPhaseEvents)

            #expect(4 == phases.count)
            phases[0].verifySolunarEvent("2026-04-17T11:53:00Z", SolunarEventKind.newMoon)
            phases[1].verifySolunarEvent("2026-04-24T02:33:00Z", SolunarEventKind.firstQuarter)
            phases[2].verifySolunarEvent("2026-05-01T17:24:00Z", SolunarEventKind.fullMoon)
            phases[3].verifySolunarEvent("2026-05-09T21:12:00Z", SolunarEventKind.lastQuarter)
        }
    }
    
    struct AzimuthTests {
        let testData: [TestSolunarData]

        internal init() {
            testData = TestSolunarData.load()
        }

        @Test
        func azimuths() throws {
            for testLocation in testData {
                let interval = DateInterval(start: testLocation.start, end: testLocation.end)
                let events = Solunar.getEvents(interval: interval, coordinates: testLocation.locationDescriptor.coordinate, events: SolunarEventKind.allCases)
                #expect (events.count == testLocation.events.count)
                for event in events {
                    let testEvent = try #require (testLocation.events.first { $0.kind == event.kind && $0.date == event.date })
                    #expect (event.kind == testEvent.kind, "\(testEvent.kind) in \(testLocation.locationDescriptor.name)")
                    #expect (event.date == testEvent.date, "\(testEvent.kind) in \(testLocation.locationDescriptor.name), interval \(interval)")
                    #expect (event.azimuthAngleInDegrees == testEvent.azimuthAngleInDegrees, "\(testEvent.kind) in \(testLocation.locationDescriptor.name), interval \(interval)")
                }
            }
        }
    }

    struct GetEvents {
        @Test
        func sunrises() throws {
            let interval = DateInterval(
                start: "2026-03-10T07:00:00Z".toDate()!,
                end: "2026-03-13T07:00:00Z".toDate()!
            )
            let events = Solunar.getEvents(
                interval: interval,
                coordinates: Constant.puyallup,
                events: [.sunrise]
            )

            try #require(events.count == 3)
            #expect(events[0].kind == .sunrise)
            #expect(events[0].date == "2026-03-10T14:31:00Z".toDate())
            #expect(events[1].kind == .sunrise)
            #expect(events[1].date == "2026-03-11T14:29:00Z".toDate())
            #expect(events[2].kind == .sunrise)
            #expect(events[2].date == "2026-03-12T14:27:00Z".toDate())
        }

        @Test
        func sunsets() throws {
            let interval = DateInterval(
                start: "2026-03-10T07:00:00Z".toDate()!,
                end: "2026-03-13T07:00:00Z".toDate()!
            )
            let events = Solunar.getEvents(
                interval: interval,
                coordinates: Constant.puyallup,
                events: [.sunset]
            )

            try #require(events.count == 3)
            #expect(events[0].kind == .sunset)
            #expect(events[0].date == "2026-03-11T02:08:00Z".toDate())
            #expect(events[1].kind == .sunset)
            #expect(events[1].date == "2026-03-12T02:09:00Z".toDate())
            #expect(events[2].kind == .sunset)
            #expect(events[2].date == "2026-03-13T02:11:00Z".toDate())
        }

        @Test
        func sunrisesAndSunset() throws {
            let interval = DateInterval(
                start: "2026-03-10T07:00:00Z".toDate()!,
                end: "2026-03-13T07:00:00Z".toDate()!
            )
            let events = Solunar.getEvents(
                interval: interval,
                coordinates: Constant.puyallup,
                events: [.sunrise, .sunset]
            )

            try #require(events.count == 6)
            #expect(events[0].kind == .sunrise)
            #expect(events[0].date == "2026-03-10T14:31:00Z".toDate())
            #expect(events[0].azimuthAngleInDegrees.rounded() == 95)

            #expect(events[1].kind == .sunset)
            #expect(events[1].date == "2026-03-11T02:08:00Z".toDate())
            #expect(events[1].azimuthAngleInDegrees.rounded() == 265)

            #expect(events[2].kind == .sunrise)
            #expect(events[2].date == "2026-03-11T14:29:00Z".toDate())
            #expect(events[2].azimuthAngleInDegrees.rounded() == 94)

            #expect(events[3].kind == .sunset)
            #expect(events[3].date == "2026-03-12T02:09:00Z".toDate())
            #expect(events[3].azimuthAngleInDegrees.rounded() == 266)

            #expect(events[4].kind == .sunrise)
            #expect(events[4].date == "2026-03-12T14:27:00Z".toDate())
            #expect(events[4].azimuthAngleInDegrees.rounded() == 94)

            #expect(events[5].kind == .sunset)
            #expect(events[5].date == "2026-03-13T02:11:00Z".toDate())
            #expect(events[5].azimuthAngleInDegrees.rounded() == 267)
        }

        @Test
        func solarNoonWithAltitude() throws {
            let interval = DateInterval(
                start: "2026-07-29T07:00:00Z".toDate()!,
                end: "2026-07-30T07:00:00Z".toDate()!
            )
            let events = Solunar.getEvents(
                interval: interval,
                coordinates: Constant.puyallup,
                events: [.solarNoon]
            )

            try #require(events.count == 1)
            #expect(events[0].kind == .solarNoon)
            #expect(events[0].date == "2026-07-29T20:16:00Z".toDate())
            #expect(events[0].azimuthAngleInDegrees.rounded(toIncrement: 0.01) == 180.23)
            #expect(events[0].altitudeInDegrees.rounded(toIncrement: 0.01) == 61.49)
        }

        @Test
        func oneDay() throws {
            let date = try #require("2026-03-11T07:00:00Z".toDate())
            let interval = DateInterval(start: date, duration: 24 * 60 * 60)
            let coordinates = Constant.puyallup
            var eventKinds = SolunarEventKind.solarEvents
            eventKinds.append(contentsOf: SolunarEventKind.lunarEvents)

            let solunarEvents = Solunar.getEvents(interval: interval, coordinates: coordinates, events: eventKinds)

            try #require(solunarEvents.count == 29)

            verifySolunarEvent(solunarEvents[0], "2026-03-11T10:36:00Z", SolunarEventKind.moonrise)
            verifySolunarEvent(solunarEvents[1], "2026-03-11T11:02:00Z", SolunarEventKind.galacticCenterRise)
            verifySolunarEvent(solunarEvents[2], "2026-03-11T12:48:00Z", SolunarEventKind.astronomicalDawnStart)
            verifySolunarEvent(solunarEvents[3], "2026-03-11T13:24:00Z", SolunarEventKind.astronomicalDawnEnd)
            verifySolunarEvent(solunarEvents[4], "2026-03-11T13:24:00Z", SolunarEventKind.nauticalDawnStart)
            verifySolunarEvent(solunarEvents[5], "2026-03-11T13:59:00Z", SolunarEventKind.nauticalDawnEnd)
            verifySolunarEvent(solunarEvents[6], "2026-03-11T13:59:00Z", SolunarEventKind.civilDawnStart)
            verifySolunarEvent(solunarEvents[7], "2026-03-11T13:59:00Z", SolunarEventKind.blueHourDawnStart)
            verifySolunarEvent(solunarEvents[8], "2026-03-11T14:11:00Z", SolunarEventKind.blueHourDawnEnd)
            verifySolunarEvent(solunarEvents[9], "2026-03-11T14:11:00Z", SolunarEventKind.goldenHourDawnStart)
            verifySolunarEvent(solunarEvents[10], "2026-03-11T14:21:00Z", SolunarEventKind.moonApex)
            verifySolunarEvent(solunarEvents[11], "2026-03-11T14:29:00Z", SolunarEventKind.civilDawnEnd)
            verifySolunarEvent(solunarEvents[12], "2026-03-11T14:29:00Z", SolunarEventKind.sunrise)
            verifySolunarEvent(solunarEvents[13], "2026-03-11T14:39:00Z", SolunarEventKind.galacticCenterApex)
            verifySolunarEvent(solunarEvents[14], "2026-03-11T15:10:00Z", SolunarEventKind.goldenHourDawnEnd)
            verifySolunarEvent(solunarEvents[15], "2026-03-11T18:05:00Z", SolunarEventKind.moonset)
            verifySolunarEvent(solunarEvents[16], "2026-03-11T18:17:00Z", SolunarEventKind.galacticCenterSet)
            verifySolunarEvent(solunarEvents[17], "2026-03-11T20:19:00Z", SolunarEventKind.solarNoon)
            verifySolunarEvent(solunarEvents[18], "2026-03-12T01:29:00Z", SolunarEventKind.goldenHourDuskStart)
            verifySolunarEvent(solunarEvents[19], "2026-03-12T02:09:00Z", SolunarEventKind.sunset)
            verifySolunarEvent(solunarEvents[20], "2026-03-12T02:09:00Z", SolunarEventKind.civilDuskStart)
            verifySolunarEvent(solunarEvents[21], "2026-03-12T02:28:00Z", SolunarEventKind.goldenHourDuskEnd)
            verifySolunarEvent(solunarEvents[22], "2026-03-12T02:28:00Z", SolunarEventKind.blueHourDuskStart)
            verifySolunarEvent(solunarEvents[23], "2026-03-12T02:40:00Z", SolunarEventKind.blueHourDuskEnd)
            verifySolunarEvent(solunarEvents[24], "2026-03-12T02:40:00Z", SolunarEventKind.civilDuskEnd)
            verifySolunarEvent(solunarEvents[25], "2026-03-12T02:40:00Z", SolunarEventKind.nauticalDuskStart)
            verifySolunarEvent(solunarEvents[26], "2026-03-12T03:15:00Z", SolunarEventKind.nauticalDuskEnd)
            verifySolunarEvent(solunarEvents[27], "2026-03-12T03:15:00Z", SolunarEventKind.astronomicalDuskStart)
            verifySolunarEvent(solunarEvents[28], "2026-03-12T03:51:00Z", SolunarEventKind.astronomicalDuskEnd)
        }

        func verifySolunarEvent(_ event: SolunarEvent, _ date: String, _ kind: SolunarEventKind) {
            #expect(date.toDate() == event.date)
            #expect(kind == event.kind)
        }

        @Test
        func noSunrise() {
            let start = "2025-12-14T04:00:00Z".toDate()!
            let end = start.add(days: 1)
            let events = Solunar.getEvents(interval: DateInterval(start: start, end: end), coordinates: Constant.longyearbyen, events: [.sunrise])

            #expect(events.isEmpty)
        }

        @Test
        func noSunset() throws {
            let start = "2025-04-19T04:00:00Z".toDate()!
            let end = start.add(days: 1)
            let events = Solunar.getEvents(interval: DateInterval(start: start, end: end), coordinates: Constant.longyearbyen, events: [.sunset])

            #expect(events.isEmpty)
        }
    }

    struct SolunarEventKindTests {
        @Test
        func definingAltitude() throws {
            #expect(SolunarEventKind.astronomicalDawnEnd.definingAltitude == -12.0)
            #expect(SolunarEventKind.astronomicalDawnStart.definingAltitude == -18.0)
            #expect(SolunarEventKind.astronomicalDuskEnd.definingAltitude == -18.0)
            #expect(SolunarEventKind.astronomicalDuskStart.definingAltitude == -12.0)
            #expect(SolunarEventKind.blueHourDawnEnd.definingAltitude == -4.0)
            #expect(SolunarEventKind.blueHourDawnStart.definingAltitude == -6.0)
            #expect(SolunarEventKind.blueHourDuskEnd.definingAltitude == -6.0)
            #expect(SolunarEventKind.blueHourDuskStart.definingAltitude == -4.0)
            #expect(SolunarEventKind.civilDawnEnd.definingAltitude == -0.833)
            #expect(SolunarEventKind.civilDawnStart.definingAltitude == -6.0)
            #expect(SolunarEventKind.civilDuskEnd.definingAltitude == -6.0)
            #expect(SolunarEventKind.civilDuskStart.definingAltitude == -0.833)
            #expect(SolunarEventKind.galacticCenterRise.definingAltitude == -0.5667)
            #expect(SolunarEventKind.galacticCenterSet.definingAltitude == -0.5667)
            #expect(SolunarEventKind.goldenHourDawnEnd.definingAltitude == 6.0)
            #expect(SolunarEventKind.goldenHourDawnStart.definingAltitude == -4.0)
            #expect(SolunarEventKind.goldenHourDuskEnd.definingAltitude == -4.0)
            #expect(SolunarEventKind.goldenHourDuskStart.definingAltitude == 6.0)
            #expect(SolunarEventKind.moonrise.definingAltitude == 0.125)
            #expect(SolunarEventKind.moonset.definingAltitude == 0.125)
            #expect(SolunarEventKind.nauticalDawnEnd.definingAltitude == -6.0)
            #expect(SolunarEventKind.nauticalDawnStart.definingAltitude == -12.0)
            #expect(SolunarEventKind.nauticalDuskEnd.definingAltitude == -12.0)
            #expect(SolunarEventKind.nauticalDuskStart.definingAltitude == -6.0)
            #expect(SolunarEventKind.sunrise.definingAltitude == -0.833)
            #expect(SolunarEventKind.sunset.definingAltitude == -0.833)
        }
    }

    struct nextSunriseSunsetTests {
        @Test
        func continuousNightNextSunrise() throws {
            let date = "2025-12-25T00:00:00Z".toDate()!
            let events = Solunar.getEvents(interval: DateInterval(start: date, end: date.add(days: 1)), coordinates: Constant.longyearbyen, events: SolunarEventKind.solarEvents)

            // Validate that we have no sunrise or sunset, and that the altitude is below the horizon
            try #require(events.count(.sunrise) == 0)
            try #require(events.count(.sunset) == 0)
            let current = Solunar.current(date: date, coordinates: Constant.longyearbyen)
            try #require(current.sunAltitudeInDegrees < SolunarEventKind.sunrise.definingAltitude!)

            // Acquire the next sunrise
            let nextSunrise = Solunar.nextSunrise(date: date, coordinates: Constant.longyearbyen)
            #expect(nextSunrise.kind == .sunrise)
            #expect(nextSunrise.date == "2026-02-15T10:57:00Z".toDate()!)
        }

        @Test
        func continuousDayNextSunset() throws {
            let date = "2026-05-25T00:00:00Z".toDate()!
            let events = Solunar.getEvents(interval: DateInterval(start: date, end: date.add(days: 1)), coordinates: Constant.longyearbyen, events: SolunarEventKind.solarEvents)

            // Validate that we have no sunrise or sunset, and that the altitude is above the horizon
            try #require(events.count(.sunrise) == 0)
            try #require(events.count(.sunset) == 0)
            let current = Solunar.current(date: date, coordinates: Constant.longyearbyen)
            try #require(current.sunAltitudeInDegrees > SolunarEventKind.sunrise.definingAltitude!)

            // Acquire the next sunrise
            let nextSunrise = Solunar.nextSunset(date: date, coordinates: Constant.longyearbyen)
            #expect(nextSunrise.kind == .sunset)
            #expect(nextSunrise.date == "2026-08-24T22:29:00Z".toDate()!)
        }

        private static func day(_ start: String) -> DateInterval {
            let date = start.toDate()!
            return DateInterval(start: date, end: date.add(days: 1))
        }

        @Test
        func sunCanCrossAltitudeScreensPolarNight() throws {
            let sunriseAltitude = SolunarEventKind.sunrise.definingAltitude!
            let latitude = Constant.longyearbyen.latitude

            // Continuous night: no crossing possible, screen must reject
            #expect(!Solunar.sunCanCrossAltitude(sunriseAltitude, latitude: latitude, interval: Self.day("2025-12-25T00:00:00Z")))

            // Continuous day: no crossing possible either
            #expect(!Solunar.sunCanCrossAltitude(sunriseAltitude, latitude: latitude, interval: Self.day("2026-05-25T00:00:00Z")))

            // The known first-sunrise and first-sunset days must pass the screen
            // (a false negative here would make nextSunrise/nextSunset skip the event)
            #expect(Solunar.sunCanCrossAltitude(sunriseAltitude, latitude: latitude, interval: Self.day("2026-02-16T00:00:00Z")))
            #expect(Solunar.sunCanCrossAltitude(sunriseAltitude, latitude: latitude, interval: Self.day("2026-08-25T00:00:00Z")))

            // An ordinary mid-latitude location passes year-round
            #expect(Solunar.sunCanCrossAltitude(sunriseAltitude, latitude: 47.6, interval: Self.day("2025-12-25T00:00:00Z")))
            #expect(Solunar.sunCanCrossAltitude(sunriseAltitude, latitude: 47.6, interval: Self.day("2026-06-21T00:00:00Z")))

            // Degenerate geometry at the exact pole fails open (returns true)
            #expect(Solunar.sunCanCrossAltitude(sunriseAltitude, latitude: 90.0, interval: Self.day("2025-12-25T00:00:00Z")))
        }
    }

    struct continuityTests {
        let testData: [TestSolunarData]

        internal init() {
            testData = TestSolunarData.load()
        }

        @Test
        func noLostEvents() throws {
            let cities = [
                testData.first(where: { $0.locationDescriptor.name == "Denver"})!,
                testData.first(where: { $0.locationDescriptor.name == "New York"})!,
                testData.first(where: { $0.locationDescriptor.name == "Chicago"})!,
                testData.first(where: { $0.locationDescriptor.name == "Bend"})!,
                testData.first(where: { $0.locationDescriptor.name == "London"})!,
                testData.first(where: { $0.locationDescriptor.name == "Sydney"})!,
                testData.first(where: { $0.locationDescriptor.name == "Dhaka"})!,
            ]
            for city in cities {
                for kind in SolunarEventKind.allCases {
                    var dates: Set<Date> = []
                    for day in 0..<1095 {
                        let window = DateInterval(start: city.start.addingTimeInterval(Double(day) * 86400), duration: 86400)
                        let events = Solunar.getEvents(interval: window, coordinates: city.locationDescriptor.coordinate, events: [kind])
                        for event in events {
                            dates.insert(event.date)
                        }
                    }
                    let sorted = dates.sorted()
                    for idx in 0..<sorted.count - 1 {
                        let previous = sorted[idx]
                        let next = sorted[idx + 1]
                        let hours = next.timeIntervalSince(previous) / 3600
                        // It should repeat roughly every 24 hours (so we'll give it 36, just to make sure
                        // we're not skipping a day), or in some instances it may span may days, like polar
                        // night or polay day, so 60+ hours is also considered reasonable
                        #expect(hours <= 36 || hours >= 60,
                                "\(kind) lost after \(previous) at \(city.locationDescriptor.name)")
                    }
                }
            }
        }
    }
    struct propertyTests {
        let testData: [TestSolunarData]

        internal init() {
            testData = TestSolunarData.load()
        }

        var cities: [TestSolunarData] {
            [
                testData.first(where: { $0.locationDescriptor.name == "Denver"})!,
                testData.first(where: { $0.locationDescriptor.name == "New York"})!,
                testData.first(where: { $0.locationDescriptor.name == "Chicago"})!,
                testData.first(where: { $0.locationDescriptor.name == "Bend"})!,
                testData.first(where: { $0.locationDescriptor.name == "London"})!,
                testData.first(where: { $0.locationDescriptor.name == "Sydney"})!,
                testData.first(where: { $0.locationDescriptor.name == "Dhaka"})!,
            ]
        }

        func year(_ city: TestSolunarData) -> DateInterval {
            DateInterval(start: city.start, duration: 365 * 86400)
        }

        func days(_ city: TestSolunarData) -> [DateInterval] {
            var windows: [DateInterval] = []
            for day in 0..<365 {
                windows.append(DateInterval(start: city.start.addingTimeInterval(Double(day) * 86400), duration: 86400))
            }
            return windows
        }

        /// getEvents over a year returns the same events as 365 one-day calls.
        @Test
        func longEqualsShort() throws {
            for city in cities {
                let coordinate = city.locationDescriptor.coordinate
                let name = city.locationDescriptor.name
                for kind in SolunarEventKind.allCases {
                    var short: Set<Date> = []
                    for window in days(city) {
                        for event in Solunar.getEvents(interval: window, coordinates: coordinate, events: [kind]) {
                            short.insert(event.date)
                        }
                    }
                    var long: Set<Date> = []
                    for event in Solunar.getEvents(interval: year(city), coordinates: coordinate, events: [kind]) {
                        long.insert(event.date)
                    }

                    let shortSorted = short.sorted()
                    let longSorted = long.sorted()
                    #expect(shortSorted.count == longSorted.count,
                            "\(kind) at \(name): \(shortSorted.count) from one-day calls, \(longSorted.count) from one year-long call")
                    guard shortSorted.count == longSorted.count else { continue }

                    // The two scans bracket each crossing differently, and bisection stops within a
                    // second of it, so the same event can round to neighboring minutes.
                    for idx in 0..<shortSorted.count {
                        let gap = abs(shortSorted[idx].timeIntervalSince(longSorted[idx]))
                        #expect(gap <= 60, "\(kind) at \(name): \(shortSorted[idx]) one-day vs \(longSorted[idx]) year-long")
                    }
                }
            }
        }

        /// For any event time t, the windows [t − 24h, t) and [t, t + 24h) return it exactly once,
        /// from the second.
        @Test
        func seams() throws {
            for city in cities {
                let coordinate = city.locationDescriptor.coordinate
                let name = city.locationDescriptor.name
                for kind in SolunarEventKind.allCases {
                    for event in Solunar.getEvents(interval: year(city), coordinates: coordinate, events: [kind]) {
                        let seam = event.date
                        let before = Solunar.getEvents(interval: DateInterval(start: seam.addingTimeInterval(-86400), end: seam),
                                                       coordinates: coordinate, events: [kind])
                        let after = Solunar.getEvents(interval: DateInterval(start: seam, end: seam.addingTimeInterval(86400)),
                                                      coordinates: coordinate, events: [kind])

                        // Within a minute of the seam is the same event; see longEqualsShort.
                        let fromBefore = before.count(where: { abs($0.date.timeIntervalSince(seam)) <= 60 })
                        let fromAfter = after.count(where: { abs($0.date.timeIntervalSince(seam)) <= 60 })
                        #expect(fromBefore == 0, "\(kind) at \(seam) at \(name) returned by the window that ends there")
                        #expect(fromAfter == 1, "\(kind) at \(seam) at \(name) returned \(fromAfter) times by the window that starts there")
                    }
                }
            }
        }

        /// Every returned date satisfies start <= date < end.
        @Test
        func inRange() throws {
            for city in cities {
                let coordinate = city.locationDescriptor.coordinate
                let name = city.locationDescriptor.name
                for kind in SolunarEventKind.allCases {
                    for window in days(city) {
                        for event in Solunar.getEvents(interval: window, coordinates: coordinate, events: [kind]) {
                            #expect(event.date >= window.start && event.date < window.end,
                                    "\(kind) at \(event.date) at \(name) is outside \(window.start) ..< \(window.end)")
                        }
                    }
                }
            }
        }

        /// Reported times sit within rounding of the moment the Sun actually crosses the defining
        /// altitude, found by bisection on Solunar.current.
        ///
        /// The mean is signed: rounding to the minute alone puts the mean absolute error near 15 s,
        /// so a bias (like the 69 s the old UTCtoTT() call introduced) shows up in the signed mean.
        @Test
        func accuracy() throws {
            let kinds: [SolunarEventKind] = [.sunrise, .sunset, .solarNoon, .astronomicalDuskEnd]
            for city in cities {
                let coordinate = city.locationDescriptor.coordinate
                let name = city.locationDescriptor.name
                for kind in kinds {
                    var errors: [Double] = []
                    for event in Solunar.getEvents(interval: year(city), coordinates: coordinate, events: [kind]) {
                        guard let truth = Self.trueTime(of: event, coordinates: coordinate) else {
                            Issue.record("\(kind) at \(event.date) at \(name): no crossing within two minutes")
                            continue
                        }
                        errors.append(event.date.timeIntervalSince(truth))
                    }
                    guard !errors.isEmpty else { continue }

                    var total = 0.0
                    var worst = 0.0
                    for error in errors {
                        total += error
                        worst = max(worst, abs(error))
                    }
                    let mean = total / Double(errors.count)
                    #expect(abs(mean) < 5, "\(kind) at \(name): mean error \(mean) s")
                    #expect(worst < 31, "\(kind) at \(name): worst error \(worst) s")
                }
            }
        }

        /// The moment the Sun reaches the event's defining altitude, or crosses the meridian for
        /// solar noon, found by bisection on Solunar.current within two minutes of the reported time.
        static func trueTime(of event: SolunarEvent, coordinates: CLLocationCoordinate2D) -> Date? {
            func value(_ date: Date) -> Double {
                let current = Solunar.current(date: date, coordinates: coordinates)
                if let altitude = event.kind.definingAltitude {
                    return current.sunAltitudeInDegrees - altitude
                }
                // Positive while the Sun is east of the meridian, negative while west.
                return sin(current.sunAzimuthAngleInDegrees * .pi / 180)
            }

            var low = event.date.addingTimeInterval(-120)
            var high = event.date.addingTimeInterval(120)
            let lowIsNegative = value(low) < 0
            guard (value(high) < 0) != lowIsNegative else { return nil }

            while high.timeIntervalSince(low) > 0.01 {
                let middle = low.midpoint(high)
                if (value(middle) < 0) == lowIsNegative {
                    low = middle
                } else {
                    high = middle
                }
            }
            return low.midpoint(high)
        }
    }

}

extension Date {
    public func midpoint(_ other: Date) -> Date {
        return Date(timeIntervalSince1970: (self.timeIntervalSince1970 + other.timeIntervalSince1970) / 2)
    }
}

extension Array where Element == SolunarEvent {
    func count(_ kind: SolunarEventKind) -> Int {
        count { $0.kind == kind }
    }

    func first(_ kind: SolunarEventKind) -> SolunarEvent? {
        first { $0.kind == kind }
    }
}

extension SolunarEvent {
    func verifySolunarEvent(_ date: String, _ kind: SolunarEventKind) {
        #expect(date.toDate() == self.date)
        #expect(kind == self.kind)
    }
}
