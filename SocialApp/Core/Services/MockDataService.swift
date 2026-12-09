import Foundation

@MainActor
final class MockDataService {
    static let shared = MockDataService()

    let currentUser: User
    let friends: [User]
    let posts: [Post]
    let conversations: [Conversation]

    private init() {
        let currentUser = User(
            id: UUID(),
            username: "alex.rivers",
            displayName: "Alex Rivers",
            avatarURL: URL(string: "https://picsum.photos/seed/me/200")
        )
        self.currentUser = currentUser

        let friends = Self.makeFriends()
        self.friends = friends
        self.posts = Self.makePosts(friends: friends)
        self.conversations = Self.makeConversations(friends: friends)
    }

    private static func makeFriends() -> [User] {
        let names = [
            ("emma.chen", "Emma Chen"),
            ("liam.park", "Liam Park"),
            ("sofia.martinez", "Sofia Martinez"),
            ("noah.williams", "Noah Williams"),
            ("olivia.jones", "Olivia Jones"),
            ("marcus.lee", "Marcus Lee"),
            ("chloe.davis", "Chloé Davis"),
            ("aiden.taylor", "Aiden Taylor"),
            ("mia.anderson", "Mia Anderson"),
            ("ethan.brown", "Ethan Brown"),
        ]
        return names.enumerated().map { index, name in
            User(
                id: UUID(),
                username: name.0,
                displayName: name.1,
                avatarURL: URL(string: "https://picsum.photos/seed/user\(index)/200")
            )
        }
    }

    private static func makePosts(friends: [User]) -> [Post] {
        let captions: [String?] = [
            "vibes today", nil, "no thoughts head empty",
            "caught in 4k", nil, "golden hour hits different",
            nil, "Monday energy", "adventures await", nil,
        ]
        let locations: [String?] = [
            "Paris, France", nil, "Brooklyn, NY",
            "Tokyo, Japan", "London, UK", nil,
            "Barcelona, Spain", nil, "Berlin, Germany", "Los Angeles, CA",
        ]
        let emojis = ["😍", "🔥", "😂", "💀", "👀", "❤️", "🤌", "😭"]

        return friends.enumerated().map { index, friend in
            let minutesAgo = Double(index * 12 + Int.random(in: 1...30))
            let reactionCount = Int.random(in: 0...4)
            let reactions = (0..<reactionCount).map { i in
                Reaction(
                    id: UUID(),
                    emoji: emojis[Int.random(in: 0..<emojis.count)],
                    user: friends[(index + i + 1) % friends.count]
                )
            }

            let postedAt = Date().addingTimeInterval(-minutesAgo * 60)
            return Post(
                id: UUID(),
                author: friend,
                frontImageURL: URL(string: "https://picsum.photos/seed/front\(index)/1080/1440")!,
                backImageURL: URL(string: "https://picsum.photos/seed/back\(index)/1080/1440")!,
                caption: captions[index % captions.count],
                location: locations[index % locations.count],
                postedAt: postedAt,
                lateBy: index % 3 == 0 ? Double(Int.random(in: 1...6)) * 3600 : nil,
                reactions: reactions,
                commentCount: Int.random(in: 0...12),
                relationshipToViewer: .friends,
                visibleAt: postedAt
            )
        }
    }

    private static func makeConversations(friends: [User]) -> [Conversation] {
        let messages = [
            "haha that pic", "wanna hang later?", "check this out!",
            "yo where are you??", "sent you a post", "look at this",
            "omg finally posted",
        ]
        return Array(friends.prefix(7)).enumerated().map { index, friend in
            Conversation(
                id: UUID(),
                participant: friend,
                lastMessage: messages[index % messages.count],
                lastMessageAt: Date().addingTimeInterval(-Double(index * 45 + 10) * 60),
                unreadCount: index < 2 ? Int.random(in: 1...3) : 0,
                hasNewPost: index % 2 == 0
            )
        }
    }
}
