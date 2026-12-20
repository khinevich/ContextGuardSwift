//
//  TextRecognizer.swift
//  ContextGuard
//

import CoreGraphics
import Vision

/// OCR for scanned pages. Runs off the main actor so a multi-page scan doesn't freeze the UI.
nonisolated enum TextRecognizer {

    /// Recognized text of all pages: lines joined by newlines, pages separated by a blank line.
    /// Returns an empty string when nothing was recognized.
    @concurrent
    static func text(in pages: [CGImage]) async -> String {
        var pageTexts: [String] = []
        for page in pages {
            var request = RecognizeTextRequest()
            request.recognitionLevel = .accurate
            guard let observations = try? await request.perform(on: page) else { continue }
            let lines = observations.compactMap { $0.topCandidates(1).first?.string }
            if !lines.isEmpty {
                pageTexts.append(lines.joined(separator: "\n"))
            }
        }
        return pageTexts.joined(separator: "\n\n")
    }
}
