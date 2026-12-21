import Foundation

extension ResultBanner.Model {
    init(issueCount: Int, documentCount: Int) {
        self.init(
            title: issueCount > 0
                ? String(inflected: "^[\(issueCount) Issue](inflect: true) Found")
                : "No Contradictions Found",
            subtitle: String(inflected: "Checked ^[\(documentCount) document](inflect: true)"),
            outcome: issueCount > 0 ? .issuesFound : .noIssues
        )
    }
}

extension AnalysisProgress.Model {
    init(documents: [Document], canCancel: Bool) {
        self.init(
            title: String(inflected: "Analyzing ^[\(documents.count) document](inflect: true)…"),
            message: "The on-device AI is cross-referencing your documents for contradictions.",
            documentNames: documents.map(\.title),
            cancelTitle: canCancel ? "Cancel" : nil
        )
    }
}

extension StatusMessage.Model {
    static func failure(_ message: String) -> Self {
        Self(title: "Something went wrong", message: message, actionTitle: "Try Again", style: .error)
    }

    static func allClear(_ message: String) -> Self {
        Self(title: "All Clear", message: message, style: .success)
    }
}
