import Foundation

extension AnalysisProgress.Model {
    init(documents: [Document], progress: CheckProgress) {
        self.init(documents: documents, steps: Self.makeSteps(for: progress), cancelTitle: "Cancel")
    }

    /// The demo only simulates a check, so it says so and can't be cancelled.
    static func demo(documents: [Document]) -> Self {
        Self(
            documents: documents,
            message: "Example only. In a real check, the on-device AI compares your documents here.",
            steps: makeSteps(for: .comparing)
        )
    }

    private init(documents: [Document], message: String? = nil, steps: [Step], cancelTitle: String? = nil) {
        self.init(
            title: String(inflected: "Checking ^[\(documents.count) document](inflect: true)"),
            message: message,
            legend: .init(documents: documents),
            steps: steps,
            cancelTitle: cancelTitle
        )
    }

    private static func makeSteps(for progress: CheckProgress) -> [Step] {
        let compare = "Compare the documents"
        let confirm = "Check each one again"
        return switch progress {
        case .comparing:
            [.init(title: compare, state: .running(fraction: nil)), .init(title: confirm, state: .waiting)]
        case .confirming(let current, let total):
            [
                .init(
                    title: compare,
                    detail: String(inflected: "^[\(total) possible contradiction](inflect: true)"),
                    state: .done
                ),
                .init(
                    title: confirm,
                    detail: "\(current) of \(total)",
                    state: .running(fraction: Double(current) / Double(total))
                ),
            ]
        }
    }
}

extension StatusMessage.Model {
    static let backToDocuments = "Back to Documents"

    static func failure(_ failure: CheckFailure) -> Self {
        Self(title: failure.title, message: failure.message, actionTitle: backToDocuments, style: .error)
    }

    /// The model misses contradictions, so this must not sound like a guarantee.
    static func noContradictions(in documents: [Document], actionTitle: String? = nil) -> Self {
        Self(
            title: "No Contradictions Found",
            message: "The on-device AI can miss some, so read important documents yourself.",
            legend: .init(documents: documents),
            actionTitle: actionTitle,
            style: .success
        )
    }

    /// The AI did find some, so this must not say that nothing was found.
    static func allDismissed(count: Int, documents: [Document]) -> Self {
        Self(
            title: "No Contradictions Left",
            message: String(inflected: "You marked ^[\(count) finding](inflect: true) as not a contradiction."),
            legend: .init(documents: documents),
            actionTitle: backToDocuments,
            style: .success
        )
    }
}
