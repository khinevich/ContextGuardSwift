import SwiftUI

extension DocumentSheet {
    /// Data shown by a `DocumentSheet`. Display data only.
    struct Model: Equatable {
        var title: String
        var text: String
    }
}

#if DEBUG
extension DocumentSheet.Model {
    static let previewDocument = Self(
        title: "DocA_Penguins.txt",
        text: """
            Emperor penguins are the tallest of all penguin species, reaching nearly 4 feet in height. They are native to Antarctica.

            They breed during the Antarctic winter, with males incubating eggs on their feet for over two months.
            """
    )
}
#endif
