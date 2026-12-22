//
//  ConsistencyChecker.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 27.02.26.
//

import Foundation
import Observation
import PDFKit

@MainActor
@Observable
class ConsistencyChecker {

    /// Hard limit — keeps total text within Foundation Models' 4096-token context window.
    /// 3 docs × ~700 words each ≈ 2100 words ≈ 3000 tokens, leaving room for prompt + output.
    static let maxDocuments = 3

    var documents: [Document] = []
    /// Everything the last check found, also what the user dismissed. Most serious first.
    private var allFindings: [Finding] = []
    var state: CheckingState = .idle
    /// How far the check is while `state` is `.analyzing`.
    private(set) var progress: CheckProgress = .comparing
    /// Text report of the last completed check. Follows what the user solves and dismisses.
    private(set) var reportURL: URL?

    /// One folder per checker, so two iPad windows don't overwrite each other's report.
    private let reportFolder = FileManager.default.temporaryDirectory
        .appendingPathComponent("Report-\(UUID().uuidString)", isDirectory: true)

    private var checkTask: Task<Void, Never>?
    private let finder: any ContradictionFinder

    /// - Parameter finder: `nil` = Apple's on-device model.
    init(finder: (any ContradictionFinder)? = nil) {
        self.finder = finder ?? OnDeviceContradictionFinder()
    }

    var canAddMore: Bool { remainingSlots > 0 }
    var remainingSlots: Int { Self.maxDocuments - documents.count }

    // MARK: - Findings

    /// The contradictions the results show, most serious first.
    var findings: [Finding] { allFindings.filter { $0.status != .dismissed } }
    var dismissedCount: Int { allFindings.count - findings.count }

    var issues: [ConsistencyIssue] {
        get { findings.map(\.issue) }
        set { allFindings = Finding.sorted(newValue) }
    }

    func toggleSolved(_ id: Finding.ID) {
        update { finding in
            guard finding.id == id else { return }
            finding.status = finding.status == .solved ? .open : .solved
        }
    }

    /// Takes a finding that is not a contradiction out of the results and the report.
    func dismiss(_ id: Finding.ID) {
        update { if $0.id == id { $0.status = .dismissed } }
    }

    func restoreDismissed() {
        update { if $0.status == .dismissed { $0.status = .open } }
    }

    private func update(_ change: (inout Finding) -> Void) {
        for index in allFindings.indices { change(&allFindings[index]) }
        if reportURL != nil { reportURL = writeReportFile() }
    }

    // MARK: - Document Management

    func addDocument(_ document: Document) {
        guard canAddMore else { return }
        documents.append(Document(
            id: document.id,
            title: uniqueTitle(for: document.title),
            content: document.content
        ))
    }

    /// Titles identify documents in the prompt tags, the documents' colors and
    /// paragraph lookups, so they must be unique: "Notes.txt" → "Notes 2.txt".
    private func uniqueTitle(for title: String) -> String {
        let existing = Set(documents.map(\.title))
        guard existing.contains(title) else { return title }

        let name = title as NSString
        let base = name.deletingPathExtension
        let ext = name.pathExtension
        var number = 2
        while true {
            let candidate = ext.isEmpty ? "\(base) \(number)" : "\(base) \(number).\(ext)"
            if !existing.contains(candidate) { return candidate }
            number += 1
        }
    }

    func removeDocument(id: UUID) {
        documents.removeAll { $0.id == id }
    }

    func clear() {
        returnToDocuments()
        documents.removeAll()
    }

    /// Leaves an error or result screen but keeps the loaded documents,
    /// so the user can fix the cause (e.g. enable Apple Intelligence) and run the check again.
    /// Stops a check that is still running.
    func returnToDocuments() {
        checkTask?.cancel()
        checkTask = nil
        allFindings.removeAll()
        progress = .comparing
        deleteReportFile()
        state = .idle
    }

    // MARK: - File Import

    /// Imports files until the document limit is reached. Unreadable files don't use a slot.
    /// - Returns: user-facing messages for unreadable files and files over the limit.
    @discardableResult
    func importFiles(from urls: [URL]) -> [String] {
        var problems: [String] = []
        var overLimit = 0
        for url in urls {
            guard canAddMore else {
                overLimit += 1
                continue
            }
            do {
                addDocument(try loadDocument(from: url))
            } catch {
                problems.append("\(url.lastPathComponent): \(error.message)")
            }
        }
        if overLimit > 0 {
            problems.append(String(AttributedString(localized: "^[\(overLimit) file](inflect: true) not imported: you can check up to \(Self.maxDocuments) documents at a time because of the on-device AI's token limit.").characters))
        }
        return problems
    }

