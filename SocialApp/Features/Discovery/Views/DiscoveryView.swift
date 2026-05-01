import SwiftUI

struct DiscoveryView: View {
    @State private var searchText = ""

    private let posts: [Post]
    private let columns = [
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2),
    ]

    init() {
        self.posts = MockDataService.shared.posts.shuffled()
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 2) {
                    ForEach(posts) { post in
                        gridCell(for: post)
                    }
                }
            }
            .navigationTitle("Discovery")
            .searchable(text: $searchText, prompt: "Search people")
        }
    }

    private func gridCell(for post: Post) -> some View {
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

#Preview {
    DiscoveryView()
}
