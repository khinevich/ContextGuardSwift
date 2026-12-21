import SwiftUI

extension IssueCard {
    /// Data shown by an `IssueCard`. Display data only.
    struct Model: Equatable {
        /// "Issue #1"
        var title: String
        /// Why the two passages contradict each other.
        var rationale: String
        var severity: SeverityBadge.Model
        var source: PassageBlock.Model
        var target: PassageBlock.Model
        var fix: PassageBlock.Model
        var isExpanded: Bool = true
    }
}

#if DEBUG
extension IssueCard.Model {
    static let previewHigh = Self(
        title: "Issue #1",
        rationale: "The habitat of Emperor penguins is described contradictorily across documents.",
        severity: .previewHigh, source: .previewQuote, target: .previewOtherQuote, fix: .previewSuggestion
    )
    static let previewMedium = Self(
        title: "Issue #2",
        rationale: "The deadline differs within the same document.",
        severity: .previewMedium, source: .previewQuote, target: .previewQuote, fix: .previewSuggestion
    )
    static let previewLow = Self(
        title: "Issue #3",
        rationale: "The second quote could not be located.",
        severity: .previewLow, source: .previewQuote, target: .previewNoParagraph, fix: .previewSuggestion
    )
    static let previewCollapsed = Self(
        title: "Issue #4",
        rationale: "The habitat of Emperor penguins is described contradictorily across documents.",
        severity: .previewHigh, source: .previewQuote, target: .previewOtherQuote, fix: .previewSuggestion, isExpanded: false
    )
}
#endif
