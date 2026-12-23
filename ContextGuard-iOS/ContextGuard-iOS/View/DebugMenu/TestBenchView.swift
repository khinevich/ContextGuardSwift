#if DEBUG
import SwiftUI
import FoundationModels

/// One case of the test bench: documents with known contradictions, bundled from
/// `TestBench/`. Read from `TestBenchKey.json`; the full answer key is in `TestBench.md`.
struct TestBenchCase: Decodable, Identifiable {
    let id: String
    let title: String
    let purpose: String
    let files: [String]
    /// "issues", "noIssues" or "tooLong".
    let expectedOutcome: String
    let issues: [Issue]
    /// Pairs that look like contradictions but aren't: any finding here is a false positive.
    let traps: [Note]
    /// Pairs where flagging and not flagging are both acceptable.
    let optional: [Note]

    struct Issue: Decodable {
        let id: String
        /// "core" (factual) or "stretch" (scope, arithmetic, temporal).
        let tier: String
        let expectedSeverity: String
        let summary: String
        let sideA: [Location]
        let sideB: [Location]
    }

    struct Note: Decodable {
        let id: String
        let summary: String
        let locations: [Location]
    }

    struct Location: Decodable {
        let file: String
        let paragraph: Int
        let quote: String
    }

    private enum CodingKeys: String, CodingKey {
        case id, title, purpose, files, expectedOutcome, issues, traps, optional
    }

    init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        purpose = try c.decode(String.self, forKey: .purpose)
        files = try c.decode([String].self, forKey: .files)
        expectedOutcome = try c.decode(String.self, forKey: .expectedOutcome)
        issues = try c.decodeIfPresent([Issue].self, forKey: .issues) ?? []
        traps = try c.decodeIfPresent([Note].self, forKey: .traps) ?? []
        optional = try c.decodeIfPresent([Note].self, forKey: .optional) ?? []
    }

    var expectedText: String {
        switch expectedOutcome {
        case "noIssues":
            return "no issues, any finding is a false positive"
        case "tooLong":
            return "the \"too long\" message on a 4,096-token model (\(issues.count) planted issues)"
        default:
            let core = issues.filter { $0.tier == "core" }.count
            let stretch = issues.count - core
            return stretch == 0 ? "\(core) core issues" : "\(core) core + \(stretch) stretch issues"
        }
    }

    /// The case's documents, titled with their file names so they match the answer key.
    func loadDocuments() -> [Document] {
        files.compactMap { file in
            let name = (file as NSString).deletingPathExtension
            guard let url = Bundle.main.url(forResource: name, withExtension: "txt"),
                  let text = try? String(contentsOf: url, encoding: .utf8) else { return nil }
            return Document(id: UUID(), title: file, content: text)
        }
    }

    static func loadAll() -> [TestBenchCase] {
        struct Key: Decodable { let cases: [TestBenchCase] }
        guard let url = Bundle.main.url(forResource: "TestBenchKey", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let key = try? JSONDecoder().decode(Key.self, from: data) else { return [] }
        return key.cases
    }
}

/// DEBUG-only list of the test bench cases.
struct TestBenchView: View {
    private let cases = TestBenchCase.loadAll()

    var body: some View {
        List(cases) { benchCase in
            NavigationLink {
                TestBenchCaseView(benchCase: benchCase)
            } label: {
                VStack(alignment: .leading, spacing: CTXSpacing.s1) {
                    Text("\(benchCase.id): \(benchCase.title)")
                        .font(CTXFont.headline)
                    Text("\(String(inflected: "^[\(benchCase.files.count) document](inflect: true)")) · Expected: \(benchCase.expectedText)")
                        .font(CTXFont.subheadline)
                        .foregroundStyle(CTXColor.textSecondary)
                }
            }
        }
        .overlay {
            if cases.isEmpty {
                ContentUnavailableView(
                    "No Test Bench",
                    systemImage: CTXSymbol.warning,
                    description: Text("TestBenchKey.json is missing from the app bundle.")
                )
            }
        }
        .navigationTitle("Test Bench")
    }
}

/// One case: preview its documents, run the app's real check on them and show the results.
/// Uses the same states and screens as `ContentView`, without importing.
struct TestBenchCaseView: View {
    let benchCase: TestBenchCase

    @State private var checker = ConsistencyChecker()
    @State private var previewDocument: Document?
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var layout: AppLayout { AppLayout.current(for: sizeClass) }
    private var allFilesLoaded: Bool { checker.documents.count == benchCase.files.count }

