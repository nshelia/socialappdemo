import SwiftUI

struct DiscoveryView: View {
    @State private var searchText = ""

    private var posts: [Post] { MockDataService.shared.posts.sorted { $0.postedAt > $1.postedAt } }
    private let columns = [
        GridItem(.flexible(), spacing: AppTheme.Spacing.xxxs),
        GridItem(.flexible(), spacing: AppTheme.Spacing.xxxs),
        GridItem(.flexible(), spacing: AppTheme.Spacing.xxxs),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: AppTheme.Spacing.xxxs) {
                    ForEach(posts) { post in
                        gridCell(for: post)
                    }
                }
            }
            .navigationTitle("Discovery")
            .searchable(text: $searchText, prompt: "Search people")
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private func gridCell(for post: Post) -> some View {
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
        .accessibilityLabel("Post by \(post.author.displayName)")
    }
}

#Preview {
    DiscoveryView()
}
