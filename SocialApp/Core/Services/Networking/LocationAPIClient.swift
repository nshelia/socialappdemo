import CoreLocation

protocol LocationAPIClient: Sendable {
    func fetchLocationPosts(locationId: UUID) async throws -> [Post]
    func fetchNearbyLocations(coordinate: CLLocationCoordinate2D) async throws -> [Location]
}
