import SwiftUI

extension IssueRow {
    /// Data shown by an `IssueRow`. Display data only.
    struct Model: Equatable {
        /// Why the two passages contradict each other.
        var rationale: String
        var source: Quote
        var target: Quote
        var isSolved = false
        /// Whether the contradiction is open next to the list; `nil` = it opens on its own page.
        var isSelected: Bool?

        struct Quote: Equatable {
            var text: String
            /// Not visible, because the color stands for it. VoiceOver reads it.
            var document: String
            var tint: CTXTint
        }
    }
}

#if DEBUG
extension IssueRow.Model {
    static let previewOpen = Self(
        rationale: "The habitat of Emperor penguins is described contradictorily across documents.",
        source: .init(text: "They are native to Antarctica", document: "DocA_Penguins.txt", tint: .document(0)),
        target: .init(text: "commonly found in the Arctic region", document: "DocB_Penguins.txt", tint: .document(1))
    )
    static let previewSolved: Self = {
        var model = previewOpen
        model.isSolved = true
        return model
    }()
    static let previewSelected: Self = {
        var model = previewOpen
        model.isSelected = true
        return model
    }()
}
#endif
