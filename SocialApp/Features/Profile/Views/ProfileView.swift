import SwiftUI

struct ProfileView: View {
    private let user = MockDataService.shared.currentUser
    private let posts = MockDataService.shared.posts
    private let friendCount = MockDataService.shared.friends.count

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    profileHeader
                    statsRow
                    memoryGrid
                }
                .padding(.vertical, 16)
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
        VStack(spacing: 12) {
            AvatarView(url: user.avatarURL, size: 80)

            VStack(spacing: 4) {
                Text(user.displayName)
                    .font(.title3.weight(.semibold))
                Text("@\(user.username)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var statsRow: some View {
        HStack(spacing: 0) {
            StatItem(value: "\(posts.count)", label: "Posts")
            StatItem(value: "\(friendCount)", label: "Friends")
            StatItem(value: "142", label: "Streaks")
        }
        .padding(.horizontal, 16)
    }

    private var memoryGrid: some View {
        let columns = [
            GridItem(.flexible(), spacing: 2),
            GridItem(.flexible(), spacing: 2),
            GridItem(.flexible(), spacing: 2),
        ]

        return LazyVGrid(columns: columns, spacing: 2) {
            ForEach(posts) { post in
                AsyncImage(url: post.frontImageURL) { phase in
                    if let image = phase.image {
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
            }
        }
    }
}

private struct StatItem: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.headline)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ProfileView()
}
