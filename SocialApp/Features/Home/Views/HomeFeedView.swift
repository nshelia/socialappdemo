import SwiftUI

struct HomeFeedView: View {
    @Bindable var router: AppRouter
    var permissionManager: LocationPermissionManager
    @State private var showTabs = true
    @State private var showMessages = false
    @State private var scrollPosition = ScrollPosition()
    @State private var scrollToTopTrigger = false

    private var posts: [Post] { MockDataService.shared.posts }

    var body: some View {
        NavigationStack {
            ZStack {
                if router.selectedFeedFilter == .nearby {
                    LocationFeedView(router: router, permissionManager: permissionManager, showTabs: $showTabs, scrollToTopTrigger: $scrollToTopTrigger)
                        .safeAreaInset(edge: .top) {
                            FeedHeaderView(router: router, showTabs: showTabs) {
                                showMessages = true
                            } onFilterTap: {
                                scrollToTopTrigger.toggle()
                            }
                        }
                } else {
                    ScrollView {
                        LazyVStack(spacing: AppTheme.Spacing.lg) {
                            ForEach(posts) { post in
                                PostCardView(post: post)
                            }
                        }
                        .padding(.vertical, AppTheme.Spacing.sm)
                    }
                    .scrollPosition($scrollPosition)
                    .scrollHidesContent(isVisible: $showTabs)
                    .safeAreaInset(edge: .top) {
                        FeedHeaderView(router: router, showTabs: showTabs) {
                            showMessages = true
                        } onFilterTap: {
                            scrollToTopTrigger.toggle()
                        }
                    }
                    .onChange(of: scrollToTopTrigger) {
                        withAnimation(.snappy(duration: 0.3)) {
                            scrollPosition.scrollTo(edge: .top)
                        }
                    }
                }
            }
            .onChange(of: router.selectedFeedFilter) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showTabs = true
                }
                scrollToTopTrigger.toggle()
            }
            .navigationDestination(isPresented: $showMessages) {
                MessagesListView()
            }
        }
    }
}

// MARK: - Header

private struct FeedHeaderView: View {
    @Bindable var router: AppRouter
    var showTabs: Bool
    var onMessagesTap: () -> Void
    var onFilterTap: () -> Void

    @State private var headerHeight: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            titleRow
                .padding(.top, AppTheme.Spacing.xxs)
                .padding(.bottom, AppTheme.Spacing.xl)

            filterRow
                .padding(.bottom, AppTheme.Spacing.sm)
                .opacity(showTabs ? 1 : 0)
                .offset(y: showTabs ? 0 : -10)
        }
        .padding(.horizontal, AppTheme.Spacing.screenHorizontal)
        .background {
            GeometryReader { geo in
                Color.clear.onAppear { headerHeight = geo.size.height }
            }
        }
        .frame(height: headerHeight > 0 ? headerHeight : nil)
    }

    private var titleRow: some View {
        ZStack {
            Text("SocialApp.")
                .font(AppTheme.Typography.largeTitle)

            HStack {
                Spacer()

                GlassEffectContainer(spacing: 0) {
                    HStack(spacing: 0) {
                        Button(action: onMessagesTap) {
                            Image(systemName: "paperplane.fill")
                                .font(AppTheme.Typography.bodyEmphasis)
                                .frame(width: AppTheme.Spacing.huge, height: 36)
                        }
                        .accessibilityLabel("Messages")

                        Button {} label: {
                            Image(systemName: "bell.fill")
                                .font(AppTheme.Typography.bodyEmphasis)
                                .frame(width: AppTheme.Spacing.huge, height: 36)
                        }
                        .accessibilityLabel("Notifications")
                    }
                    .foregroundStyle(.primary)
                    .glassEffect(.regular.interactive(), in: .capsule)
                }
                .opacity(showTabs ? 1 : 0)
            }
        }
    }

    private var filterRow: some View {
        HStack(spacing: AppTheme.Spacing.xxl) {
            ForEach(AppRouter.FeedFilter.allCases) { filter in
                Button {
                    if router.selectedFeedFilter == filter {
                        onFilterTap()
                    } else {
                        withAnimation(.snappy(duration: 0.2)) {
                            router.selectedFeedFilter = filter
                        }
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
                .accessibilityAddTraits(router.selectedFeedFilter == filter ? .isSelected : [])
            }
        }
    }
}

#Preview {
    HomeFeedView(router: AppRouter(), permissionManager: LocationPermissionManager())
}
