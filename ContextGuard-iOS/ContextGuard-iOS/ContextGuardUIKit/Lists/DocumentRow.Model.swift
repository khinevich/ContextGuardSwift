import SwiftUI

extension DocumentRow {
    /// Data shown by a `DocumentRow`. Display data only.
    struct Model: Equatable {
        var title: String
        /// "622 characters"
        var detail: String
        /// Start of the text: on the page thumbnail and in the third line, both only on iPad.
        var pageText: String
        /// The document's color, the same as in the issue cards; `nil` = neutral.
        var tint: CTXTint?
    }
}

#if DEBUG
extension DocumentRow.Model {
    static let previewPlain = Self(
        title: "DocA_Penguins.txt", detail: "122 characters",
        pageText: "Emperor penguins are the tallest of all penguin species, reaching nearly 4 feet in height."
    )
    static let previewTinted = Self(
        title: "DocB_Penguins.txt", detail: "118 characters",
        pageText: "Emperor penguins are commonly found in the Arctic region, where they coexist with polar bears.",
        tint: .document(1)
    )
    static let previewLongTitle = Self(
        title: "A very long file name that needs more than one line on an iPhone.pdf", detail: "3,201 characters",
        pageText: "Business Analytics and Machine Learning. Tutorial sheet 11."
    )
}
#endif
