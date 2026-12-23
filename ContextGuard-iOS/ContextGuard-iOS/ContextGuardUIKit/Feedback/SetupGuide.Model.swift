import Foundation

extension SetupGuide {
    /// Data shown by a `SetupGuide`. Display data only.
    struct Model: Equatable {
        var symbol: String
        var tint: CTXTint
        /// What is wrong: "Apple Intelligence Is Off".
        var title: String
        /// Why the app needs it.
        var message: String
        /// What the user has to do, in order. Empty = nothing helps. Can contain `**bold**`.
        var steps: [String] = []
        /// `nil` = no button.
        var actionTitle: String?
        var linkTitle: String
    }
}

#if DEBUG
extension SetupGuide.Model {
    static let previewSteps = Self(
        symbol: CTXSymbol.aiOff, tint: .orange,
        title: "Apple Intelligence Is Off",
        message: "Context Guard needs it to check your documents on this device.",
        steps: [
            "Open Settings and turn on **Apple Intelligence**.",
            "Set the **device language** and the **Siri language** to the same supported language.",
            "Stay on **Wi-Fi and power** until the AI model is downloaded.",
        ],
        actionTitle: "Open Settings",
        linkTitle: "Requirements on Apple Support"
    )
    static let previewNoSteps = Self(
        symbol: CTXSymbol.aiOff, tint: .gray,
        title: "Device Not Supported",
        message: "Context Guard needs Apple Intelligence, which this device doesn't support.",
        linkTitle: "Supported Devices on Apple Support"
    )
}
#endif
