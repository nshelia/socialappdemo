import Foundation
import CoreLocation

struct MockLocationAPIClient: LocationAPIClient {
    func fetchLocationPosts(locationId: UUID) async throws -> [Post] {
        try await Task.sleep(for: .seconds(0.8))
        return Self.makePosts()
    }

    func fetchNearbyLocations(coordinate: CLLocationCoordinate2D) async throws -> [Location] {
        try await Task.sleep(for: .seconds(0.8))
        return Self.makeNearbyLocations(near: coordinate)
    }
}

// MARK: - Data Generators

extension MockLocationAPIClient {
    private static let authorNames: [(String, String)] = [
        ("emma.chen", "Emma Chen"),
        ("liam.park", "Liam Park"),
        ("sofia.martinez", "Sofia Martinez"),
        ("noah.williams", "Noah Williams"),
        ("olivia.jones", "Olivia Jones"),
        ("jake.miller", "Jake Miller"),
        ("nina.wong", "Nina Wong"),
        ("carlos.ruiz", "Carlos Ruiz"),
    ]

    private static func makePosts() -> [Post] {
        let captions: [String?] = [
            "grinding today", nil, "coffee #3", "focus mode",
            nil, "this spot hits", nil, "deep work vibes",
        ]
        let emojis = ["😍", "🔥", "😂", "💀", "👀", "❤️", "🤌", "😭"]

        let reactionUsers = authorNames.prefix(3).enumerated().map { i, name in
            User(id: UUID(), username: name.0, displayName: name.1, avatarURL: URL(string: "https://picsum.photos/seed/react\(i)/200"))
        }

        return authorNames.enumerated().map { index, name in
            let author = User(
                id: UUID(),
                username: name.0,
                displayName: name.1,
                avatarURL: URL(string: "https://picsum.photos/seed/locuser\(index)/200")
            )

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
    }

    private static func makeNearbyLocations(near center: CLLocationCoordinate2D) -> [Location] {
        let places: [(String, String, Double, Double, Int, Int)] = [
            ("WeWork Coworking", "123 Market St", 0.0, 0.0, 0, 8),
            ("The Mill Coffee", "736 Divisadero St", 0.003, 0.002, 4, 5),
            ("Barry's Fitness", "1840 Market St", -0.005, 0.004, 8, 12),
            ("Tartine Bakery", "600 Guerrero St", 0.008, -0.003, 12, 3),
            ("Public Library", "100 Larkin St", -0.010, 0.008, 15, 7),
            ("Dolores Park", "19th & Dolores St", 0.012, -0.006, 18, 21),
            ("Blue Bottle Coffee", "315 Linden St", -0.002, 0.010, 6, 4),
        ]

        return places.enumerated().map { index, place in
            Location(
                id: UUID(),
                name: place.0,
                imageURL: URL(string: "https://picsum.photos/seed/place\(index)/800/450"),
                coordinate: CLLocationCoordinate2D(latitude: center.latitude + place.2, longitude: center.longitude + place.3),
                address: place.1,
                walkingMinutes: place.4,
                peopleCount: place.5
            )
        }
    }
}
