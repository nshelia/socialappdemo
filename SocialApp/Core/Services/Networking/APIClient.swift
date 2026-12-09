import Foundation
import CoreLocation

enum APIError: Error, Sendable {
    case unauthorized
    case forbidden
    case notFound
    case serverError(statusCode: Int)
    case networkError(underlying: Error)
    case decodingError(underlying: Error)
    case rateLimited(retryAfter: TimeInterval?)

    var isRetryable: Bool {
        switch self {
        case .serverError(let code): code >= 500
        case .networkError: true
        case .rateLimited: true
        default: false
        }
    }
}

protocol TokenProvider: Sendable {
    func currentToken() async throws -> String
    func refreshToken() async throws -> String
}

struct APIClient: LocationAPIClient {
    private let session: URLSession
    private let baseURL: URL
    private let tokenProvider: TokenProvider
    private let decoder: JSONDecoder

    init(baseURL: URL, tokenProvider: TokenProvider, session: URLSession? = nil) {
        self.baseURL = baseURL
        self.tokenProvider = tokenProvider
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601

        if let session {
            self.session = session
        } else {
            let config = URLSessionConfiguration.default
            config.timeoutIntervalForRequest = 15
            config.timeoutIntervalForResource = 30
            config.waitsForConnectivity = true
            self.session = URLSession(configuration: config)
        }
    }

    func fetchLocationPosts(locationId: UUID, trustLevel: TrustLevel, cursor: String?) async throws -> PaginatedResponse<Post> {
        var components = URLComponents(url: baseURL.appendingPathComponent("location/feed"), resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "locationId", value: locationId.uuidString),
            URLQueryItem(name: "trustLevel", value: "\(trustLevel.rawValue)"),
        ]
        if let cursor {
            components.queryItems?.append(URLQueryItem(name: "cursor", value: cursor))
        }
        return try await request(url: components.url!)
    }

    func fetchNearbyLocations(coordinate: CLLocationCoordinate2D) async throws -> [Location] {
        let fuzzed = coordinate.fuzzed()
        var components = URLComponents(url: baseURL.appendingPathComponent("location/nearby"), resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "lat", value: "\(fuzzed.latitude)"),
            URLQueryItem(name: "lng", value: "\(fuzzed.longitude)"),
        ]
        return try await request(url: components.url!)
    }

    func reportPost(postId: UUID, reason: ReportReason) async throws {
        let url = baseURL.appendingPathComponent("posts/\(postId.uuidString)/report")
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body = ["reason": reason.rawValue]
        req.httpBody = try JSONEncoder().encode(body)
        let _: EmptyResponse = try await request(urlRequest: req)
    }

    func blockUser(userId: UUID) async throws {
        let url = baseURL.appendingPathComponent("users/\(userId.uuidString)/block")
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        let _: EmptyResponse = try await request(urlRequest: req)
    }

    func updateNearbyVisibility(_ settings: NearbyVisibilitySettings) async throws {
        let url = baseURL.appendingPathComponent("me/nearby-visibility")
        var req = URLRequest(url: url)
        req.httpMethod = "PUT"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONEncoder().encode(settings)
        let _: EmptyResponse = try await request(urlRequest: req)
    }

    // MARK: - Private

    private func request<T: Decodable>(url: URL) async throws -> T {
        var req = URLRequest(url: url)
        let token = try await tokenProvider.currentToken()
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        return try await request(urlRequest: req)
    }

    private func request<T: Decodable>(urlRequest: URLRequest) async throws -> T {
        var req = urlRequest
        if req.value(forHTTPHeaderField: "Authorization") == nil {
            let token = try await tokenProvider.currentToken()
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: req)
        } catch {
            throw APIError.networkError(underlying: error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(underlying: URLError(.badServerResponse))
        }

        switch httpResponse.statusCode {
        case 200..<300:
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                throw APIError.decodingError(underlying: error)
            }
        case 401:
            let newToken = try await tokenProvider.refreshToken()
            var retryReq = req
            retryReq.setValue("Bearer \(newToken)", forHTTPHeaderField: "Authorization")
            let (retryData, _) = try await session.data(for: retryReq)
            return try decoder.decode(T.self, from: retryData)
        case 403:
            throw APIError.forbidden
        case 404:
            throw APIError.notFound
        case 429:
            let retryAfter = httpResponse.value(forHTTPHeaderField: "Retry-After").flatMap(TimeInterval.init)
            throw APIError.rateLimited(retryAfter: retryAfter)
        default:
            throw APIError.serverError(statusCode: httpResponse.statusCode)
        }
    }
}

struct PaginatedResponse<T: Sendable>: Sendable {
    let items: [T]
    let nextCursor: String?
    let hasMore: Bool
}

extension PaginatedResponse: Decodable where T: Decodable {
    enum CodingKeys: String, CodingKey {
        case items, nextCursor, hasMore
    }
}

enum ReportReason: String, CaseIterable, Sendable {
    case harassment
    case inappropriate
    case spam
    case safety
    case other
}

private struct EmptyResponse: Decodable {}
