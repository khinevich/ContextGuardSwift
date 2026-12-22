import SwiftUI

extension InfoButton {
    /// Data shown by an `InfoButton`. Display data only.
    struct Model: Equatable {
        var symbol: String
        var title: String
        var tint: CTXTint
    }
}

#if DEBUG
extension InfoButton.Model {
    static let previewAbout = Self(symbol: CTXSymbol.info, title: "About Context Guard", tint: .blue)
}
#endif
