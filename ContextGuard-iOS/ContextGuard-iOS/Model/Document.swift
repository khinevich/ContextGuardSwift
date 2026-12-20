//
//  Document.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 27.02.26.
//

import Foundation

struct Document: Identifiable {
    let id: UUID
    let title: String
    let content: String
}

extension Document {
    /// Non-empty, trimmed lines of the content.
    /// These are the `§N` units in the LLM prompt and the paragraph numbers in the export.
    var paragraphs: [String] {
        content
            .components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }
}

extension Document {
    /// 1-based number of the paragraph that contains `quote` (matched on its first
    /// 30 characters, ignoring case), or `nil` if the model's quote isn't found verbatim.
    func paragraphNumber(containing quote: String) -> Int? {
        let needle = quote.prefix(30)
        guard !needle.isEmpty else { return nil }
        return paragraphs.firstIndex { $0.localizedCaseInsensitiveContains(needle) }.map { $0 + 1 }
    }
}
