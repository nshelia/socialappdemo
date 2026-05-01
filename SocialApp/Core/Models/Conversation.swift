import Foundation

struct Conversation: Identifiable, Hashable, Sendable {
    let id: UUID
    let participant: User
    let lastMessage: String
    let lastMessageAt: Date
    let unreadCount: Int
    let hasNewPost: Bool
}
