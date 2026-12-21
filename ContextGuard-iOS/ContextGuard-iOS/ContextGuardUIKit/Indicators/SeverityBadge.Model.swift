import SwiftUI

extension SeverityBadge {
    /// Data shown by a `SeverityBadge`. Display data only.
    struct Model: Equatable {
        /// "HIGH"
        var title: String
        var level: Level

        enum Level: Equatable {
            case high, medium, low

            /// Red, orange and yellow stand only for severity, never for documents.
            var tint: CTXTint {
                switch self {
                case .high: .red
                case .medium: .orange
                case .low: .gold
                }
            }
        }
    }
}

#if DEBUG
extension SeverityBadge.Model {
    static let previewHigh = Self(title: "HIGH", level: .high)
    static let previewMedium = Self(title: "MEDIUM", level: .medium)
    static let previewLow = Self(title: "LOW", level: .low)
}
#endif
