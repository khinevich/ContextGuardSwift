import SwiftUI

extension PassageBlock {
    /// Data shown by a `PassageBlock`. Display data only.
    struct Model: Equatable {
        /// File name, or "Suggested Fix".
        var heading: String
        /// Shown as "¶ 3"; `nil` = the quote wasn't found in the document.
        var paragraph: Int?
        var text: String
        var style: Style

        enum Style: Equatable {
            /// Words from a document, in that document's color.
            case quote(CTXTint)
            /// What the AI suggests, in green with a light bulb.
            case suggestion
        }
    }
}

#if DEBUG
extension PassageBlock.Model {
    static let previewQuote = Self(
        heading: "DocA_Penguins.txt", paragraph: 2, text: "They are native to Antarctica", style: .quote(.document(0))
    )
    static let previewOtherQuote = Self(
        heading: "DocB_Penguins.txt", paragraph: 1, text: "commonly found in the Arctic region", style: .quote(.document(1))
    )
    static let previewNoParagraph = Self(
        heading: "Unknown.txt", text: "This quote was not found in the document", style: .quote(.gray)
    )
    static let previewSuggestion = Self(
        heading: "Suggested Fix", text: "Verify the correct habitat. Emperor penguins are native to Antarctica.", style: .suggestion
    )
}
#endif
