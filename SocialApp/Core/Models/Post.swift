import Foundation

struct Post: Identifiable, Hashable, Sendable {
    let id: UUID
    let author: User
    let frontImageURL: URL
    let backImageURL: URL
    let caption: String?
    let location: String?
    let postedAt: Date
    let lateBy: TimeInterval?
    let reactions: [Reaction]
    let commentCount: Int
    let relationshipToViewer: TrustLevel
    let visibleAt: Date?

    var isLate: Bool { lateBy != nil }

    var isDelayed: Bool {
        guard let visibleAt else { return false }
        return visibleAt > postedAt
    }

    var delayDuration: TimeInterval? {
        guard let visibleAt else { return nil }
        return visibleAt.timeIntervalSince(postedAt)
    }
}

struct User: Identifiable, Hashable, Sendable {
    let id: UUID
    let username: String
    let displayName: String
    let avatarURL: URL?
    let isFriend: Bool
    let mutualFriendCount: Int

    init(id: UUID, username: String, displayName: String, avatarURL: URL?, isFriend: Bool = false, mutualFriendCount: Int = 0) {
        self.id = id
        self.username = username
        self.displayName = displayName
        self.avatarURL = avatarURL
        self.isFriend = isFriend
        self.mutualFriendCount = mutualFriendCount
    }
}

struct Reaction: Identifiable, Hashable, Sendable {
    let id: UUID
    let emoji: String
    let user: User
}
