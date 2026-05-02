import Foundation

extension Date {
    private nonisolated(unsafe) static let relativeFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter
    }()

    var timeAgoShort: String {
        Self.relativeFormatter.localizedString(for: self, relativeTo: .now)
    }
}
