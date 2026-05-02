import Foundation

enum LocationError: Error, Sendable, Equatable {
    case networkUnavailable
    case serverError(statusCode: Int)
    case locationUnavailable
    case timeout
    case unknown

    var userMessage: String {
        switch self {
        case .networkUnavailable:
            "Check your internet connection\nand try again"
        case .serverError:
            "Our servers are having trouble.\nPlease try again in a moment"
        case .locationUnavailable:
            "Couldn't determine your location.\nMake sure location services are on"
        case .timeout:
            "The request took too long.\nCheck your connection and try again"
        case .unknown:
            "Something unexpected happened.\nPlease try again"
        }
    }

    var icon: String {
        switch self {
        case .networkUnavailable: "wifi.slash"
        case .serverError: "exclamationmark.icloud.fill"
        case .locationUnavailable: "location.slash.fill"
        case .timeout: "clock.badge.exclamationmark"
        case .unknown: "exclamationmark.triangle.fill"
        }
    }

    var title: String {
        switch self {
        case .networkUnavailable: "No Connection"
        case .serverError: "Server Error"
        case .locationUnavailable: "Location Unavailable"
        case .timeout: "Request Timed Out"
        case .unknown: "Something Went Wrong"
        }
    }

    init(from error: Error) {
        if let locationError = error as? LocationError {
            self = locationError
            return
        }

        let nsError = error as NSError

        if nsError.domain == NSURLErrorDomain {
            switch nsError.code {
            case NSURLErrorNotConnectedToInternet, NSURLErrorNetworkConnectionLost, NSURLErrorDataNotAllowed:
                self = .networkUnavailable
            case NSURLErrorTimedOut:
                self = .timeout
            default:
                self = .networkUnavailable
            }
            return
        }

        self = .unknown
    }
}