    var body: some View {
        Group {
            switch checker.state {
            case .idle:
                documentsView
            case .analyzing:
                AnalysisProgress(model: .init(documents: checker.documents, progress: checker.progress)) {
                    withAnimation { checker.cancelCheck() }
                }
                .padding(.horizontal, CTXSpacing.s6)
                .frame(maxHeight: .infinity)
            case .completed:
                TestBenchResultsView(benchCase: benchCase, findings: checker.findings, documents: checker.documents)
            case .failed(let failure):
                StatusMessage(model: .failure(failure)) {
                    withAnimation { checker.returnToDocuments() }
                }
                .padding(.horizontal, CTXSpacing.s8)
                .frame(maxHeight: .infinity)
            }
        }
        .navigationTitle(benchCase.id)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(checker.state == .analyzing)
        .toolbar {
            if checker.state == .completed {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Documents") {
                        withAnimation { checker.returnToDocuments() }
                    }
                }
                if let fileURL = checker.reportURL {
                    ToolbarItem(placement: .topBarTrailing) {
                        ShareLink(item: fileURL)
                    }
                }
            }
        }
        .sheet(item: $previewDocument) { doc in
            DocumentSheet(model: .init(document: doc)) { previewDocument = nil }
        }
        .onAppear {
            guard checker.documents.isEmpty else { return }
            benchCase.loadDocuments().forEach(checker.addDocument)
        }
        .onDisappear {
            if checker.state == .analyzing { checker.cancelCheck() }
        }
    }

    private var documentsView: some View {
        ScrollView {
            VStack(spacing: layout.sectionSpacing) {
                InfoCard(model: .init(
                    symbol: CTXSymbol.info,
                    tint: .blue,
                    title: benchCase.title,
                    paragraphs: [
                        .body(benchCase.purpose),
                        .detail("**Expected:** \(benchCase.expectedText). Answer key: TestBench.md."),
                    ],
                    style: .compact
                ))

                VStack(spacing: CTXSpacing.s2) {
                    ForEach(checker.documents) { doc in
                        DocumentRow(model: .init(document: doc)) { previewDocument = doc }
                    }
                }

                if let problem = AIStatus.shared.problem {
                    AISetupView(problem: problem)
                } else if allFilesLoaded {
                    PrimaryButton(model: .init(title: "Check for Contradictions", symbol: CTXSymbol.check)) {
                        checker.startCheck()
                    }
                } else {
                    StatusMessage(model: .init(
                        title: "Missing Files",
                        message: "Only \(checker.documents.count) of \(benchCase.files.count) files were found in the app bundle.",
                        style: .error
                    ))
                }
            }
            .padding(.horizontal, layout.horizontalPadding)
            .padding(.vertical, layout.sectionSpacing)
        }
    }
}

/// Results of one case, scored against the answer key: which key issues were found,
/// and a verdict above each finding.
struct TestBenchResultsView: View {
    let benchCase: TestBenchCase
    let findings: [Finding]
    let documents: [Document]

    @State private var selected: Finding?
    @State private var isDetailShown = false
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var layout: AppLayout { AppLayout.current(for: sizeClass) }
    private var issues: [ConsistencyIssue] { findings.map(\.issue) }
    private var score: TestBenchScore { TestBenchScore(issues: issues, benchCase: benchCase, documents: documents) }

    var body: some View {
        let score = score
        ScrollView {
            VStack(alignment: .leading, spacing: CTXSpacing.s6) {
                InfoCard(model: scorecard(score))

                if !benchCase.issues.isEmpty {
                    sectionHeader("Answer Key")
                    VStack(spacing: CTXSpacing.s2) {
                        ForEach(benchCase.issues, id: \.id) { issue in
                            keyRow(issue, foundAs: score.matchedBy[issue.id])
                        }
                    }
                }

                if !issues.isEmpty {
                    sectionHeader("Findings")
                    ForEach(Array(findings.enumerated()), id: \.element.id) { index, finding in
                        VStack(alignment: .leading, spacing: CTXSpacing.s2) {
                            verdictLabel(score.verdicts[index], number: index + 1)
                            SeverityBadge(model: .init(severity: finding.issue.severity))
                            IssueRow(model: .init(finding: finding, documents: documents)) {
                                selected = finding
                                isDetailShown = true
                            }
                            .ctxCard()
                        }
                    }
                }
            }
            .padding(.vertical, CTXSpacing.s6)
            .padding(.horizontal, layout.horizontalPadding)
        }
        .issueSheet(isPresented: $isDetailShown, findings: findings, documents: documents, selected: $selected)
    }

