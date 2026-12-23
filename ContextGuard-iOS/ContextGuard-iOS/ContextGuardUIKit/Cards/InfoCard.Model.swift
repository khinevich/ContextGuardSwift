import SwiftUI

extension InfoCard {
    /// Data shown by an `InfoCard`. Display data only. Texts can contain `**bold**`.
    struct Model: Equatable {
        var symbol: String
        var tint: CTXTint
        var title: String?
        var paragraphs: [Paragraph]
        /// `nil` = no link.
        var linkTitle: String?
        var style: Style = .card

        enum Paragraph: Equatable {
            case body(String)
            /// Smaller and gray: background information.
            case detail(String)
        }

        enum Style: Equatable {
            /// Explanations in the first demo step.
            case card
            /// Less padding and smaller text: privacy note on Home, notes in the demo.
            case compact
        }
    }
}

#if DEBUG
extension InfoCard.Model {
    static let previewCard = Self(
        symbol: CTXSymbol.privacy, tint: .green,
        paragraphs: [.body("All processing happens on your iPhone or iPad. **No data ever leaves your device.**")]
    )
    static let previewFull = Self(
        symbol: CTXSymbol.question, tint: .indigo, title: "What is an inconsistency?",
        paragraphs: [
            .body("The **same entity is described with conflicting facts**, across documents or within one."),
            .detail("Research shows that contradictions create **Extraneous Cognitive Load**."),
        ],
        linkTitle: "Based on: Dietrich et al., Koli Calling 2025"
    )
    static let previewCompact = Self(
        symbol: CTXSymbol.lock, tint: .blue,
        paragraphs: [.detail("The check runs on this device. Your documents never leave your iPhone or iPad.")], style: .compact
    )
}
#endif
