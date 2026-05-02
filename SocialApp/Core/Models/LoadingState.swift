import Foundation

enum LoadingState<T: Sendable>: Sendable {
    case idle
    case loading
    case loaded(T)
    case empty
    case error(any Error & Sendable)
}
