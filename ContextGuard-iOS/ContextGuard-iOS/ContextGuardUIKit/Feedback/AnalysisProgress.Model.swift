import SwiftUI

extension AnalysisProgress {
    /// Data shown by an `AnalysisProgress`. Display data only.
    struct Model: Equatable {
        /// "Checking 2 documents"
        var title: String
        /// Only in the demo, which says that it is an example.
        var message: String?
        var legend: DocumentLegend.Model
        var steps: [Step]
        /// `nil` = can't be cancelled.
        var cancelTitle: String?

        struct Step: Equatable {
            var title: String
            /// "5 possible contradictions", "2 of 5"
            var detail: String?
            var state: State

            enum State: Equatable {
                case waiting
                /// `fraction` = `nil` when nobody knows how long it takes.
                case running(fraction: Double?)
                case done
            }
        }
    }
}

#if DEBUG
extension AnalysisProgress.Model {
    static let previewComparing = Self(
        title: "Checking 2 documents", legend: .previewTwo,
        steps: [
            .init(title: "Compare the documents", state: .running(fraction: nil)),
            .init(title: "Check each one again", state: .waiting),
        ],
        cancelTitle: "Cancel"
    )
    static let previewConfirming = Self(
        title: "Checking 2 documents", legend: .previewTwo,
        steps: [
            .init(title: "Compare the documents", detail: "5 possible contradictions", state: .done),
            .init(title: "Check each one again", detail: "2 of 5", state: .running(fraction: 0.4)),
        ],
        cancelTitle: "Cancel"
    )
    static let previewDemo = Self(
        title: "Checking 1 document",
        message: "Example only. In a real check, the on-device AI compares your documents here.",
        legend: .previewOne,
        steps: previewComparing.steps
    )
}
#endif
