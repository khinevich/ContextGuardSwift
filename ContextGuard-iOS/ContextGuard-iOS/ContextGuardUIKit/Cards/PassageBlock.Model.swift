import SwiftUI

extension PassageBlock {
    /// Data shown by a `PassageBlock`. Display data only.
    struct Model: Equatable {
        /// File name.
        var document: String
        /// Shown as "¶ 3"; `nil` = the quote wasn't found in the document.
        var paragraph: Int?
        /// The paragraph up to the quote. Empty when the quote wasn't found.
        var before: String = ""
        /// The words that contradict the other passage.
        var quote: String
        /// The rest of the paragraph.
        var after: String = ""
        var tint: CTXTint
    }
}

#if DEBUG
extension PassageBlock.Model {
    static let previewQuote = Self(
        document: "DocA_Penguins.txt", paragraph: 2,
        before: "Emperor penguins are the tallest of all penguin species. ",
        quote: "They are native to Antarctica",
        after: " and breed during the winter.",
        tint: .document(0)
    )
    static let previewOtherQuote = Self(
        document: "DocB_Penguins.txt", paragraph: 1,
        before: "Emperor penguins are ", quote: "commonly found in the Arctic region", after: ".",
        tint: .document(1)
    )
    static let previewNoParagraph = Self(
        document: "Unknown.txt", quote: "This quote was not found in the document", tint: .gray
    )
}
#endif
