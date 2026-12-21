import SwiftUI

extension SecondaryButton {
    /// Data shown by a `SecondaryButton`. Display data only.
    struct Model: Equatable {
        var title: String
        var symbol: String?
        var style: Style = .neutral

        enum Style: Equatable {
            /// "Cancel", "Try Again".
            case neutral
            /// Orange and a little wider: the demo on Home.
            case highlighted
        }
    }
}

#if DEBUG
extension SecondaryButton.Model {
    static let previewNeutral = Self(title: "Try Again")
    static let previewHighlighted = Self(title: "Interactive Demo", symbol: CTXSymbol.play, style: .highlighted)
}
#endif
