import SwiftUI

extension IconTile {
    /// Data shown by an `IconTile`. Display data only.
    struct Model: Equatable {
        var symbol: String
        var tint: CTXTint
        var style: Style = .tinted

        enum Style: Equatable {
            /// White symbol on the full color: issue cards.
            case solid
            /// Colored symbol on a light tint: tips.
            case tinted
        }
    }
}

#if DEBUG
extension IconTile.Model {
    static let previewSolid = Self(symbol: CTXSymbol.issue, tint: .red, style: .solid)
    static let previewTinted = Self(symbol: CTXSymbol.scan, tint: .green)
}
#endif
