import Foundation

extension SetupGuide.Model {
    /// The steps follow Apple's requirements: https://support.apple.com/en-us/121115
    init(problem: AIProblem) {
        let turnOn = "In Settings, go back to the main list, open **Apple Intelligence & Siri** and turn on Apple Intelligence. On some iOS versions, the section is called **Siri**."
        let language = "Set the **device language** and the **Siri language** to the same language. Apple Intelligence has to support it."
        let download = "Stay on **Wi-Fi and power** until the AI model is downloaded. This can take a while."
        let storage = "Keep enough storage free: Apple Intelligence needs **up to 14 GB**, depending on the device."

        self = switch problem {
        case .turnedOff:
            Self(
                symbol: CTXSymbol.aiOff,
                tint: .orange,
                title: "Apple Intelligence Is Off",
                message: "Context Guard needs it to check your documents on this device.",
                steps: [turnOn, language, download],
                actionTitle: "Open Settings",
                linkTitle: "Requirements on Apple Support"
            )
        case .gettingReady:
            Self(
                symbol: CTXSymbol.aiDownload,
                tint: .blue,
                title: "Apple Intelligence Isn't Ready Yet",
                message: "The AI model is still downloading. After that, Context Guard can check your documents.",
                steps: [download, language, storage],
                actionTitle: "Open Settings",
                linkTitle: "Requirements on Apple Support"
            )
        case .unsupportedDevice:
            Self(
                symbol: CTXSymbol.aiOff,
                tint: .gray,
                title: "This Device Isn't Supported",
                message: "Context Guard needs Apple Intelligence. It runs on iPhone 15 Pro, iPhone 16 or later, iPad mini with A17 Pro or later, and iPad with M1 or later.",
                linkTitle: "Supported Devices on Apple Support"
            )
        case .unknown:
            Self(
                symbol: CTXSymbol.aiOff,
                tint: .orange,
                title: "Apple Intelligence Isn't Available",
                message: "Context Guard needs it to check your documents on this device.",
                steps: [turnOn, language, storage],
                actionTitle: "Open Settings",
                linkTitle: "Requirements on Apple Support"
            )
        }
    }
}
