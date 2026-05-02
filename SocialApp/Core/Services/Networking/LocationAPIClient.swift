import CoreLocation

protocol LocationAPIClient: Sendable {
    func fetchCurrentLocationFeed(coordinate: CLLocationCoordinate2D) async throws -> LocationFeed?
    func fetchNearbyLocations(coordinate: CLLocationCoordinate2D) async throws -> [Location]
}
