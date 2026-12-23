//
//  AIProblem.swift
//  ContextGuard
//

import Foundation
import FoundationModels

/// Why the on-device AI can't be used on this device right now. Without it, the app can't check anything.
enum AIProblem: String, CaseIterable {
    case turnedOff
    case gettingReady
    case unsupportedDevice
    case unknown

    /// `nil` = the AI can be used.
    init?(_ availability: SystemLanguageModel.Availability) {
        switch availability {
        case .available:                                 return nil
        case .unavailable(.appleIntelligenceNotEnabled): self = .turnedOff
        case .unavailable(.modelNotReady):               self = .gettingReady
        case .unavailable(.deviceNotEligible):           self = .unsupportedDevice
        case .unavailable:                               self = .unknown
        }
    }

    /// The short version, for a check that couldn't start and for the On-device AI page. Plain text, without `**bold**`.
    var failure: CheckFailure {
        switch self {
        case .turnedOff:
            CheckFailure(title: "Apple Intelligence Is Off", message: "Turn on Apple Intelligence in \(Self.settingsPath.replacing("**", with: "")).")
        case .gettingReady:
            CheckFailure(title: "AI Model Not Ready", message: "The AI model is still downloading. Please try again later.")
        case .unsupportedDevice:
            CheckFailure(title: "Device Not Supported", message: "This device does not support Apple Intelligence.")
        case .unknown:
            CheckFailure(title: "AI Not Available", message: "Apple Intelligence is not available right now.")
        }
    }

    /// For `Text(ctxMarkdown:)`. The name of the section depends on the iOS version: https://support.apple.com/en-us/120499
    static let settingsPath = "**Settings** → **Apple Intelligence & Siri** (or just Siri, depending on the iOS version)"

    /// Requirements, supported devices and languages. Without a region, so Apple opens the user's own.
    static let supportURL = URL(string: "https://support.apple.com/121115")!
}

/// Whether the on-device AI can be used. Views that read it update when the user comes back from Settings.
@Observable
final class AIStatus {
    static let shared = AIStatus()

    #if DEBUG
    /// Set in the debug menu, or with the launch argument `-AIProblem turnedOff`, to see the error views.
    var simulatedProblem = UserDefaults.standard.string(forKey: "AIProblem").flatMap(AIProblem.init(rawValue:))
    #endif

    var problem: AIProblem? {
        #if DEBUG
        if let simulatedProblem { return simulatedProblem }
        #endif
        return AIProblem(SystemLanguageModel.default.availability)
    }
}