    private enum ImportProblem: Error {
        case unreadable, noText, noTextInPDF, passwordProtected

        var message: String {
            switch self {
            case .unreadable:        "the text could not be read."
            case .noText:            "the file has no text."
            case .noTextInPDF:       "no selectable text found. For a scanned PDF, use Scan Files instead."
            case .passwordProtected: "the PDF is password-protected."
            }
        }
    }

    private func loadDocument(from url: URL) throws(ImportProblem) -> Document {
        // Returns false for URLs that need no scoped access; those are still readable.
        let didStartAccess = url.startAccessingSecurityScopedResource()
        defer {
            if didStartAccess { url.stopAccessingSecurityScopedResource() }
        }

        let content: String
        if url.pathExtension.lowercased() == "pdf" {
            guard let pdf = PDFDocument(url: url) else { throw .unreadable }
            guard !pdf.isLocked else { throw .passwordProtected }
            guard let text = PDFTextExtractor.text(from: pdf) else { throw .noTextInPDF }
            content = text
        } else {
            guard let text = Self.readPlainText(from: url) else { throw .unreadable }
            content = text
        }

        let document = Document(id: UUID(), title: url.lastPathComponent, content: content)
        guard !document.paragraphs.isEmpty else { throw .noText }
        return document
    }

    /// UTF-8 first, then the encoding Foundation detects (e.g. UTF-16 with a BOM),
    /// then Windows-1252, the usual encoding of older Western-European text files.
    private static func readPlainText(from url: URL) -> String? {
        if let text = try? String(contentsOf: url, encoding: .utf8) { return text }
        var detected: String.Encoding = .utf8
        if let text = try? String(contentsOf: url, usedEncoding: &detected) { return text }
        return try? String(contentsOf: url, encoding: .windowsCP1252)
    }

    // MARK: - Chunking

    /// Builds labeled chunks for the LLM prompt.
    /// Format: `[filename.txt §N] paragraph text`
    /// Compact tag saves ~120 tokens vs the old verbose format.
    func buildChunkedText() -> String {
        var chunks: [String] = []
        for doc in documents {
            for (i, paragraph) in doc.paragraphs.enumerated() {
                chunks.append("[\(doc.title) §\(i + 1)] \(paragraph)")
            }
        }
        return chunks.joined(separator: "\n")
    }

    /// Locates which paragraph a quoted text belongs to in a document.
    /// Used in export only — the LLM returns quotes, we resolve locations.
    func locateParagraph(quote: String, inDocument title: String) -> Int {
        documents.first { $0.title == title }?.paragraphNumber(containing: quote) ?? 0
    }

    // MARK: - Run Check

    /// Starts a check. Ignored while one is already running, so a double tap starts only one.
    func startCheck() {
        guard !documents.isEmpty, state != .analyzing else { return }
        state = .analyzing
        progress = .comparing
        allFindings.removeAll()
        deleteReportFile()

        checkTask = Task { await runCheck() }
    }

    /// Stops a running check and returns to the loaded documents.
    func cancelCheck() {
        returnToDocuments()
    }

    /// A cancelled check must not touch the state: by then, a new check can be running.
    private func runCheck() async {
        if let failure = finder.unavailable {
            state = .failed(failure)
            return
        }

        let prompt = buildChunkedText()
        let overflow = await finder.tokenOverflow(of: prompt)
        guard !Task.isCancelled else { return }
        if let overflow {
            state = .failed(AnalysisErrorMessage.tooLong(byTokens: overflow))
            return
        }

        do {
            let foundIssues = try await confirmed(candidates(from: finder.candidates(in: prompt)))
            guard !Task.isCancelled else { return }
            complete(with: foundIssues)
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed(AnalysisErrorMessage.failure(for: error))
        }
    }

    private func complete(with foundIssues: [ConsistencyIssue]) {
        issues = foundIssues
        reportURL = writeReportFile()
        state = .completed
    }

    /// A possible contradiction and the two full paragraphs its quotes come from.
    private struct Candidate {
        let issue: ConsistencyIssue
        let first: String
        let second: String
    }

