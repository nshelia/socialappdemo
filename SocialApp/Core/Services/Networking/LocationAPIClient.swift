import CoreLocation

protocol LocationAPIClient: Sendable {
    func fetchLocationPosts(locationId: UUID, trustLevel: TrustLevel, cursor: String?) async throws -> PaginatedResponse<Post>
    func fetchNearbyLocations(coordinate: CLLocationCoordinate2D) async throws -> [Location]
    func reportPost(postId: UUID, reason: ReportReason) async throws
    func blockUser(userId: UUID) async throws
    func updateNearbyVisibility(_ settings: NearbyVisibilitySettings) async throws
}
