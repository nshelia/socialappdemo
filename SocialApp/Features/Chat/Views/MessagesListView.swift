import SwiftUI

struct MessagesListView: View {
    private var conversations: [Conversation] { MockDataService.shared.conversations }

    var body: some View {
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

private struct ChatRow: View {
    let conversation: Conversation

    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            avatarWithIndicator

            VStack(alignment: .leading, spacing: AppTheme.Spacing.xxxs) {
                Text(conversation.participant.displayName)
                    .font(AppTheme.Typography.bodyEmphasis)

                Text(conversation.lastMessage)
                    .font(AppTheme.Typography.body)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: AppTheme.Spacing.xxs) {
                Text(conversation.lastMessageAt.timeAgoShort)
                    .font(AppTheme.Typography.caption)
                    .foregroundStyle(.tertiary)

                if conversation.unreadCount > 0 {
                    Text("\(conversation.unreadCount)")
                        .font(AppTheme.Typography.badgeBold)
                        .foregroundStyle(.background)
                        .frame(minWidth: 20, minHeight: 20)
                        .background(.primary, in: Circle())
                }
            }
        }
        .padding(.vertical, AppTheme.Spacing.xxs)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(rowAccessibilityLabel)
    }

    private var avatarWithIndicator: some View {
        ZStack(alignment: .bottomTrailing) {
            AvatarView(url: conversation.participant.avatarURL, size: 48)

            if conversation.hasNewPost {
                Circle()
                    .fill(.primary)
                    .frame(width: AppTheme.Spacing.md, height: AppTheme.Spacing.md)
                    .overlay(Circle().stroke(.background, lineWidth: 2))
                    .accessibilityLabel("New post available")
            }
        }
    }

    private var rowAccessibilityLabel: String {
        var label = "\(conversation.participant.displayName), \(conversation.lastMessage)"
        if conversation.unreadCount > 0 {
            label += ", \(conversation.unreadCount) unread"
        }
        if conversation.hasNewPost {
            label += ", new post"
        }
        return label
    }
}

#Preview {
    NavigationStack {
        MessagesListView()
    }
}