    /// Drops what can't be right without asking the model again: quotes that aren't in the
    /// named document, a passage compared with itself, and repeated issues.
    private func candidates(from found: [ConsistencyIssue]) -> [Candidate] {
        var seen: Set<Set<String>> = []
        return found.compactMap { issue in
            var issue = issue
            issue.sourceDocument = loadedTitle(for: issue.sourceDocument)
            issue.targetDocument = loadedTitle(for: issue.targetDocument)

            guard let source = passage(issue.sourceText, in: issue.sourceDocument),
                  let target = passage(issue.targetText, in: issue.targetDocument),
                  source.quote != target.quote,
                  seen.insert([source.id, target.id]).inserted
            else { return nil }

            // Two halves of one paragraph: only the quotes tell them apart.
            let isSameParagraph = source.paragraph == target.paragraph
            return Candidate(
                issue: issue,
                first: isSameParagraph ? issue.sourceText : source.paragraph,
                second: isSameParagraph ? issue.targetText : target.paragraph
            )
        }
    }

    private func passage(_ text: String, in title: String) -> (id: String, quote: String, paragraph: String)? {
        guard let document = documents.first(where: { $0.title == title }),
              let number = document.paragraphNumber(containing: text) else { return nil }
        let quote = Document.plain(text).lowercased()
        return ("\(title) §\(number) \(quote)", quote, document.paragraphs[number - 1])
    }

    /// Keeps the candidates the model confirms. If it could not judge one and confirmed no
    /// other, this throws: "no contradictions" would be a false promise then.
    private func confirmed(_ candidates: [Candidate]) async throws -> [ConsistencyIssue] {
        var confirmed: [ConsistencyIssue] = []
        var failure: (any Error)?
        for (index, candidate) in candidates.enumerated() {
            try Task.checkCancellation()
            progress = .confirming(current: index + 1, total: candidates.count)
            do {
                if try await finder.isContradiction(candidate.first, candidate.second) {
                    confirmed.append(candidate.issue)
                }
            } catch {
                failure = error
            }
        }
        if confirmed.isEmpty, let failure { throw failure }
        return confirmed
    }

    /// The model sometimes writes "Trip" or "[trip.txt §2]" instead of "trip.txt". Returns the
    /// title of the document it means, or the name unchanged if that isn't clear.
    private func loadedTitle(for name: String) -> String {
        let titles = documents.map(\.title)
        if titles.contains(name) { return name }

        func stem(_ title: String) -> String { (title as NSString).deletingPathExtension.lowercased() }
        let bare = name
            .replacingOccurrences(of: #"\s*§\s*\d+"#, with: "", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "[]\"'").union(.whitespacesAndNewlines))
        if let title = titles.first(where: { $0.lowercased() == bare.lowercased() }) { return title }
        let sameStem = titles.filter { stem($0) == stem(bare) }
        return sameStem.count == 1 ? sameStem[0] : name
    }

    // MARK: - Export

    func exportAsText() -> String {
        var report = "Context Guard — Consistency Report\n"
        report += String(AttributedString(localized: "Checked ^[\(documents.count) document](inflect: true)\n").characters)
        report += String(AttributedString(localized: "Found ^[\(issues.count) issue](inflect: true)\n").characters)
        report += String(repeating: "=", count: 40) + "\n\n"

        for (index, finding) in findings.enumerated() {
            let issue = finding.issue
            let srcP = locateParagraph(quote: issue.sourceText, inDocument: issue.sourceDocument)
            let tgtP = locateParagraph(quote: issue.targetText, inDocument: issue.targetDocument)

            report += "Issue #\(index + 1) [\(issue.severity.label)]\(finding.status == .solved ? " (solved)" : "")\n"
            report += issue.rationale + "\n\n"
            report += "  \(issue.sourceDocument)"
            if srcP > 0 { report += " (Paragraph \(srcP))" }
            report += ":\n  \"\(issue.sourceText)\"\n\n"
            report += "  \(issue.targetDocument)"
            if tgtP > 0 { report += " (Paragraph \(tgtP))" }
            report += ":\n  \"\(issue.targetText)\"\n\n"
            report += "  Suggested Fix: \(issue.suggestedFix)\n"
            report += String(repeating: "-", count: 40) + "\n\n"
        }

        return report
    }

    private func writeReportFile() -> URL? {
        let text = exportAsText()
        let url = reportFolder.appendingPathComponent("ContextGuard_Report.txt")
        do {
            try FileManager.default.createDirectory(at: reportFolder, withIntermediateDirectories: true)
            try text.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }

    private func deleteReportFile() {
        guard reportURL != nil else { return }
        reportURL = nil
        try? FileManager.default.removeItem(at: reportFolder)
    }
}
