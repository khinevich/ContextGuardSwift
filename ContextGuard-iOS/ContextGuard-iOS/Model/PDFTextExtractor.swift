//
//  PDFTextExtractor.swift
//  ContextGuard
//

import Foundation
import PDFKit

/// Extracts a PDF's text as one paragraph per line.
///
/// PDFKit returns every *visual* line on its own line. Chunking that directly would
/// give each wrapped line its own `[file §N]` tag, wasting the 4096-token budget and
/// reporting line numbers as paragraph numbers. This joins wrapped lines back together.
nonisolated enum PDFTextExtractor {

    static func text(from pdf: PDFDocument) -> String? {
        var pages: [String] = []
        for index in 0..<pdf.pageCount {
            guard let pageText = pdf.page(at: index)?.string else { continue }
            let paragraphs = paragraphs(fromLines: pageText.components(separatedBy: .newlines))
            if !paragraphs.isEmpty {
                pages.append(paragraphs.joined(separator: "\n"))
            }
        }
        let text = pages.joined(separator: "\n")
        return text.isEmpty ? nil : text
    }

    /// Joins wrapped lines into paragraphs. A line continues into the next one only when
    /// it looks wrapped: it is about full width and does not end a sentence, and the next
    /// line is not a heading or list item. PDFs whose text PDFKit already returns as
    /// paragraphs pass through unchanged.
    static func paragraphs(fromLines rawLines: [String]) -> [String] {
        let lines = rawLines.map { $0.trimmingCharacters(in: .whitespaces) }
        let lengths = lines.map(\.count).filter { $0 > 0 }.sorted()
        guard !lengths.isEmpty else { return [] }

        // Length of a full line; the 80th percentile so headings and short lines don't skew it.
        let fullLineLength = Double(lengths[Int(Double(lengths.count - 1) * 0.8)])

        var paragraphs: [String] = []
        var current = ""

        func finishParagraph() {
            if !current.isEmpty {
                paragraphs.append(current)
                current = ""
            }
        }

        for (index, line) in lines.enumerated() {
            if line.isEmpty {
                finishParagraph()
                continue
            }

            if current.isEmpty {
                current = line
            } else if current.hasSuffix("-") {
                current += line   // word or compound split across lines
            } else {
                current += " " + line
            }

            let nextLine = index + 1 < lines.count ? lines[index + 1] : ""
            let isFullWidth = Double(line.count) >= fullLineLength * 0.75
            let endsSentence = line.last.map { ".:!?".contains($0) } ?? true
            let isWrapped = isFullWidth && !endsSentence
                && !startsListItem(nextLine) && !isHeading(nextLine)
            if !isWrapped {
                finishParagraph()
            }
        }
        finishParagraph()
        return paragraphs
    }

    /// Short all-caps line, e.g. "OPERATING HOURS:".
    private static func isHeading(_ line: String) -> Bool {
        line.count < 60 && line.contains(where: \.isLetter) && line == line.uppercased()
    }

    private static func startsListItem(_ line: String) -> Bool {
        ["- ", "• ", "* ", "– "].contains { line.hasPrefix($0) }
            || line.range(of: #"^\d+[.)]\s"#, options: .regularExpression) != nil
    }
}
