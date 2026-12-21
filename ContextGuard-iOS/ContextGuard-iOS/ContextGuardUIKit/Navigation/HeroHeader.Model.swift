import SwiftUI

extension HeroHeader {
    /// Data shown by a `HeroHeader`. Display data only.
    struct Model: Equatable {
        var symbol: String
        var tint: CTXTint
        var title: String
        var message: String?
        var size: Size = .step

        enum Size: Equatable {
            /// Name of the app on Home.
            case screen
            /// First and last step of the demo.
            case step
        }
    }
}

#if DEBUG
extension HeroHeader.Model {
    static let previewScreen = Self(
        symbol: CTXSymbol.app, tint: .blue, title: "Context Guard",
        message: "Check your documents for contradictions\nusing on-device AI — fully offline, fully private.",
        size: .screen
    )
    static let previewStep = Self(symbol: CTXSymbol.app, tint: .blue, title: "What is Context Guard?")
    static let previewStepMessage = Self(
        symbol: CTXSymbol.done, tint: .green, title: "You're all set!",
        message: "Here's how to check your own documents:"
    )
}
#endif
