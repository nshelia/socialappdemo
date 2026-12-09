import SwiftUI

struct LocationsListView: View {
    @State private var viewModel: LocationsListViewModel

    init(container: DependencyContainer) {
        self._viewModel = State(initialValue: LocationsListViewModel(apiClient: container.apiClient, permissionManager: container.locationManager))
    }

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.listState {
                case .idle, .loading:
                    ProgressView()
                        .tint(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                case .loaded(let locations):
                    locationsList(locations)

                case .empty:
                    ContentUnavailableView(
                        "No Nearby Locations",
                        systemImage: "map",
                        description: Text("There are no recognized locations near you right now")
                    )

                case .error(let error):
                    let locationError = (error as? LocationError) ?? .unknown
                    ContentUnavailableView {
                        Label(locationError.title, systemImage: locationError.icon)
                    } description: {
                        Text(locationError.userMessage)
                    } actions: {
                        Button("Try Again") {
                            Task { await viewModel.reload() }
                        }
                    }
                }
            }
            .navigationTitle("Explore")
        }
        .task {
            await viewModel.loadNearbyLocations()
        }
    }

    private func locationsList(_ locations: [Location]) -> some View {
        ScrollView {
            LazyVStack(spacing: AppTheme.Spacing.xxs) {
                ForEach(locations) { location in
                    LocationRow(location: location)
                        .onTapGesture { viewModel.openInMaps(location) }
                }
            }
            .padding(.vertical, AppTheme.Spacing.sm)
        }
    }
}

// MARK: - Location Row

private struct LocationRow: View {
    let location: Location

    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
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
            .frame(width: 120, height: 120 * 9 / 16)
            .clipShape(.rect(cornerRadius: AppTheme.Layout.cornerRadius))

            VStack(alignment: .leading, spacing: AppTheme.Spacing.xxs) {
                Text(location.name)
                    .font(AppTheme.Typography.bodyEmphasis)

                HStack(spacing: AppTheme.Spacing.xxs) {
                    Image(systemName: "figure.walk")
                        .font(AppTheme.Typography.badge)
                    Text("\(location.walkingMinutes) min")
                        .font(AppTheme.Typography.caption)
                }
                .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(AppTheme.Typography.captionEmphasis)
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, AppTheme.Spacing.screenHorizontal)
        .padding(.vertical, AppTheme.Spacing.sm)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(location.name), \(location.walkingMinutes) minutes walking")
        .accessibilityHint("Opens directions in Maps")
        .accessibilityAddTraits(.isButton)
    }
}

#Preview {
    LocationsListView(container: DependencyContainer())
}
