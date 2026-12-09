import Foundation

@Observable
@MainActor
final class DependencyContainer {
    let apiClient: LocationAPIClient
    let locationManager: LocationPermissionManager
    let safetyService: SafetyService
    let currentUserProfile: UserProfile

    init(
        apiClient: LocationAPIClient? = nil,
        locationManager: LocationPermissionManager? = nil,
        currentUserProfile: UserProfile? = nil
    ) {
        self.locationManager = locationManager ?? LocationPermissionManager()
        self.apiClient = apiClient ?? MockLocationAPIClient()

        let profile = currentUserProfile ?? UserProfile(
            user: User(id: UUID(), username: "alex.rivers", displayName: "Alex Rivers", avatarURL: nil, isFriend: false, mutualFriendCount: 0),
            age: 22,
            accountCreatedAt: Date().addingTimeInterval(-90 * 24 * 3600),
            isFriend: false,
            isFriendOfFriend: false,
            mutualFriendCount: 0,
            nearbyVisibility: .default
        )
        self.currentUserProfile = profile
        self.safetyService = SafetyService(currentUserProfile: profile)
    }
}

struct MockTokenProvider: TokenProvider {
    func currentToken() async throws -> String { "mock-token-xyz" }
    func refreshToken() async throws -> String { "mock-refreshed-token-xyz" }
}
