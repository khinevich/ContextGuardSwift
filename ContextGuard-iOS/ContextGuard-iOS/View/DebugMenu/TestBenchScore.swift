#if DEBUG
import Foundation

/// Compares a check's findings with a test bench case's answer key.
///
/// A finding side hits a key location when it names the same file and its quote lies in
/// the same paragraph (the app's own `paragraphNumber(containing:)`), or when the two quotes
/// contain each other. A finding matches a key issue when its two sides hit side A and side B
/// (in either order). Key issues are matched one to one, in the order the findings come.
struct TestBenchScore {
    enum Verdict {
        /// Both sides hit this key issue.
        case match(TestBenchCase.Issue)
        /// Both sides hit a key issue that an earlier finding already matched.
        case duplicate(TestBenchCase.Issue)
        /// Only one side hits this key issue: likely right, with a wrong or unresolvable quote.
        case partial(TestBenchCase.Issue)
        /// Touches an allowed-either-way pair, such as an explicitly labelled update.
        case optional(TestBenchCase.Note)
        /// Touches a trap: a pair that looks like a contradiction but isn't one.
        case trap(TestBenchCase.Note)
        /// Not in the key. Check it by hand: a real miss in the key, or a false positive.
        case unexpected
    }

    /// One per finding, in the findings' order.
    let verdicts: [Verdict]
    /// Key issue id → 1-based number of the finding that matched it.
    let matchedBy: [String: Int]

    init(issues: [ConsistencyIssue], benchCase: TestBenchCase, documents: [Document]) {
        var matchedBy: [String: Int] = [:]
        var verdicts: [Verdict] = []

        for (index, finding) in issues.enumerated() {
            let source = Side(file: finding.sourceDocument, quote: finding.sourceText)
            let target = Side(file: finding.targetDocument, quote: finding.targetText)

            func hits(_ side: Side, _ locations: [TestBenchCase.Location]) -> Bool {
                locations.contains { side.hits($0, documents: documents) }
            }
            func fullMatch(_ issue: TestBenchCase.Issue) -> Bool {
                (hits(source, issue.sideA) && hits(target, issue.sideB))
                    || (hits(source, issue.sideB) && hits(target, issue.sideA))
            }
            func touches(_ locations: [TestBenchCase.Location]) -> Bool {
                hits(source, locations) || hits(target, locations)
            }

            if let issue = benchCase.issues.first(where: { matchedBy[$0.id] == nil && fullMatch($0) }) {
                matchedBy[issue.id] = index + 1
                verdicts.append(.match(issue))
            } else if let issue = benchCase.issues.first(where: fullMatch) {
                verdicts.append(.duplicate(issue))
            } else if let issue = benchCase.issues.first(where: { touches($0.sideA + $0.sideB) }) {
                verdicts.append(.partial(issue))
            } else if let note = benchCase.optional.first(where: { touches($0.locations) }) {
                verdicts.append(.optional(note))
            } else if let trap = benchCase.traps.first(where: { touches($0.locations) }) {
                verdicts.append(.trap(trap))
            } else {
                verdicts.append(.unexpected)
            }
        }

        self.verdicts = verdicts
        self.matchedBy = matchedBy
    }

    func found(tier: String, in benchCase: TestBenchCase) -> (found: Int, total: Int) {
        let issues = benchCase.issues.filter { $0.tier == tier }
        return (issues.filter { matchedBy[$0.id] != nil }.count, issues.count)
    }

    var matchCount: Int { verdicts.filter { if case .match = $0 { true } else { false } }.count }
    var trapCount: Int { verdicts.filter { if case .trap = $0 { true } else { false } }.count }
    var unexpectedCount: Int { verdicts.filter { if case .unexpected = $0 { true } else { false } }.count }
    var partialCount: Int { verdicts.filter { if case .partial = $0 { true } else { false } }.count }
}

private struct Side {
    let file: String
    let quote: String

    func hits(_ location: TestBenchCase.Location, documents: [Document]) -> Bool {
        guard Self.sameFile(file, location.file) else { return false }
        if let document = documents.first(where: { Self.sameFile($0.title, location.file) }),
           document.paragraphNumber(containing: quote) == location.paragraph {
            return true
        }
        let found = Self.normalized(quote)
        let expected = Self.normalized(location.quote)
        return !found.isEmpty && (found.contains(expected) || expected.contains(found))
    }

    /// The model sometimes drops the extension or changes the case of a file name.
    private static func sameFile(_ a: String, _ b: String) -> Bool {
        func stem(_ name: String) -> String {
            (name.trimmingCharacters(in: .whitespaces) as NSString).deletingPathExtension.lowercased()
        }
        return stem(a) == stem(b)
    }

    private static func normalized(_ text: String) -> String {
        text.lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}
#endif
