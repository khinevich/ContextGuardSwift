import SwiftUI

extension ResultBanner {
    /// Data shown by a `ResultBanner`. Display data only.
    struct Model: Equatable {
        /// "4 Issues Found"
        var title: String
        /// "Checked 2 documents"
        var subtitle: String
        var outcome: Outcome

        enum Outcome: Equatable {
            case issuesFound, noIssues
        }
    }
}

#if DEBUG
extension ResultBanner.Model {
    static let previewIssues = Self(title: "4 Issues Found", subtitle: "Checked 2 documents", outcome: .issuesFound)
    static let previewNoIssues = Self(title: "No Contradictions Found", subtitle: "Checked 1 document", outcome: .noIssues)
}
#endif
