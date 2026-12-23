import SwiftUI

extension HeroHeader {
    /// Data shown by a `HeroHeader`. Display data only.
    struct Model: Equatable {
        var image: Picture
        var title: String
        var message: String?
        var size: Size = .step

        enum Picture: Equatable {
            case appIcon
            case symbol(String, CTXTint)
        }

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
        image: .appIcon, title: "Context Guard",
        message: "Check your documents for contradictions\nusing on-device AI — fully offline, fully private.",
        size: .screen
    )
    static let previewStep = Self(image: .appIcon, title: "What is Context Guard?")
    static let previewStepMessage = Self(
        image: .symbol(CTXSymbol.done, .green), title: "Check your own documents",
        message: "Add up to 3 documents, then tap Check for Contradictions."
    )
}
#endif
