import Foundation
import CoreLocation

struct Location: Identifiable, Sendable {
    let id: UUID
    let name: String
    let imageURL: URL?
    let coordinate: CLLocationCoordinate2D
    let area: String
    let walkingMinutes: Int
    let peopleCount: Int?
    let friendCount: Int
    let friendsOfFriendsCount: Int

    init(id: UUID, name: String, imageURL: URL?, coordinate: CLLocationCoordinate2D, area: String, walkingMinutes: Int, peopleCount: Int?, friendCount: Int = 0, friendsOfFriendsCount: Int = 0) {
        self.id = id
        self.name = name
        self.imageURL = imageURL
        self.coordinate = coordinate
        self.area = area
        self.walkingMinutes = walkingMinutes
        self.peopleCount = peopleCount
        self.friendCount = friendCount
        self.friendsOfFriendsCount = friendsOfFriendsCount
    }

    var displayAddress: String { area }
}

extension Location: Hashable {
    static func == (lhs: Location, rhs: Location) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

extension CLLocationCoordinate2D {
    static let fallback = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)

    func fuzzed(radiusMeters: Double = SafetyConfiguration.locationFuzzRadiusMeters) -> CLLocationCoordinate2D {
        let metersPerDegLat = 111_320.0
        let metersPerDegLng = metersPerDegLat * cos(latitude * .pi / 180)
        let latOffset = Double.random(in: -radiusMeters...radiusMeters) / metersPerDegLat
        let lngOffset = Double.random(in: -radiusMeters...radiusMeters) / metersPerDegLng
        return CLLocationCoordinate2D(latitude: latitude + latOffset, longitude: longitude + lngOffset)
    }
}
