import Foundation
import CoreLocation

struct Constant {
    static let locationDescriptorsDataFile = "locationDescriptors"
    static let jplReferenceDataFile = "jplReference"
    static let jplReferenceScript = "jpl_reference.py"
    static let scriptsFolder = "Scripts"
    static let testDataFolder = "TestData"
    static let python = "/usr/bin/python3"
    static let regenerateJPLReferenceVariable = "SUNKIT_REGENERATE_JPL_REFERENCE"
    static let jplReferencePlaces: Set<String> = ["Bend", "Fairbanks", "Honolulu", "Longyearbyen", "New York", "Queenstown", "Reykjavik", "Singapore", "Sydney", "Torres del Paine"]

    static let cupertino = CLLocationCoordinate2D(latitude: 37.322998, longitude: -122.032181)
    static let longyearbyen = CLLocationCoordinate2D(latitude: 78.22, longitude: 15.63)
    static let anchorage = CLLocationCoordinate2D(latitude: 61.218056, longitude: -149.900284)
    static let puyallup = CLLocationCoordinate2D(latitude: 47.099, longitude: -122.256)
    static let bend = CLLocationCoordinate2D(latitude: 44.0582, longitude: -121.3153)
    static let mcMurdo = CLLocationCoordinate2D(latitude: -77.846, longitude: 166.676)
    
    static let utcTimezone = TimeZone(identifier: "UTC")!
}
