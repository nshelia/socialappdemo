import Foundation

enum TrustLevel: Int, Comparable, Sendable, CaseIterable, Identifiable {
    case friends = 0
    case friendsOfFriends = 1
    case everyone = 2

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .friends: "Friends Only"
        case .friendsOfFriends: "Friends of Friends"
        case .everyone: "Everyone"
        }
    }

    static func < (lhs: TrustLevel, rhs: TrustLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

struct SafetyConfiguration: Sendable {
    static let postVisibilityDelay: TimeInterval = 2 * 3600
    static let minimumAccountAgeDays: Int = 30
    static let minimumAgeForStrangerContent: Int = 18
    static let maxProfileViewsPerHour: Int = 30
    static let locationFuzzRadiusMeters: Double = 500
}

struct NearbyVisibilitySettings: Codable, Sendable {
    var isVisibleInNearby: Bool = false
    var visibilityLevel: TrustLevel = .friends
    var showExactLocation: Bool = false

    static let `default` = NearbyVisibilitySettings()
}

extension NearbyVisibilitySettings {
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        isVisibleInNearby = try container.decodeIfPresent(Bool.self, forKey: .isVisibleInNearby) ?? false
        let rawLevel = try container.decodeIfPresent(Int.self, forKey: .visibilityLevel) ?? 0
        visibilityLevel = TrustLevel(rawValue: rawLevel) ?? .friends
        showExactLocation = try container.decodeIfPresent(Bool.self, forKey: .showExactLocation) ?? false
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(isVisibleInNearby, forKey: .isVisibleInNearby)
        try container.encode(visibilityLevel.rawValue, forKey: .visibilityLevel)
        try container.encode(showExactLocation, forKey: .showExactLocation)
    }

    private enum CodingKeys: String, CodingKey {
        case isVisibleInNearby, visibilityLevel, showExactLocation
    }
}
