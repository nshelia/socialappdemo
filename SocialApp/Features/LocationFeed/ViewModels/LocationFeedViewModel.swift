import Foundation
import CoreLocation

@Observable
@MainActor
final class LocationFeedViewModel {
    private(set) var feedState: LoadingState<[Post]> = .idle
    private(set) var nearbyLocations: [Location] = []
    private(set) var currentLocation: Location?
    var selectedNearbyLocation: Location?
    private(set) var selectedTrustLevel: TrustLevel = .friends
    private(set) var safetyInfo: LocationSafetyInfo?
    private(set) var isLoadingMore = false

    private let apiClient: LocationAPIClient
    private let permissionManager: LocationPermissionManager
    private let safetyService: SafetyService
    private var currentCursor: String?
    private var hasMorePages = false
    private var loadedPosts: [Post] = []
    private var loadTask: Task<Void, Never>?

    init(apiClient: LocationAPIClient, permissionManager: LocationPermissionManager, safetyService: SafetyService) {
        self.apiClient = apiClient
        self.permissionManager = permissionManager
        self.safetyService = safetyService
        self.selectedTrustLevel = safetyService.maxAllowedTrustLevel == .friends ? .friends : .friends
    }

    var permissionStatus: LocationPermissionManager.PermissionStatus {
        permissionManager.status
    }

    var maxTrustLevel: TrustLevel {
        safetyService.maxAllowedTrustLevel
    }

    var isMinor: Bool {
        safetyService.isMinorUser
    }

    var availableTrustLevels: [TrustLevel] {
        TrustLevel.allCases.filter { $0 <= maxTrustLevel }
    }

    func requestPermission() {
        permissionManager.requestPermission()
    }

    func selectTrustLevel(_ level: TrustLevel) {
        guard level <= maxTrustLevel else { return }
        selectedTrustLevel = level
        Task { await reload() }
    }

    func loadFeed() async {
        guard case .idle = feedState else { return }

        let coordinate = permissionManager.currentCoordinate ?? .fallback
        feedState = .loading
        currentCursor = nil
        loadedPosts = []

        do {
            let locations = try await apiClient.fetchNearbyLocations(coordinate: coordinate)
            nearbyLocations = locations
            currentLocation = locations.first

            guard let current = currentLocation else {
                feedState = .empty
                return
            }

            safetyInfo = safetyService.safetyInfoForLocation(current)

            let response = try await apiClient.fetchLocationPosts(
                locationId: current.id,
                trustLevel: selectedTrustLevel,
                cursor: nil
            )

            let safePosts = safetyService.filterPostsForSafety(response.items)
            loadedPosts = safePosts
            currentCursor = response.nextCursor
            hasMorePages = response.hasMore

            if safePosts.isEmpty {
                feedState = .empty
            } else {
                feedState = .loaded(safePosts)
            }
        } catch {
            feedState = .error(LocationError(from: error))
        }
    }

    func loadMoreIfNeeded(currentPost: Post) async {
        guard hasMorePages,
              !isLoadingMore,
              let lastPost = loadedPosts.last,
              currentPost.id == lastPost.id,
              let location = selectedNearbyLocation ?? currentLocation else { return }

        isLoadingMore = true
        do {
            let response = try await apiClient.fetchLocationPosts(
                locationId: location.id,
                trustLevel: selectedTrustLevel,
                cursor: currentCursor
            )
            let safePosts = safetyService.filterPostsForSafety(response.items)
            loadedPosts.append(contentsOf: safePosts)
            currentCursor = response.nextCursor
            hasMorePages = response.hasMore
            feedState = .loaded(loadedPosts)
        } catch {
            // Don't overwrite existing content on pagination failure
        }
        isLoadingMore = false
    }

    func reload() async {
        loadTask?.cancel()
        feedState = .idle
        selectedNearbyLocation = nil
        currentLocation = nil
        loadTask = Task { await loadFeed() }
    }

    func reportPost(_ post: Post, reason: ReportReason) async {
        try? await apiClient.reportPost(postId: post.id, reason: reason)
    }

    func blockUser(_ user: User) async {
        try? await apiClient.blockUser(userId: user.id)
        loadedPosts.removeAll { $0.author.id == user.id }
        if loadedPosts.isEmpty {
            feedState = .empty
        } else {
            feedState = .loaded(loadedPosts)
        }
    }
}
