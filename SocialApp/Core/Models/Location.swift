import Foundation
import CoreLocation

struct Location: Identifiable, Sendable {
    let id: UUID
    let name: String
    let imageURL: URL?
    let coordinate: CLLocationCoordinate2D
    let address: String
    let walkingMinutes: Int
}

extension Location: Hashable {
    static func == (lhs: Location, rhs: Location) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct LocationUser: Identifiable, Hashable, Sendable {
    let id: UUID
    let user: User
    let isFriend: Bool
    let latestPost: Post?
}

struct LocationFeed: Identifiable, Hashable, Sendable {
    let id: UUID
    let location: Location
    let users: [LocationUser]
    let posts: [Post]
}

extension CLLocationCoordinate2D {
    static let fallback = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)
}
