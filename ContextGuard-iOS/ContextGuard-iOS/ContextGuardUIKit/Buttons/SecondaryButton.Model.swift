import SwiftUI

extension SecondaryButton {
    /// Data shown by a `SecondaryButton`. Display data only.
    struct Model: Equatable {
        var title: String
        var symbol: String?
    }
}

#if DEBUG
extension SecondaryButton.Model {
    static let previewPlain = Self(title: "Try Again")
    static let previewSymbol = Self(title: "Open Settings", symbol: CTXSymbol.settings)
}
#endif
