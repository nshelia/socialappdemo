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

    var isLate: Bool { lateBy != nil }
}

struct User: Identifiable, Hashable, Sendable {
    let id: UUID
    let username: String
    let displayName: String
    let avatarURL: URL?
}

struct Reaction: Identifiable, Hashable, Sendable {
    let id: UUID
    let emoji: String
    let user: User
}
