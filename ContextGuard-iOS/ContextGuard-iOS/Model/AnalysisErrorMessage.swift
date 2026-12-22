//
//  AnalysisErrorMessage.swift
//  ContextGuard
//

import Foundation
import FoundationModels

/// User-facing text for errors thrown while the model analyzes documents.
///
/// iOS 27 reports errors as `LanguageModelError`; iOS 26 as
/// `LanguageModelSession.GenerationError` (deprecated in iOS 27). Both are handled.
enum AnalysisErrorMessage {

    static let tooLong = CheckFailure(
        title: "Too Much Text",
        message: "The documents are too long for the on-device AI. Remove a document or shorten the text."
    )
    static let safetyFilter = CheckFailure(
        title: "Blocked by the Safety Filter",
        message: "The on-device AI's safety filter blocked these documents. Try different documents."
    )
    static let refused = CheckFailure(
        title: "Check Declined",
        message: "The on-device AI declined to analyze these documents. Try different documents."
    )
    static let busy = CheckFailure(
        title: "The AI Is Busy",
        message: "The on-device AI is busy right now. Please try again in a moment."
    )
    static let modelNotReady = CheckFailure(
        title: "AI Model Not Ready",
        message: "The AI model is still downloading. Please try again later."
    )
    static let unsupportedLanguage = CheckFailure(
        title: "Language Not Supported",
        message: "The documents are in a language the on-device AI doesn't support yet."
    )

    static func failure(for error: any Error) -> CheckFailure {
        if #available(iOS 27.0, *), let error = error as? LanguageModelError {
            switch error {
            case .contextSizeExceeded:         return tooLong
            case .guardrailViolation:          return safetyFilter
            case .refusal:                     return refused
            case .rateLimited, .timeout:       return busy
            case .unsupportedLanguageOrLocale: return unsupportedLanguage
            default:                           return fallback(for: error)
            }
        }

        if let error = error as? LanguageModelSession.GenerationError {
            switch error {
            case .exceededContextWindowSize:   return tooLong
            case .guardrailViolation:          return safetyFilter
            case .refusal:                     return refused
            case .rateLimited, .concurrentRequests: return busy
            case .unsupportedLanguageOrLocale: return unsupportedLanguage
            case .assetsUnavailable:           return modelNotReady
            default:                           return fallback(for: error)
            }
        }

        return fallback(for: error)
    }

    private static func fallback(for error: any Error) -> CheckFailure {
        CheckFailure(
            title: "Check Not Completed",
            message: "The analysis could not be completed. Please try again.\n\n(\(error.localizedDescription))"
        )
    }

    /// Why the on-device AI can't be used on this device right now, or `nil` if it can.
    static func failure(for availability: SystemLanguageModel.Availability) -> CheckFailure? {
        switch availability {
        case .available:
            nil
        case .unavailable(.appleIntelligenceNotEnabled):
            CheckFailure(
                title: "Apple Intelligence Is Off",
                message: "Please enable Apple Intelligence in Settings → Apple Intelligence & Siri."
            )
        case .unavailable(.deviceNotEligible):
            CheckFailure(title: "Device Not Supported", message: "This device does not support Apple Intelligence.")
        case .unavailable(.modelNotReady):
            modelNotReady
        case .unavailable:
            CheckFailure(title: "AI Not Available", message: "Apple Intelligence is not available.")
        }
    }

    /// Shown before the check runs, when the prompt is already known to be too long.
    static func tooLong(byTokens overflow: Int) -> CheckFailure {
        let words = max(10, overflow * 3 / 4)
        return CheckFailure(
            title: tooLong.title,
            message: "The documents are about \(overflow.formatted()) tokens (~\(words.formatted()) words) too long for the on-device AI. Remove a document or shorten the text."
        )
    }
}
