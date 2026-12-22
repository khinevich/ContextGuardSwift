import Foundation

/// A contradiction from the last check, and what the user decided about it.
struct Finding: Identifiable {
    enum Status {
        case open
        case solved
        /// The user says it is not a contradiction. Left out of the list and the report.
        case dismissed
    }

    let id = UUID()
    let issue: ConsistencyIssue
    var status: Status = .open
}

extension Finding {
    /// Most serious first. Contradictions of the same severity keep the order of the check.
    static func sorted(_ issues: [ConsistencyIssue]) -> [Finding] {
        Severity.allCases.flatMap { severity in
            issues.filter { $0.severity == severity }.map { Finding(issue: $0) }
        }
    }
}
