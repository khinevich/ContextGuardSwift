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
            /// Explanations in the demo.
            case card
            /// Less padding and smaller text: note below the loaded documents.
            case compact
            /// Like `compact`, without a background: AI disclaimer.
            case plain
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
        symbol: CTXSymbol.info, tint: .blue,
        paragraphs: [.detail("Imports are limited to **3 files** of 1–3 pages each.")], style: .compact
    )
    static let previewPlain = Self(
        symbol: CTXSymbol.warning, tint: .gray,
        paragraphs: [.detail("**AI Disclaimer.** Results may contain inaccuracies. Always verify findings independently.")], style: .plain
    )
}
#endif
