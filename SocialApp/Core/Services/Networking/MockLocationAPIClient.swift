import Foundation
import CoreLocation

struct MockLocationAPIClient: LocationAPIClient {
    func fetchLocationPosts(locationId: UUID, trustLevel: TrustLevel, cursor: String?) async throws -> PaginatedResponse<Post> {
        try await Task.sleep(for: .seconds(0.8))
        let allPosts = Self.makePosts(trustLevel: trustLevel)
        let pageSize = 5
        let startIndex = cursor.flatMap(Int.init) ?? 0
        let endIndex = min(startIndex + pageSize, allPosts.count)
        let page = Array(allPosts[startIndex..<endIndex])
        let hasMore = endIndex < allPosts.count
        return PaginatedResponse(
            items: page,
            nextCursor: hasMore ? "\(endIndex)" : nil,
            hasMore: hasMore
        )
    }

    func fetchNearbyLocations(coordinate: CLLocationCoordinate2D) async throws -> [Location] {
        try await Task.sleep(for: .seconds(0.8))
        return Self.makeNearbyLocations(near: coordinate)
    }

    func reportPost(postId: UUID, reason: ReportReason) async throws {
        try await Task.sleep(for: .seconds(0.5))
    }

    func blockUser(userId: UUID) async throws {
        try await Task.sleep(for: .seconds(0.5))
    }

    func updateNearbyVisibility(_ settings: NearbyVisibilitySettings) async throws {
        try await Task.sleep(for: .seconds(0.5))
    }
}

// MARK: - Data Generators

extension MockLocationAPIClient {
    private static let authorNames: [(String, String, Bool, Int)] = [
        ("emma.chen", "Emma Chen", true, 0),
        ("liam.park", "Liam Park", true, 0),
        ("sofia.martinez", "Sofia Martinez", false, 3),
        ("noah.williams", "Noah Williams", false, 1),
        ("olivia.jones", "Olivia Jones", false, 0),
        ("jake.miller", "Jake Miller", false, 0),
        ("nina.wong", "Nina Wong", false, 2),
        ("carlos.ruiz", "Carlos Ruiz", false, 0),
    ]

    private static func makePosts(trustLevel: TrustLevel) -> [Post] {
        let captions: [String?] = [
            "grinding today", nil, "coffee #3", "focus mode",
            nil, "this spot hits", nil, "deep work vibes",
        ]
        let emojis = ["😍", "🔥", "😂", "💀", "👀", "❤️", "🤌", "😭"]

        let reactionUsers = authorNames.prefix(3).enumerated().map { i, name in
            User(id: UUID(), username: name.0, displayName: name.1, avatarURL: URL(string: "https://picsum.photos/seed/react\(i)/200"), isFriend: name.2, mutualFriendCount: name.3)
        }

        let filteredAuthors: [(String, String, Bool, Int)]
        switch trustLevel {
        case .friends:
            filteredAuthors = authorNames.filter { $0.2 }
        case .friendsOfFriends:
            filteredAuthors = authorNames.filter { $0.2 || $0.3 > 0 }
        case .everyone:
            filteredAuthors = Array(authorNames)
        }

        return filteredAuthors.enumerated().map { index, name in
            let author = User(
                id: UUID(),
                username: name.0,
                displayName: name.1,
                avatarURL: URL(string: "https://picsum.photos/seed/locuser\(index)/200"),
                isFriend: name.2,
                mutualFriendCount: name.3
            )

            let reactionCount = Int.random(in: 0...3)
            let reactions = (0..<reactionCount).map { i in
                Reaction(id: UUID(), emoji: emojis[Int.random(in: 0..<emojis.count)], user: reactionUsers[i % reactionUsers.count])
            }

            let postedAt = Date().addingTimeInterval(-Double(index * 8 + Int.random(in: 1...20)) * 60)
            let relationship: TrustLevel = name.2 ? .friends : (name.3 > 0 ? .friendsOfFriends : .everyone)

            let visibleAt: Date?
            if relationship == .everyone {
                visibleAt = postedAt.addingTimeInterval(SafetyConfiguration.postVisibilityDelay)
            } else {
                visibleAt = postedAt
            }

            return Post(
                id: UUID(),
                author: author,
                frontImageURL: URL(string: "https://picsum.photos/seed/loc_front\(index)/1080/1440")!,
                backImageURL: URL(string: "https://picsum.photos/seed/loc_back\(index)/1080/1440")!,
                caption: captions[index % captions.count],
                location: "SoMa District",
                postedAt: postedAt,
                lateBy: index % 4 == 0 ? Double(Int.random(in: 1...4)) * 3600 : nil,
                reactions: reactions,
                commentCount: Int.random(in: 0...8),
                relationshipToViewer: relationship,
                visibleAt: visibleAt
            )
        }
    }

    private static func makeNearbyLocations(near center: CLLocationCoordinate2D) -> [Location] {
        let places: [(String, String, Double, Double, Int, Int, Int, Int)] = [
            ("SoMa District", "South of Market", 0.0, 0.0, 0, 8, 2, 3),
            ("Mission District", "The Mission", 0.003, 0.002, 4, 5, 1, 2),
            ("Marina District", "Marina Area", -0.005, 0.004, 8, 12, 0, 1),
            ("Hayes Valley", "Hayes Valley", 0.008, -0.003, 12, 3, 1, 0),
            ("Nob Hill", "Nob Hill Area", -0.010, 0.008, 15, 7, 0, 2),
            ("Dolores Park Area", "Castro/Mission", 0.012, -0.006, 18, 21, 3, 5),
            ("Financial District", "FiDi", -0.002, 0.010, 6, 4, 0, 1),
        ]

        return places.enumerated().map { index, place in
            Location(
                id: UUID(),
                name: place.0,
                imageURL: URL(string: "https://picsum.photos/seed/place\(index)/800/450"),
                coordinate: CLLocationCoordinate2D(latitude: center.latitude + place.2, longitude: center.longitude + place.3),
                area: place.1,
                walkingMinutes: place.4,
                peopleCount: place.5,
                friendCount: place.6,
                friendsOfFriendsCount: place.7
            )
        }
    }
}
