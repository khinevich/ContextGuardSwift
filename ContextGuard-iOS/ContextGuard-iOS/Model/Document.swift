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
