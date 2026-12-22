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
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }
}

/// The paragraph a quote comes from.
struct Passage {
    /// Starts at 1.
    let number: Int
    let paragraph: String
    /// The quoted words in `paragraph`.
    let quote: Range<String.Index>
}

extension Document {
    /// 1-based number of the paragraph that contains `quote`, or `nil` if there is none.
    func paragraphNumber(containing quote: String) -> Int? {
        passage(containing: quote)?.number
    }

    /// Looks for the whole quote first, then only for its first 30 characters, because the
    /// model's quotes sometimes drift at the end. The range then ends where the words differ.
    /// Ignores case and typographic variants.
    func passage(containing quote: String) -> Passage? {
        let ignored: Set<String> = ["\"", "'", " "]
        var needle = Self.plainCharacters(of: quote).map { $0.text.lowercased() }
        while let last = needle.last, ignored.contains(last) { needle.removeLast() }
        needle = Array(needle.drop { ignored.contains($0) })
        guard !needle.isEmpty else { return nil }

        let paragraphs = paragraphs.map { text in
            let characters = Self.plainCharacters(of: text)
            return (text: text, characters: characters, plain: characters.map { $0.text.lowercased() })
        }
        for start in [needle, Array(needle.prefix(30))] {
            for (index, paragraph) in paragraphs.enumerated() {
                guard let first = paragraph.plain.firstRange(of: start)?.lowerBound else { continue }
                let length = zip(paragraph.plain[first...], needle).prefix { $0 == $1 }.count
                let range = paragraph.characters[first].range.lowerBound
                    ..< paragraph.characters[first + length - 1].range.upperBound
                return Passage(number: index + 1, paragraph: paragraph.text, quote: range)
            }
        }
        return nil
    }

    /// Straight quotes, simple dashes and single spaces: the model often writes these
    /// where the document has typographic ones.
    nonisolated static func plain(_ text: String) -> String {
        plainCharacters(of: text).map(\.text).joined()
    }

    /// The characters of `plain(_:)`, each with the place in `text` it stands for.
    private nonisolated static func plainCharacters(of text: String) -> [(text: String, range: Range<String.Index>)] {
        var result: [(text: String, range: Range<String.Index>)] = []
        for index in text.indices {
            let end = text.index(after: index)
            let plain = switch text[index] {
            case "‘", "’", "‚", "′": "'"
            case "“", "”", "„", "″": "\""
            case "‐", "‑", "‒", "–", "—", "−": "-"
            case let character where character.isWhitespace: " "
            case let character: String(character)
            }
            if plain == " ", let last = result.last, last.text == " " {
                result[result.count - 1].range = last.range.lowerBound..<end
            } else {
                result.append((plain, index..<end))
            }
        }
        return result
    }
}
