import SwiftUI

extension DocumentGridItem {
    /// Data shown by a `DocumentGridItem`. Display data only.
    struct Model: Equatable {
        var title: String
        /// "622 characters"
        var detail: String
        /// Start of the text, drawn on the page.
        var pageText: String
    }
}

#if DEBUG
extension DocumentGridItem.Model {
    static let previewDocument = Self(
        title: "DocA_Penguins.txt", detail: "122 characters",
        pageText: "Emperor penguins are the tallest of all penguin species, reaching nearly 4 feet in height. They are native to Antarctica."
    )
    static let previewLongTitle = Self(
        title: "A very long file name with many words.pdf", detail: "3,201 characters",
        pageText: "Business Analytics and Machine Learning. Tutorial sheet 11. Principal component analysis solutions."
    )
}
#endif
