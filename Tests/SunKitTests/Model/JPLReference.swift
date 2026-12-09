import Foundation
import CoreLocation
import Testing
@testable import SunKit

struct JPLReference: Codable, Sendable {
    let place: String
    let latitude: Double
    let longitude: Double
    let kind: SolunarEventKind
    let date: Date
    let azimuth: Double
    let altitude: Double

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var body: CelestialBody {
        if SolunarEventKind.solarEvents.contains(kind) {
            return .sun
        }
        if SolunarEventKind.lunarEvents.contains(kind) {
            return .moon
        }
        return .galacticCenter
    }
}

extension JPLReference {
    static func load() -> [JPLReference] {
        guard let url = Bundle.module.url(forResource: Constant.jplReferenceDataFile, withExtension: "json") else {
            Issue.record("url is nil for \(Constant.jplReferenceDataFile).json")
            return []
        }

        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode([JPLReference].self, from: Data(contentsOf: url))
        } catch {
            Issue.record(error)
            return []
        }
    }
}
