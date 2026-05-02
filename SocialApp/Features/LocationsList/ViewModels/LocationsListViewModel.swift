import Foundation
import CoreLocation
import MapKit

@Observable
@MainActor
final class LocationsListViewModel {
    private(set) var listState: LoadingState<[Location]> = .idle

    private let apiClient: LocationAPIClient
    private let permissionManager: LocationPermissionManager

    init(apiClient: LocationAPIClient = MockLocationAPIClient(),
         permissionManager: LocationPermissionManager) {
        self.apiClient = apiClient
        self.permissionManager = permissionManager
    }

    func loadNearbyLocations() async {
        guard case .idle = listState else { return }

        let coordinate = permissionManager.currentCoordinate ?? .fallback
        listState = .loading

        do {
            let locations = try await apiClient.fetchNearbyLocations(coordinate: coordinate)
            listState = locations.isEmpty ? .empty : .loaded(locations)
        } catch {
            listState = .error(LocationError(from: error))
        }
    }

    func reload() async {
        listState = .idle
        await loadNearbyLocations()
    }

    func openInMaps(_ location: Location) {
        let placemark = MKPlacemark(coordinate: location.coordinate)
        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = location.name
        mapItem.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeWalking
        ])
    }
}
