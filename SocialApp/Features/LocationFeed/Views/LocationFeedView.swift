import SwiftUI
import MapKit

struct LocationFeedView: View {
    @Bindable var router: AppRouter
    @Binding var showTabs: Bool
    @Binding var scrollToTopTrigger: Bool
    @State private var viewModel: LocationFeedViewModel

    init(router: AppRouter, container: DependencyContainer, showTabs: Binding<Bool>, scrollToTopTrigger: Binding<Bool>) {
        self.router = router
        self._showTabs = showTabs
        self._scrollToTopTrigger = scrollToTopTrigger
        self._viewModel = State(initialValue: LocationFeedViewModel(
            apiClient: container.apiClient,
            permissionManager: container.locationManager,
            safetyService: container.safetyService
        ))
    }

    var body: some View {
        content
            .animation(.snappy(duration: 0.3), value: viewModel.permissionStatus)
            .onChange(of: viewModel.permissionStatus) { _, newStatus in
            if newStatus == .authorized {
                Task { await viewModel.reload() }
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.permissionStatus {
        case .notDetermined:
            StatusView(
                title: "See Who's Nearby",
                message: "Enable location to discover posts\nfrom people at your location",
                actionTitle: "Enable Location"
            ) {
                viewModel.requestPermission()
            }

        case .denied, .restricted:
            StatusView(
                icon: "location.slash.fill",
                title: "Location Access Needed",
                message: "Open Settings to allow location\naccess for nearby content",
                actionTitle: "Open Settings"
            ) {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }

        case .authorized:
            authorizedContent
        }
    }

    @ViewBuilder
    private var authorizedContent: some View {
        switch viewModel.feedState {
        case .idle, .loading:
            ProgressView()
                .tint(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .task { await viewModel.loadFeed() }

        case .loaded(let posts):
            LocationFeedContentView(
                viewModel: viewModel,
                posts: posts,
                currentLocation: viewModel.currentLocation,
                showTabs: $showTabs,
                scrollToTopTrigger: $scrollToTopTrigger,
                nearbyLocations: viewModel.nearbyLocations,
                selectedNearbyLocation: $viewModel.selectedNearbyLocation
            )

        case .empty:
            StatusView(
                icon: "mappin.slash",
                title: "Nothing Happening Here",
                message: viewModel.isMinor
                    ? "None of your friends have posted\nat this location yet."
                    : "No posts at this location yet.\nTry expanding to Friends of Friends.",
                actionTitle: viewModel.isMinor ? "Check Later" : "Browse Nearby"
            ) {
                if !viewModel.isMinor && viewModel.selectedTrustLevel < viewModel.maxTrustLevel {
                    let nextLevel = TrustLevel(rawValue: viewModel.selectedTrustLevel.rawValue + 1) ?? .friendsOfFriends
                    viewModel.selectTrustLevel(nextLevel)
                }
            }

        case .error(let error):
            let locationError = (error as? LocationError) ?? .unknown
            StatusView(
                icon: locationError.icon,
                title: locationError.title,
                message: locationError.userMessage,
                actionTitle: "Try Again"
            ) {
                Task { await viewModel.reload() }
            }
        }
    }
}

// MARK: - Feed Content

private struct LocationFeedContentView: View {
    var viewModel: LocationFeedViewModel
    let posts: [Post]
    let currentLocation: Location?
    @Binding var showTabs: Bool
    @Binding var scrollToTopTrigger: Bool
    let nearbyLocations: [Location]
    @Binding var selectedNearbyLocation: Location?
    @State private var scrollPosition = ScrollPosition()

    var body: some View {
        ScrollView {
            LazyVStack(spacing: AppTheme.Spacing.lg) {
                safetyBanner

                trustLevelPicker

                locationScroller

                if let location = selectedNearbyLocation {
                    NearbyLocationCard(location: location)
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                } else {
                    ForEach(posts) { post in
                        NearbyPostCardView(post: post, viewModel: viewModel)
                            .onAppear {
                                Task { await viewModel.loadMoreIfNeeded(currentPost: post) }
                            }
                    }

                    if viewModel.isLoadingMore {
                        ProgressView()
                            .tint(.secondary)
                            .padding()
                    }
                }
            }
            .padding(.vertical, AppTheme.Spacing.sm)
        }
        .scrollPosition($scrollPosition)
        .animation(.snappy(duration: 0.3), value: selectedNearbyLocation)
        .scrollHidesContent(isVisible: $showTabs)
        .onChange(of: scrollToTopTrigger) {
            withAnimation(.snappy(duration: 0.3)) {
                scrollPosition.scrollTo(edge: .top)
            }
        }
    }

    @ViewBuilder
    private var safetyBanner: some View {
        if let info = viewModel.safetyInfo, viewModel.selectedTrustLevel != .friends {
            HStack(spacing: AppTheme.Spacing.sm) {
                Image(systemName: "shield.checkered")
                    .foregroundStyle(.green)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Safety protections active")
                        .font(AppTheme.Typography.captionEmphasis)
                    Text(safetyDescription(info))
                        .font(AppTheme.Typography.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
            .padding(AppTheme.Spacing.md)
            .background(Color.green.opacity(0.08), in: RoundedRectangle(cornerRadius: AppTheme.Layout.cornerRadiusSmall))
            .padding(.horizontal, AppTheme.Spacing.screenHorizontal)
        }
    }

    private func safetyDescription(_ info: LocationSafetyInfo) -> String {
        var parts: [String] = []
        if info.postsAreDelayed { parts.append(info.delayDescription) }
        if info.locationIsFuzzy { parts.append("area-level location") }
        return parts.joined(separator: " • ")
    }

    private var trustLevelPicker: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            ForEach(viewModel.availableTrustLevels) { level in
                Button {
                    viewModel.selectTrustLevel(level)
                } label: {
                    HStack(spacing: AppTheme.Spacing.xxs) {
                        Image(systemName: iconForTrustLevel(level))
                            .font(.caption2)
                        Text(level.label)
                            .font(AppTheme.Typography.captionEmphasis)
                    }
                    .padding(.horizontal, AppTheme.Spacing.md)
                    .padding(.vertical, AppTheme.Spacing.xs)
                    .background(
                        viewModel.selectedTrustLevel == level
                            ? AnyShapeStyle(.primary.opacity(0.1))
                            : AnyShapeStyle(.clear),
                        in: Capsule()
                    )
                    .overlay(Capsule().stroke(.primary.opacity(0.15), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .padding(.horizontal, AppTheme.Spacing.screenHorizontal)
    }

    private func iconForTrustLevel(_ level: TrustLevel) -> String {
        switch level {
        case .friends: "person.2.fill"
        case .friendsOfFriends: "person.3.fill"
        case .everyone: "globe"
        }
    }

    private var peopleCount: Int? {
        currentLocation?.peopleCount
    }

    private var locationScroller: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppTheme.Spacing.sm) {
                    currentLocationChip
                        .id("current")
                    ForEach(nearbyLocations.filter { $0.id != currentLocation?.id }.prefix(6)) { location in
                        nearbyLocationChip(location)
                            .id(location.id)
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.screenHorizontal)
            }
            .onChange(of: selectedNearbyLocation) { _, newValue in
                withAnimation(.snappy(duration: 0.3)) {
                    if let location = newValue {
                        proxy.scrollTo(location.id, anchor: .center)
                    } else {
                        proxy.scrollTo("current", anchor: .center)
                    }
                }
            }
        }
    }

    private var currentLocationChip: some View {
        Button {
            selectedNearbyLocation = nil
        } label: {
            HStack(spacing: AppTheme.Spacing.xs) {
                Text(currentLocation?.name ?? "Current Area")
                    .font(AppTheme.Typography.bodyEmphasis)
                    .lineLimit(1)

                if let location = currentLocation {
                    friendCountBadge(location)
                }
            }
            .padding(.horizontal, AppTheme.Spacing.md)
            .padding(.vertical, AppTheme.Spacing.sm)
            .background(selectedNearbyLocation == nil ? AnyShapeStyle(.primary.opacity(0.1)) : AnyShapeStyle(.clear), in: Capsule())
            .overlay(Capsule().stroke(.primary.opacity(0.15), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func friendCountBadge(_ location: Location) -> some View {
        if location.friendCount > 0 {
            Text("\(location.friendCount) \(location.friendCount == 1 ? "friend" : "friends")")
                .font(AppTheme.Typography.captionEmphasis)
                .foregroundStyle(AppTheme.Colors.friendIndicator)
                .padding(.horizontal, AppTheme.Spacing.sm)
                .padding(.vertical, 2)
                .background(AppTheme.Colors.friendIndicator.opacity(0.15), in: Capsule())
        } else if let count = location.peopleCount, count > 0 {
            Text("\(count) \(count == 1 ? "person" : "people")")
                .font(AppTheme.Typography.captionEmphasis)
                .foregroundStyle(.secondary)
                .padding(.horizontal, AppTheme.Spacing.sm)
                .padding(.vertical, 2)
                .background(Color.secondary.opacity(0.1), in: Capsule())
        }
    }

    private func nearbyLocationChip(_ location: Location) -> some View {
        Button {
            if selectedNearbyLocation?.id == location.id {
                selectedNearbyLocation = nil
            } else {
                selectedNearbyLocation = location
            }
        } label: {
            HStack(spacing: AppTheme.Spacing.xxs) {
                Text(location.name)
                    .font(AppTheme.Typography.body)
                    .lineLimit(1)

                if location.friendCount > 0 {
                    Circle()
                        .fill(AppTheme.Colors.friendIndicator)
                        .frame(width: 6, height: 6)
                }
            }
            .padding(.horizontal, AppTheme.Spacing.md)
            .padding(.vertical, AppTheme.Spacing.sm)
            .background(selectedNearbyLocation?.id == location.id ? AnyShapeStyle(.primary.opacity(0.1)) : AnyShapeStyle(.clear), in: Capsule())
            .overlay(Capsule().stroke(.primary.opacity(0.15), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Nearby Post Card (with safety controls)

private struct NearbyPostCardView: View {
    let post: Post
    var viewModel: LocationFeedViewModel
    @State private var showReportSheet = false
    @State private var showBlockConfirmation = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            postHeader
            PostCardView(post: post)
            relationshipIndicator
        }
        .confirmationDialog("Report Post", isPresented: $showReportSheet) {
            ForEach(ReportReason.allCases, id: \.self) { reason in
                Button(reason.rawValue.capitalized) {
                    Task { await viewModel.reportPost(post, reason: reason) }
                }
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert("Block \(post.author.displayName)?", isPresented: $showBlockConfirmation) {
            Button("Block", role: .destructive) {
                Task { await viewModel.blockUser(post.author) }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("You won't see their posts in Nearby anymore.")
        }
    }

    private var postHeader: some View {
        HStack {
            Spacer()
            Menu {
                Button(role: .destructive) {
                    showReportSheet = true
                } label: {
                    Label("Report", systemImage: "exclamationmark.shield")
                }

                Button(role: .destructive) {
                    showBlockConfirmation = true
                } label: {
                    Label("Block User", systemImage: "person.slash")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundStyle(.secondary)
                    .frame(width: AppTheme.Spacing.xxxl, height: AppTheme.Spacing.xxxl)
            }
        }
        .padding(.horizontal, AppTheme.Spacing.screenHorizontal)
    }

    @ViewBuilder
    private var relationshipIndicator: some View {
        HStack(spacing: AppTheme.Spacing.xxs) {
            switch post.relationshipToViewer {
            case .friends:
                Image(systemName: "person.fill.checkmark")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.Colors.friendIndicator)
                Text("Friend")
                    .font(AppTheme.Typography.caption)
                    .foregroundStyle(AppTheme.Colors.friendIndicator)
            case .friendsOfFriends:
                Image(systemName: "person.2")
                    .font(.caption2)
                    .foregroundStyle(.orange)
                Text("\(post.author.mutualFriendCount) mutual \(post.author.mutualFriendCount == 1 ? "friend" : "friends")")
                    .font(AppTheme.Typography.caption)
                    .foregroundStyle(.orange)
            case .everyone:
                if post.isDelayed {
                    Image(systemName: "clock")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text("Posted \(Int((post.delayDuration ?? 0) / 3600))h ago")
                        .font(AppTheme.Typography.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()
        }
        .padding(.horizontal, AppTheme.Spacing.screenHorizontal)
        .padding(.top, AppTheme.Spacing.xxs)
    }
}

// MARK: - Nearby Location Card

private struct NearbyLocationCard: View {
    let location: Location

    var body: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            CachedAsyncImage(url: location.imageURL) { phase in
                if case .success(let image) = phase {
                    image
                        .resizable()
                        .scaledToFill()
                } else {
                    Rectangle()
                        .fill(.quaternary)
                        .overlay { ProgressView().tint(.secondary) }
                }
            }
            .frame(maxWidth: .infinity)
            .aspectRatio(16/9, contentMode: .fill)
            .clipped()

            Text(location.name)
                .font(AppTheme.Typography.title)

            Text(location.area)
                .font(AppTheme.Typography.body)
                .foregroundStyle(.secondary)

            if location.friendCount > 0 {
                Label("\(location.friendCount) \(location.friendCount == 1 ? "friend" : "friends") nearby", systemImage: "person.2.fill")
                    .font(AppTheme.Typography.bodyEmphasis)
                    .foregroundStyle(AppTheme.Colors.friendIndicator)
            }

            Text("\(location.walkingMinutes) min away")
                .font(AppTheme.Typography.body)
                .foregroundStyle(.secondary)

            Button {
                openInMaps()
            } label: {
                Text("Open in Maps")
                    .font(AppTheme.Typography.bodyEmphasis)
                    .foregroundStyle(AppTheme.Colors.onButtonPrimary)
                    .frame(maxWidth: 220)
                    .padding(.vertical, AppTheme.Spacing.md)
                    .background(AppTheme.Colors.buttonPrimary, in: Capsule())
            }
        }
        .padding(.horizontal, AppTheme.Spacing.screenHorizontal)
    }

    private func openInMaps() {
        let placemark = MKPlacemark(coordinate: location.coordinate)
        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = location.name
        mapItem.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeWalking
        ])
    }
}

// MARK: - Reusable Status View

private struct StatusView: View {
    var icon: String? = nil
    let title: String
    let message: String
    let actionTitle: String
    let action: () -> Void

    var body: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 44))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }

            VStack(spacing: AppTheme.Spacing.sm) {
                Text(title)
                    .font(AppTheme.Typography.title)

                Text(message)
                    .font(AppTheme.Typography.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button(action: action) {
                Text(actionTitle)
                    .font(AppTheme.Typography.bodyEmphasis)
                    .foregroundStyle(AppTheme.Colors.onButtonPrimary)
                    .frame(maxWidth: 220)
                    .padding(.vertical, AppTheme.Spacing.md)
                    .background(AppTheme.Colors.buttonPrimary, in: Capsule())
            }
        }
        .padding(.vertical, AppTheme.Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    LocationFeedView(router: AppRouter(), container: DependencyContainer(), showTabs: .constant(true), scrollToTopTrigger: .constant(false))
}
