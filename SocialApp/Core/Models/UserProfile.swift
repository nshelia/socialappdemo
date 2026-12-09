import Foundation

struct UserProfile: Sendable {
    let user: User
    let age: Int?
    let accountCreatedAt: Date
    let isFriend: Bool
    let isFriendOfFriend: Bool
    let mutualFriendCount: Int
    let nearbyVisibility: NearbyVisibilitySettings

    var isMinor: Bool { (age ?? 0) < 18 }

    var accountAgeDays: Int {
        Calendar.current.dateComponents([.day], from: accountCreatedAt, to: .now).day ?? 0
    }

    var canViewStrangerContent: Bool {
        !isMinor && accountAgeDays >= SafetyConfiguration.minimumAccountAgeDays
    }

    var relationshipToViewer: TrustLevel {
        if isFriend { return .friends }
        if isFriendOfFriend { return .friendsOfFriends }
        return .everyone
    }
}
