import SwiftUI

extension PrimaryButton {
    /// Data shown by a `PrimaryButton`. Display data only.
    struct Model: Equatable {
        var title: String
        var symbol: String?
        var size: Size = .large

        enum Size: Equatable {
            /// As wide as the screen: the one main action.
            case large
            /// As wide as its text: "Next" in the demo.
            case inline
        }
    }
}

#if DEBUG
extension PrimaryButton.Model {
    static let previewCheck = Self(title: "Check for Contradictions", symbol: CTXSymbol.check)
    static let previewPlain = Self(title: "Get Started")
    static let previewInline = Self(title: "Next", symbol: CTXSymbol.next, size: .inline)
}
#endif
