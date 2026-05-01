import SwiftUI

struct ChatListView: View {
    private let conversations = MockDataService.shared.conversations

    var body: some View {
        NavigationStack {
            List(conversations) { conversation in
                ChatRow(conversation: conversation)
            }
            .listStyle(.plain)
            .navigationTitle("Messages")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("New Message", systemImage: "square.and.pencil") {}
                }
            }
        }
    }
}

private struct ChatRow: View {
    let conversation: Conversation

    var body: some View {
        HStack(spacing: 12) {
            avatarWithIndicator

            VStack(alignment: .leading, spacing: 2) {
                Text(conversation.participant.displayName)
                    .font(.subheadline.weight(.semibold))

                Text(conversation.lastMessage)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(conversation.lastMessageAt.timeAgoShort)
                    .font(.caption)
                    .foregroundStyle(.tertiary)

                if conversation.unreadCount > 0 {
                    Text("\(conversation.unreadCount)")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(minWidth: 20, minHeight: 20)
                        .background(.primary, in: Circle())
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var avatarWithIndicator: some View {
        ZStack(alignment: .bottomTrailing) {
            AvatarView(url: conversation.participant.avatarURL, size: 48)

            if conversation.hasNewPost {
                Circle()
                    .fill(.primary)
                    .frame(width: 12, height: 12)
                    .overlay(Circle().stroke(.background, lineWidth: 2))
            }
        }
    }
}

#Preview {
    ChatListView()
}
