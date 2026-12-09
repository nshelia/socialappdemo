import Foundation

@Observable
@MainActor
final class SafetyService {
    private let currentUserProfile: UserProfile
    private var profileViewCount: Int = 0
    private var profileViewWindowStart: Date = .now

    init(currentUserProfile: UserProfile) {
        self.currentUserProfile = currentUserProfile
    }

    var maxAllowedTrustLevel: TrustLevel {
        if currentUserProfile.isMinor {
            return .friends
        }
        if !currentUserProfile.canViewStrangerContent {
            return .friendsOfFriends
        }
        return .everyone
    }

    var isMinorUser: Bool { currentUserProfile.isMinor }

    func canViewPost(_ post: Post) -> Bool {
        if post.relationshipToViewer == .friends {
            return true
        }

        if currentUserProfile.isMinor && post.relationshipToViewer == .everyone {
            return false
        }

        if post.relationshipToViewer == .everyone {
            guard let visibleAt = post.visibleAt else { return true }
            return Date.now >= visibleAt
        }

        return true
    }

    func filterPostsForSafety(_ posts: [Post]) -> [Post] {
        posts.filter { canViewPost($0) }
    }

    func canViewProfile() -> Bool {
        resetViewWindowIfNeeded()
        guard profileViewCount < SafetyConfiguration.maxProfileViewsPerHour else {
            return false
        }
        profileViewCount += 1
        return true
    }

    func safetyInfoForLocation(_ location: Location) -> LocationSafetyInfo {
        LocationSafetyInfo(
            showsFriendsOnly: currentUserProfile.isMinor,
            postsAreDelayed: !currentUserProfile.isMinor,
            delayDuration: SafetyConfiguration.postVisibilityDelay,
            locationIsFuzzy: true,
            fuzzRadius: SafetyConfiguration.locationFuzzRadiusMeters
        )
    }

    private func resetViewWindowIfNeeded() {
        if Date.now.timeIntervalSince(profileViewWindowStart) > 3600 {
            profileViewCount = 0
            profileViewWindowStart = .now
        }
    }
}

struct LocationSafetyInfo: Sendable {
    let showsFriendsOnly: Bool
    let postsAreDelayed: Bool
    let delayDuration: TimeInterval
    let locationIsFuzzy: Bool
    let fuzzRadius: Double

    var delayDescription: String {
        let hours = Int(delayDuration / 3600)
        return "\(hours)h delay"
    }

    var fuzzDescription: String {
        "\(Int(fuzzRadius))m radius"
    }
}
