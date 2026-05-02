import SwiftUI

struct ProfileView: View {
    private var user: User { MockDataService.shared.currentUser }
    private var posts: [Post] { MockDataService.shared.posts }
    private var friendCount: Int { MockDataService.shared.friends.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppTheme.Spacing.xxl) {
                    profileHeader
                    statsRow
                    memoryGrid
                }
                .padding(.vertical, AppTheme.Spacing.lg)
            }
            .navigationTitle("Profile")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Settings", systemImage: "gearshape") {}
                }
            }
        }
    }

    private var profileHeader: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            AvatarView(url: user.avatarURL, size: 80)

            VStack(spacing: AppTheme.Spacing.xxs) {
                Text(user.displayName)
                    .font(AppTheme.Typography.title)
                Text("@\(user.username)")
                    .font(AppTheme.Typography.body)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var statsRow: some View {
        HStack(spacing: 0) {
            StatItem(value: "\(posts.count)", label: "Posts")
            StatItem(value: "\(friendCount)", label: "Friends")
            StatItem(value: "142", label: "Streaks")
        }
        .padding(.horizontal, AppTheme.Spacing.screenHorizontal)
    }

    private var memoryGrid: some View {
        let columns = [
            GridItem(.flexible(), spacing: AppTheme.Spacing.xxxs),
            GridItem(.flexible(), spacing: AppTheme.Spacing.xxxs),
            GridItem(.flexible(), spacing: AppTheme.Spacing.xxxs),
        ]

        return VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            Text("Memories")
                .font(AppTheme.Typography.headline)
                .padding(.horizontal, AppTheme.Spacing.screenHorizontal)

            LazyVGrid(columns: columns, spacing: AppTheme.Spacing.xxxs) {
                ForEach(posts) { post in
                    CachedAsyncImage(url: post.frontImageURL) { phase in
                        if case .success(let image) = phase {
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(minHeight: 130)
                                .clipped()
                        } else {
                            Rectangle()
                                .fill(.quaternary)
                                .frame(minHeight: 130)
                        }
                    }
                    .accessibilityLabel("Memory from \(post.postedAt.timeAgoShort)")
                }
            }
        }
    }
}

private struct StatItem: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: AppTheme.Spacing.xxxs) {
            Text(value)
                .font(AppTheme.Typography.headline)
            Text(label)
                .font(AppTheme.Typography.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(value) \(label)")
    }
}

#Preview {
    ProfileView()
}
