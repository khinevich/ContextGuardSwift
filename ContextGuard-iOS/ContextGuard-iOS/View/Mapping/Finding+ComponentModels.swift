import Foundation

extension IssueRow.Model {
    /// - Parameter documents: The checked documents, for the colors of the quotes.
    init(finding: Finding, documents: [Document], isSelected: Bool? = nil) {
        func quote(_ text: String, from title: String) -> Quote {
            Quote(text: text, document: title, tint: DocumentTint.tint(for: title, among: documents.map(\.title)))
        }
        let issue = finding.issue
        self.init(
            rationale: issue.rationale,
            source: quote(issue.sourceText, from: issue.sourceDocument),
            target: quote(issue.targetText, from: issue.targetDocument),
            isSolved: finding.status == .solved,
            isSelected: isSelected
        )
    }
}

extension SeverityBadge.Model {
    init(severity: Severity) {
        let level: Level = switch severity {
        case .high: .high
        case .medium: .medium
        case .low: .low
        }
        self.init(title: severity.label, level: level)
    }
}

extension PassageBlock.Model {
    /// Shows the document's own words where the quote was found, because the model's copy can differ a little.
    init(quote: String, from title: String, among documents: [Document]) {
        let tint = DocumentTint.tint(for: title, among: documents.map(\.title))
        guard let passage = documents.first(where: { $0.title == title })?.passage(containing: quote) else {
            self.init(document: title, quote: quote, tint: tint)
            return
        }
        let text = passage.paragraph
        self.init(
            document: title,
            paragraph: passage.number,
            before: String(text[..<passage.quote.lowerBound]),
            quote: String(text[passage.quote]),
            after: String(text[passage.quote.upperBound...]),
            tint: tint
        )
    }
}

extension DocumentLegend.Model {
    init(documents: [Document]) {
        let titles = documents.map(\.title)
        self.init(documents: titles.map { .init(name: $0, tint: DocumentTint.tint(for: $0, among: titles)) })
    }
}
