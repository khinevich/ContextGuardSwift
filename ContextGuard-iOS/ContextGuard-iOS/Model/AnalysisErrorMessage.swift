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

    static let tooLong = "The documents are too long for the on-device AI. Remove a document or shorten the text, then try again."
    static let safetyFilter = "The content triggered a safety filter. Try different documents."
    static let refused = "The on-device AI declined to analyze these documents. Try different documents."
    static let busy = "The on-device AI is busy right now. Please try again in a moment."
    static let unsupportedLanguage = "The documents are in a language the on-device AI doesn't support yet."

    static func message(for error: any Error) -> String {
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
            case .assetsUnavailable:           return "The AI model is still downloading. Please try again later."
            default:                           return fallback(for: error)
            }
        }

        return fallback(for: error)
    }

    private static func fallback(for error: any Error) -> String {
        "The analysis could not be completed. Please try again.\n\n(\(error.localizedDescription))"
    }

    /// Shown before the check runs, when the prompt is already known to be too long.
    static func tooLong(byTokens overflow: Int) -> String {
        let words = max(10, overflow * 3 / 4)
        return "The documents are about \(overflow.formatted()) tokens (~\(words.formatted()) words) too long for the on-device AI. Remove a document or shorten the text, then try again."
    }
}
