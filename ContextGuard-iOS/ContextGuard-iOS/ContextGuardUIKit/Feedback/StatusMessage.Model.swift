import SwiftUI

extension StatusMessage {
    /// Data shown by a `StatusMessage`. Display data only.
    struct Model: Equatable {
        var title: String
        var message: String
        /// The documents this is about, if any.
        var legend: DocumentLegend.Model?
        /// "Back to Documents"; `nil` = no button.
        var actionTitle: String?
        var style: Style

        enum Style: Equatable {
            case success, error
        }
    }
}

#if DEBUG
extension StatusMessage.Model {
    static let previewSuccess = Self(
        title: "No Contradictions Found",
        message: "The on-device AI can miss some, so read important documents yourself.",
        legend: .previewTwo, actionTitle: "Back to Documents", style: .success
    )
    static let previewError = Self(
        title: "Apple Intelligence Is Off", message: "Please enable Apple Intelligence in Settings.",
        actionTitle: "Back to Documents", style: .error
    )
}
#endif
