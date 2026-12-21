import SwiftUI

extension StatusMessage {
    /// Data shown by a `StatusMessage`. Display data only.
    struct Model: Equatable {
        var title: String
        var message: String
        /// "Try Again"; `nil` = no button.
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
        title: "All Clear", message: "No contradictions were detected between your documents.", style: .success
    )
    static let previewError = Self(
        title: "Something went wrong", message: "Please enable Apple Intelligence in Settings.",
        actionTitle: "Try Again", style: .error
    )
}
#endif
