import SwiftUI

extension AnalysisProgress {
    /// Data shown by an `AnalysisProgress`. Display data only.
    struct Model: Equatable {
        /// "Analyzing 2 documents…"
        var title: String
        var message: String
        var documentNames: [String]
        /// `nil` = can't be cancelled.
        var cancelTitle: String?
    }
}

#if DEBUG
extension AnalysisProgress.Model {
    static let previewCancellable = Self(
        title: "Analyzing 2 documents…",
        message: "The on-device AI is cross-referencing your documents for contradictions.",
        documentNames: ["DocA_Penguins.txt", "DocB_Penguins.txt"], cancelTitle: "Cancel"
    )
    static let previewDemo = Self(
        title: "Analyzing 1 document…",
        message: "The on-device AI is cross-referencing your documents for contradictions.",
        documentNames: ["DocA_Penguins.txt"]
    )
}
#endif
