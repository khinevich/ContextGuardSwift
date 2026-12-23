import SwiftUI

extension IconTile {
    /// Data shown by an `IconTile`. Display data only.
    struct Model: Equatable {
        var symbol: String
        var tint: CTXTint
    }
}

#if DEBUG
extension IconTile.Model {
    static let previewDemo = Self(symbol: CTXSymbol.play, tint: .orange)
}
#endif
