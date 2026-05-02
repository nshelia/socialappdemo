import CoreLocation
import os

@Observable
@MainActor
final class LocationPermissionManager: NSObject, CLLocationManagerDelegate {
    enum PermissionStatus: Sendable, Equatable {
        case notDetermined
        case authorized
        case denied
        case restricted
    }

    private(set) var status: PermissionStatus = .notDetermined
    private(set) var currentCoordinate: CLLocationCoordinate2D?
    private(set) var locationError: String?

    private let manager = CLLocationManager()
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "app", category: "location")
    private var locationRequestTask: Task<Void, Never>?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        manager.activityType = .other
        syncStatus()
    }

    func requestPermission() {
        guard status == .notDetermined else { return }
        manager.requestWhenInUseAuthorization()
    }

    func requestLocation() {
        guard status == .authorized else { return }
        locationError = nil
        locationRequestTask?.cancel()

        locationRequestTask = Task {
            manager.requestLocation()

            try? await Task.sleep(for: .seconds(10))
            guard !Task.isCancelled, currentCoordinate == nil else { return }
            logger.warning("Location request timed out, using fallback")
            currentCoordinate = .fallback
        }
    }

    // MARK: - CLLocationManagerDelegate

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            syncStatus()
            if status == .authorized {
                requestLocation()
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        Task { @MainActor in
            locationRequestTask?.cancel()
            locationRequestTask = nil

            if location.horizontalAccuracy > 0 && location.horizontalAccuracy < 5000 {
                currentCoordinate = location.coordinate
                locationError = nil
                logger.info("Location updated: accuracy \(location.horizontalAccuracy)m")
            } else {
                logger.warning("Location accuracy too low: \(location.horizontalAccuracy)m")
                if currentCoordinate == nil {
                    currentCoordinate = .fallback
                }
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            locationRequestTask?.cancel()
            locationRequestTask = nil

            let clError = error as? CLError
            logger.error("Location error: \(error.localizedDescription)")

            if clError?.code == .denied {
                syncStatus()
                return
            }

            locationError = error.localizedDescription
            if currentCoordinate == nil {
                currentCoordinate = .fallback
            }
        }
    }

    private func syncStatus() {
        switch manager.authorizationStatus {
        case .notDetermined: status = .notDetermined
        case .authorizedWhenInUse, .authorizedAlways: status = .authorized
        case .denied: status = .denied
        case .restricted: status = .restricted
        @unknown default: status = .denied
        }
    }
}
