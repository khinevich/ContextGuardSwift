import SwiftUI

extension ActionRow {
    /// Data shown by an `ActionRow`. Display data only.
    struct Model: Equatable {
        var symbol: String
        var title: String
        var subtitle: String
        var tint: CTXTint
    }
}

#if DEBUG
extension ActionRow.Model {
    static let previewDemo = Self(
        symbol: CTXSymbol.play, title: "Interactive Demo", subtitle: "See a check with sample documents", tint: .orange
    )
}
#endif
