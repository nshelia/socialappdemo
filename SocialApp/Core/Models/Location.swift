import Foundation
import CoreLocation

struct Location: Identifiable, Sendable {
    let id: UUID
    let name: String
    let imageURL: URL?
    let coordinate: CLLocationCoordinate2D
    let address: String
    let walkingMinutes: Int
    let peopleCount: Int?
}

extension Location: Hashable {
    static func == (lhs: Location, rhs: Location) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

extension CLLocationCoordinate2D {
    static let fallback = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)
}
