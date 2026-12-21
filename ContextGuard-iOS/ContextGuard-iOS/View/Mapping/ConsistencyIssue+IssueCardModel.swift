import Foundation

extension IssueCard.Model {
    /// - Parameters:
    ///   - number: Position in the list, starting at 1.
    ///   - documents: The checked documents, for the colors and the paragraph of each quote.
    init(issue: ConsistencyIssue, number: Int, documents: [Document], isExpanded: Bool) {
        self.init(
            title: "Issue #\(number)",
            rationale: issue.rationale,
            severity: .init(severity: issue.severity),
            source: .init(quote: issue.sourceText, from: issue.sourceDocument, among: documents),
            target: .init(quote: issue.targetText, from: issue.targetDocument, among: documents),
            fix: .init(heading: "Suggested Fix", text: issue.suggestedFix, style: .suggestion),
            isExpanded: isExpanded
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
    init(quote: String, from title: String, among documents: [Document]) {
        self.init(
            heading: title,
            paragraph: documents.first { $0.title == title }?.paragraphNumber(containing: quote),
            text: quote,
            style: .quote(DocumentTint.tint(for: title, among: documents.map(\.title)))
        )
    }
}
