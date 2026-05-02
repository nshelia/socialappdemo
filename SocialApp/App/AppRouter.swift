import SwiftUI

@Observable
@MainActor
final class AppRouter {
    enum AppTab: Int, CaseIterable, Identifiable {
        case home, friends, camera, memories, profile

        var id: Int { rawValue }
    }

    var selectedTab: AppTab = .home
    var showCamera = false
    var selectedFeedFilter: FeedFilter = .myFriends

    enum FeedFilter: String, CaseIterable, Identifiable {
        case nearby = "Nearby"
        case myFriends = "My Friends"
        case friendsOfFriends = "Friends of Friends"

        var id: String { rawValue }
    }
}
