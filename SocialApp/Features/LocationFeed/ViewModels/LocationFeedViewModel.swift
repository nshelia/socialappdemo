import Foundation
import CoreLocation

@Observable
@MainActor
final class LocationFeedViewModel {
    private(set) var feedState: LoadingState<[Post]> = .idle
    private(set) var nearbyLocations: [Location] = []
    private(set) var currentLocation: Location?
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
            let locations = try await apiClient.fetchNearbyLocations(coordinate: coordinate)
            nearbyLocations = locations
            currentLocation = locations.first

            guard let current = currentLocation else {
                feedState = .empty
                return
            }

            let posts = try await apiClient.fetchLocationPosts(locationId: current.id)

            if posts.isEmpty {
                feedState = .empty
            } else {
                feedState = .loaded(posts)
            }
        } catch {
            feedState = .error(LocationError(from: error))
        }
    }

    func reload() async {
        feedState = .idle
        selectedNearbyLocation = nil
        currentLocation = nil
        await loadFeed()
    }
}
