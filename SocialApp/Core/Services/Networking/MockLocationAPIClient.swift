import Foundation
import CoreLocation

struct MockLocationAPIClient: LocationAPIClient {
    func fetchCurrentLocationFeed(coordinate: CLLocationCoordinate2D) async throws -> LocationFeed? {
        try await Task.sleep(for: .seconds(0.8))

        let locationUsers = Self.makeLocationUsers()
        let posts = locationUsers.compactMap(\.latestPost)

        let location = Location(
            id: UUID(),
            name: "WeWork Coworking",
            imageURL: URL(string: "https://picsum.photos/seed/cowork/800/450"),
            coordinate: coordinate,
            address: "123 Market St, San Francisco",
            walkingMinutes: 0
        )

        return LocationFeed(
            id: UUID(),
            location: location,
            users: locationUsers,
            posts: posts
        )
    }

    func fetchNearbyLocations(coordinate: CLLocationCoordinate2D) async throws -> [Location] {
        try await Task.sleep(for: .seconds(0.8))
        return Self.makeNearbyLocations(near: coordinate)
    }
}

// MARK: - Data Generators

extension MockLocationAPIClient {
    private static let friendNames: [(String, String)] = [
        ("emma.chen", "Emma Chen"),
        ("liam.park", "Liam Park"),
        ("sofia.martinez", "Sofia Martinez"),
        ("noah.williams", "Noah Williams"),
        ("olivia.jones", "Olivia Jones"),
    ]

    private static let strangerNames: [(String, String)] = [
        ("jake.miller", "Jake Miller"),
        ("nina.wong", "Nina Wong"),
        ("carlos.ruiz", "Carlos Ruiz"),
    ]

    private static func makeLocationUsers() -> [LocationUser] {
        var users: [LocationUser] = []

        for (index, name) in friendNames.enumerated() {
            let user = User(
                id: UUID(),
                username: name.0,
                displayName: name.1,
                avatarURL: URL(string: "https://picsum.photos/seed/locuser\(index)/200")
            )
            users.append(LocationUser(id: UUID(), user: user, isFriend: true, latestPost: makePost(for: user, index: index)))
        }

        for (index, name) in strangerNames.enumerated() {
            let user = User(
                id: UUID(),
                username: name.0,
                displayName: name.1,
                avatarURL: URL(string: "https://picsum.photos/seed/stranger\(index)/200")
            )
            users.append(LocationUser(id: UUID(), user: user, isFriend: false, latestPost: makePost(for: user, index: index + 10)))
        }

        return users.shuffled()
    }

    private static func makePost(for author: User, index: Int) -> Post {
        let captions: [String?] = [
            "grinding today", nil, "coffee #3", "focus mode",
            nil, "this spot hits", nil, "deep work vibes",
        ]
        let emojis = ["😍", "🔥", "😂", "💀", "👀", "❤️", "🤌", "😭"]

        let reactionUsers = friendNames.prefix(3).enumerated().map { i, name in
            User(id: UUID(), username: name.0, displayName: name.1, avatarURL: URL(string: "https://picsum.photos/seed/react\(i)/200"))
        }

        let reactionCount = Int.random(in: 0...3)
        let reactions = (0..<reactionCount).map { i in
            Reaction(id: UUID(), emoji: emojis[Int.random(in: 0..<emojis.count)], user: reactionUsers[i % reactionUsers.count])
        }

        return Post(
            id: UUID(),
            author: author,
            frontImageURL: URL(string: "https://picsum.photos/seed/loc_front\(index)/1080/1440")!,
            backImageURL: URL(string: "https://picsum.photos/seed/loc_back\(index)/1080/1440")!,
            caption: captions[index % captions.count],
            location: "WeWork Coworking",
            postedAt: Date().addingTimeInterval(-Double(index * 8 + Int.random(in: 1...20)) * 60),
            lateBy: index % 4 == 0 ? Double(Int.random(in: 1...4)) * 3600 : nil,
            reactions: reactions,
            commentCount: Int.random(in: 0...8)
        )
    }

    private static func makeNearbyLocations(near center: CLLocationCoordinate2D) -> [Location] {
        let places: [(String, String, Double, Double, Int)] = [
            ("The Mill Coffee", "736 Divisadero St", 0.003, 0.002, 4),
            ("Barry's Fitness", "1840 Market St", -0.005, 0.004, 8),
            ("Tartine Bakery", "600 Guerrero St", 0.008, -0.003, 12),
            ("Public Library", "100 Larkin St", -0.010, 0.008, 15),
            ("Dolores Park", "19th & Dolores St", 0.012, -0.006, 18),
            ("Blue Bottle Coffee", "315 Linden St", -0.002, 0.010, 6),
        ]

        return places.enumerated().map { index, place in
            Location(
                id: UUID(),
                name: place.0,
                imageURL: URL(string: "https://picsum.photos/seed/place\(index)/800/450"),
                coordinate: CLLocationCoordinate2D(latitude: center.latitude + place.2, longitude: center.longitude + place.3),
                address: place.1,
                walkingMinutes: place.4
            )
        }
    }
}
