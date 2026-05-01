import SwiftUI

struct HomeFeedView: View {
    @Bindable var router: AppRouter
    @State private var showTabs = true

    private let posts = MockDataService.shared.posts

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(posts) { post in
                    PostCardView(post: post)
                }
            }
            .padding(.vertical, 8)
        }
        .onScrollGeometryChange(for: Bool.self) { geometry in
            geometry.contentOffset.y + geometry.contentInsets.top > 10
        } action: { _, scrolledPastThreshold in
            withAnimation(.easeInOut(duration: 0.2)) {
                showTabs = !scrolledPastThreshold
            }
        }
        .safeAreaInset(edge: .top) {
            FeedHeaderView(router: router, showTabs: showTabs)
        }
    }
}

// MARK: - Header

private struct FeedHeaderView: View {
    @Bindable var router: AppRouter
    var showTabs: Bool

    var body: some View {
        VStack(spacing: 0) {
            titleRow
                .padding(.top, 4)
                .padding(.bottom, showTabs ? 20 : 8)

            if showTabs {
                filterRow
                    .padding(.bottom, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .padding(.horizontal, 16)
        .clipped()
    }

    private var titleRow: some View {
        ZStack {
            Text("SocialApp.")
                .font(.title2.weight(.black))

            HStack {
                Spacer()

                GlassEffectContainer(spacing: 0) {
                    HStack(spacing: 0) {
                        Button {} label: {
                            Image(systemName: "paperplane.fill")
                                .font(.subheadline.weight(.semibold))
                                .frame(width: 40, height: 36)
                        }

                        Button {} label: {
                            Image(systemName: "bell.fill")
                                .font(.subheadline.weight(.semibold))
                                .frame(width: 40, height: 36)
                        }
                    }
                    .foregroundStyle(.primary)
                    .glassEffect(.regular.interactive(), in: .capsule)
                }
                .opacity(showTabs ? 1 : 0)
            }
        }
    }

    private var filterRow: some View {
        HStack(spacing: 24) {
            ForEach(AppRouter.FeedFilter.allCases) { filter in
                Button {
                    withAnimation(.snappy(duration: 0.2)) {
                        router.selectedFeedFilter = filter
                    }
                } label: {
                    Text(filter.rawValue)
                        .font(.subheadline.weight(
                            router.selectedFeedFilter == filter ? .bold : .regular
                        ))
                        .foregroundStyle(
                            router.selectedFeedFilter == filter ? .primary : .secondary
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    HomeFeedView(router: AppRouter())
}
