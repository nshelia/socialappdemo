import SwiftUI
import MapKit

struct LocationFeedView: View {
    @Bindable var router: AppRouter
    @Binding var showTabs: Bool
    @Binding var scrollToTopTrigger: Bool
    @State private var viewModel: LocationFeedViewModel

    init(router: AppRouter, permissionManager: LocationPermissionManager, showTabs: Binding<Bool>, scrollToTopTrigger: Binding<Bool>) {
        self.router = router
        self._showTabs = showTabs
        self._scrollToTopTrigger = scrollToTopTrigger
        self._viewModel = State(initialValue: LocationFeedViewModel(permissionManager: permissionManager))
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
                icon: "location.fill",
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

        case .loaded(let feed):
            LocationFeedContentView(
                feed: feed,
                showTabs: $showTabs,
                scrollToTopTrigger: $scrollToTopTrigger,
                nearbyLocations: viewModel.nearbyLocations,
                selectedNearbyLocation: $viewModel.selectedNearbyLocation
            )

        case .empty:
            StatusView(
                icon: "mappin.slash",
                title: "Nothing Happening Here",
                message: "You're not at a recognized location.\nCheck out nearby spots to visit.",
                actionTitle: "Browse Nearby Locations"
            ) {
                router.selectedTab = .memories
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
    let feed: LocationFeed
    @Binding var showTabs: Bool
    @Binding var scrollToTopTrigger: Bool
    let nearbyLocations: [Location]
    @Binding var selectedNearbyLocation: Location?
    @State private var scrollPosition = ScrollPosition()

    var body: some View {
        ScrollView {
            LazyVStack(spacing: AppTheme.Spacing.lg) {
                locationScroller

                if let location = selectedNearbyLocation {
                    NearbyLocationCard(location: location) {
                        selectedNearbyLocation = nil
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
                } else {
                    ForEach(feed.posts) { post in
                        PostCardView(post: post)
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

    private var isAtCurrentLocation: Bool {
        !feed.users.isEmpty
    }

    private var friendCount: Int {
        feed.users.filter(\.isFriend).count
    }

    private var locationScroller: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.sm) {
                currentLocationChip
                ForEach(nearbyLocations.prefix(6)) { location in
                    nearbyLocationChip(location)
                }
            }
            .padding(.horizontal, AppTheme.Spacing.screenHorizontal)
        }
    }

    private var currentLocationChip: some View {
        Button {
            selectedNearbyLocation = nil
        } label: {
            HStack(spacing: AppTheme.Spacing.xs) {
                Text(feed.location.name)
                    .font(AppTheme.Typography.bodyEmphasis)
                    .lineLimit(1)

                if isAtCurrentLocation {
                    if friendCount > 0 {
                        HStack(spacing: AppTheme.Spacing.xxs) {
                            Image(systemName: "person.2.fill")
                                .font(.system(size: 9))
                            Text("\(friendCount)")
                                .font(AppTheme.Typography.captionEmphasis)
                        }
                        .foregroundStyle(AppTheme.Colors.friendIndicator)
                        .padding(.horizontal, AppTheme.Spacing.sm)
                        .padding(.vertical, 2)
                        .background(AppTheme.Colors.friendIndicator.opacity(0.15), in: Capsule())
                    }

}
            }
            .padding(.horizontal, AppTheme.Spacing.md)
            .padding(.vertical, AppTheme.Spacing.sm)
            .background(selectedNearbyLocation == nil ? AnyShapeStyle(.primary.opacity(0.1)) : AnyShapeStyle(.clear), in: Capsule())
            .overlay(Capsule().stroke(.primary.opacity(0.15), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func nearbyLocationChip(_ location: Location) -> some View {
        Button {
            if selectedNearbyLocation?.id == location.id {
                selectedNearbyLocation = nil
            } else {
                selectedNearbyLocation = location
            }
        } label: {
            Text(location.name)
                .font(AppTheme.Typography.body)
                .lineLimit(1)
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.vertical, AppTheme.Spacing.sm)
                .background(selectedNearbyLocation?.id == location.id ? AnyShapeStyle(.primary.opacity(0.1)) : AnyShapeStyle(.clear), in: Capsule())
                .overlay(Capsule().stroke(.primary.opacity(0.15), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Nearby Location Card

private struct NearbyLocationCard: View {
    let location: Location
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topTrailing) {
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

                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(AppTheme.Spacing.sm)
                        .background(.ultraThinMaterial, in: Circle())
                }
                .padding(AppTheme.Spacing.md)
            }

            VStack(spacing: AppTheme.Spacing.lg) {
                VStack(spacing: AppTheme.Spacing.xs) {
                    Text(location.name)
                        .font(AppTheme.Typography.title)

                    HStack(spacing: AppTheme.Spacing.xs) {
                        Image(systemName: "figure.walk")
                            .font(AppTheme.Typography.caption)
                        Text("\(location.walkingMinutes) min away")
                            .font(AppTheme.Typography.body)
                    }
                    .foregroundStyle(.secondary)
                }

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
            .padding(.vertical, AppTheme.Spacing.xl)
        }
        .clipShape(.rect(cornerRadius: AppTheme.Layout.cornerRadius))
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
    let icon: String
    let title: String
    let message: String
    let actionTitle: String
    let action: () -> Void

    var body: some View {
        VStack(spacing: AppTheme.Spacing.xl) {
            Spacer()

            Image(systemName: icon)
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)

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
                    .frame(maxWidth: 260)
                    .padding(.vertical, AppTheme.Spacing.md)
                    .background(AppTheme.Colors.buttonPrimary, in: Capsule())
            }

            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    LocationFeedView(router: AppRouter(), permissionManager: LocationPermissionManager(), showTabs: .constant(true), scrollToTopTrigger: .constant(false))
}