    // MARK: - Scorecard

    private func scorecard(_ score: TestBenchScore) -> InfoCard.Model {
        let core = score.found(tier: "core", in: benchCase)
        let stretch = score.found(tier: "stretch", in: benchCase)
        let falsePositives = score.trapCount + score.unexpectedCount

        var paragraphs: [InfoCard.Model.Paragraph] = []
        switch benchCase.expectedOutcome {
        case "noIssues":
            paragraphs.append(.body(falsePositives == 0 && score.partialCount == 0
                ? "**Passed.** No findings on the clean control."
                : "**Failed.** \(issues.count) findings on a case that has no issues."))
        default:
            var line = "**Core:** \(core.found) of \(core.total) found"
            if stretch.total > 0 { line += " · **Stretch:** \(stretch.found) of \(stretch.total)" }
            paragraphs.append(.body(line))
        }
        if benchCase.expectedOutcome == "tooLong" {
            paragraphs.append(.detail("Expected the \"too long\" message on a 4,096-token model, but this model has \(SystemLanguageModel.default.contextSize.formatted()) tokens, so the documents fit."))
        }
        if !issues.isEmpty {
            let precision = Double(score.matchCount) / Double(issues.count)
            paragraphs.append(.detail("**Findings:** \(score.matchCount) match · \(score.partialCount) partial · \(score.trapCount) trap · \(score.unexpectedCount) not in key. Precision \(precision.formatted(.percent.precision(.fractionLength(0))))."))
        }
        paragraphs.append(.detail("Matching is automatic: same file and same paragraph as the key. Check \"partial\" and \"not in key\" by hand in TestBench.md."))

        let passed = benchCase.expectedOutcome == "noIssues"
            ? falsePositives == 0 && score.partialCount == 0
            : core.found == core.total && falsePositives == 0
        return .init(
            symbol: passed ? CTXSymbol.verified : CTXSymbol.warning,
            tint: passed ? .green : .orange,
            title: "Score Against the Answer Key",
            paragraphs: paragraphs,
            style: .card
        )
    }

    // MARK: - Rows

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(CTXFont.headline)
            .accessibilityAddTraits(.isHeader)
    }

    private func keyRow(_ issue: TestBenchCase.Issue, foundAs number: Int?) -> some View {
        HStack(alignment: .top, spacing: CTXSpacing.s3) {
            Image(systemName: number == nil ? "xmark.circle.fill" : "checkmark.circle.fill")
                .foregroundStyle(number == nil ? CTXTint.red.color : CTXTint.green.color)
                .font(CTXFont.headline)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: CTXSpacing.s1) {
                Text("\(issue.id) · \(issue.tier) · expected \(issue.expectedSeverity)")
                    .font(CTXFont.caption)
                    .foregroundStyle(CTXColor.textSecondary)
                Text(issue.summary)
                    .font(CTXFont.subheadline)
                Text(number.map { "Found as #\($0)" } ?? "Missed")
                    .font(CTXFont.captionBold)
                    .foregroundStyle(number == nil ? CTXTint.red.text : CTXTint.green.text)
            }
            Spacer(minLength: 0)
        }
        .padding(CTXSpacing.s3)
        .frame(maxWidth: .infinity, alignment: .leading)
        .ctxCard()
        .accessibilityElement(children: .combine)
    }

    private func verdictLabel(_ verdict: TestBenchScore.Verdict, number: Int) -> some View {
        let (symbol, tint, text): (String, CTXTint, String) = switch verdict {
        case .match(let issue): ("checkmark.circle.fill", .green, "Matches \(issue.id) (expected \(issue.expectedSeverity))")
        case .duplicate(let issue): ("doc.on.doc.fill", .orange, "Duplicate of \(issue.id)")
        case .partial(let issue): ("circle.lefthalf.filled", .orange, "Partial: one side matches \(issue.id). Check by hand")
        case .optional(let note): ("checkmark.circle", .blue, "Optional \(note.id): flagging is acceptable")
        case .trap(let note): ("xmark.octagon.fill", .red, "False positive: trap \(note.id). \(note.summary)")
        case .unexpected: ("questionmark.circle.fill", .gray, "Not in the answer key. Check by hand")
        }
        return Label("#\(number) · \(text)", systemImage: symbol)
            .font(CTXFont.subheadlineMedium)
            .foregroundStyle(tint.text)
    }
}

#Preview("Test Bench") {
    NavigationStack { TestBenchView() }
}
#endif
