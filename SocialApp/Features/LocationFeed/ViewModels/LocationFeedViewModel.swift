import Foundation
import CoreLocation

@Observable
@MainActor
final class LocationFeedViewModel {
    private(set) var feedState: LoadingState<LocationFeed> = .idle
    private(set) var nearbyLocations: [Location] = []
    var selectedNearbyLocation: Location?

    private let apiClient: LocationAPIClient
    private let permissionManager: LocationPermissionManager

    init(apiClient: LocationAPIClient = MockLocationAPIClient(),
         permissionManager: LocationPermissionManager) {
        self.apiClient = apiClient
        self.permissionManager = permissionManager
    }

    var permissionStatus: LocationPermissionManager.PermissionStatus {
        permissionManager.status
    }

    func requestPermission() {
        permissionManager.requestPermission()
    }

    func loadFeed() async {
        guard case .idle = feedState else { return }

        let coordinate = permissionManager.currentCoordinate ?? .fallback
        feedState = .loading

        do {
            async let feedResult = apiClient.fetchCurrentLocationFeed(coordinate: coordinate)
            async let locationsResult = apiClient.fetchNearbyLocations(coordinate: coordinate)

            let feed = try await feedResult
            nearbyLocations = try await locationsResult

            if let feed, !feed.posts.isEmpty {
                feedState = .loaded(feed)
            } else {
                feedState = .empty
            }
        } catch {
            feedState = .error(LocationError(from: error))
        }
    }

    func reload() async {
        feedState = .idle
        selectedNearbyLocation = nil
        await loadFeed()
    }
}
