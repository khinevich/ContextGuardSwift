//
//  ConsistencyChecker.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 27.02.26.
//

import Foundation
import Observation
import PDFKit

#if canImport(FoundationModels)
import FoundationModels
#endif

@available(iOS 26.0, *)
@MainActor
@Observable
class ConsistencyChecker {

    /// Hard limit — keeps total text within Foundation Models' 4096-token context window.
    /// 3 docs × ~700 words each ≈ 2100 words ≈ 3000 tokens, leaving room for prompt + output.
    static let maxDocuments = 3

    var documents: [Document] = []
    var issues: [ConsistencyIssue] = []
    var state: CheckingState = .idle
    /// Text report of the last completed check, written once when the check finishes.
    private(set) var reportURL: URL?

    var canAddMore: Bool { remainingSlots > 0 }
    var remainingSlots: Int { Self.maxDocuments - documents.count }

    // MARK: - Document Management

    func addDocument(_ document: Document) {
        guard canAddMore else { return }
        documents.append(Document(
            id: document.id,
            title: uniqueTitle(for: document.title),
            content: document.content
        ))
    }

    /// Titles identify documents in the prompt tags, the issue cards' colors and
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
        documents.removeAll()
        issues.removeAll()
        reportURL = nil
        state = .idle
    }

    /// Leaves an error or result screen but keeps the loaded documents,
    /// so the user can fix the cause (e.g. enable Apple Intelligence) and run the check again.
    func returnToDocuments() {
        issues.removeAll()
        reportURL = nil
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
            if let document = loadDocument(from: url) {
                addDocument(document)
            } else if url.pathExtension.lowercased() == "pdf" {
                problems.append("\(url.lastPathComponent): no selectable text found. For a scanned PDF, use Scan Files instead.")
            } else {
                problems.append("\(url.lastPathComponent): the text could not be read.")
            }
        }
        if overLimit > 0 {
            problems.append(String(AttributedString(localized: "^[\(overLimit) file](inflect: true) not imported: you can check up to \(Self.maxDocuments) documents at a time because of the on-device AI's token limit.").characters))
        }
        return problems
    }

    private func loadDocument(from url: URL) -> Document? {
        // Returns false for URLs that need no scoped access; those are still readable.
        let didStartAccess = url.startAccessingSecurityScopedResource()
        defer {
            if didStartAccess { url.stopAccessingSecurityScopedResource() }
        }

        let title = url.lastPathComponent
        let text: String?

        if url.pathExtension.lowercased() == "pdf" {
            text = extractTextFromPDF(url: url)
        } else {
            text = Self.readPlainText(from: url)
        }

        guard let content = text, !content.isEmpty else { return nil }
        return Document(id: UUID(), title: title, content: content)
    }

    /// UTF-8 first, then the encoding Foundation detects (e.g. UTF-16 with a BOM),
    /// then Windows-1252, the usual encoding of older Western-European text files.
    private static func readPlainText(from url: URL) -> String? {
        if let text = try? String(contentsOf: url, encoding: .utf8) { return text }
        var detected: String.Encoding = .utf8
        if let text = try? String(contentsOf: url, usedEncoding: &detected) { return text }
        return try? String(contentsOf: url, encoding: .windowsCP1252)
    }

    private func extractTextFromPDF(url: URL) -> String? {
        guard let pdf = PDFDocument(url: url) else { return nil }
        return PDFTextExtractor.text(from: pdf)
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
        guard let doc = documents.first(where: { $0.title == title }) else { return 0 }
        for (i, paragraph) in doc.paragraphs.enumerated() {
            if paragraph.localizedCaseInsensitiveContains(quote.prefix(30)) {
                return i + 1
            }
        }
        return 0
    }

    // MARK: - Run Check

    func runCheck() async {
        guard !documents.isEmpty else { return }
        state = .analyzing
        issues.removeAll()

        #if canImport(FoundationModels)
        await runCheckWithFoundationModels()
        #else
        await runCheckMock()
        #endif
    }

    #if canImport(FoundationModels)
    private func runCheckWithFoundationModels() async {
        let model = SystemLanguageModel.default
        switch model.availability {
        case .available:
            break
        case .unavailable(.appleIntelligenceNotEnabled):
            state = .failed("Please enable Apple Intelligence in Settings → Apple Intelligence & Siri.")
            return
        case .unavailable(.deviceNotEligible):
            state = .failed("This device does not support Apple Intelligence.")
            return
        case .unavailable(.modelNotReady):
            state = .failed("The AI model is still downloading. Please try again later.")
            return
        case .unavailable:
            state = .failed("Apple Intelligence is not available.")
            return
        }

        let session = LanguageModelSession(instructions: """
            You find factual contradictions in text chunks. Each chunk is tagged \
            [filename §N] where N is the paragraph number.

            A contradiction: the SAME entity with CONFLICTING facts across chunks.

            Flag: different destinations, dates, prices, rules, or facts about the same thing.

            Do NOT flag:
            - Different wording saying the same thing
            - One document having more detail than another
            - Opinions or subjective descriptions
            - Information present in one document but absent in another

            sourceDocument/targetDocument: use ONLY the filename (e.g. "File.txt").
            sourceText/targetText: quote the key conflicting phrase, under 15 words, verbatim.
            If no contradictions exist, return an empty array.
            """)

        do {
            let response = try await session.respond(
                to: buildChunkedText(),
                generating: [ConsistencyIssue].self
            )
            complete(with: response.content)
        } catch let error as LanguageModelSession.GenerationError {
            switch error {
            case .exceededContextWindowSize:
                state = .failed("Documents are too long. Try shorter documents or fewer files.")
            case .guardrailViolation:
                state = .failed("Content triggered a safety filter. Try different documents.")
            default:
                state = .failed("Analysis failed: \(error.localizedDescription)")
            }
        } catch {
            state = .failed("Unexpected error: \(error.localizedDescription)")
        }
    }
    #endif

    // MARK: - Mock Fallback

    private func runCheckMock() async {
        try? await Task.sleep(for: .seconds(2))

        let titles = documents.map(\.title)
        let allContent = documents.map(\.content).joined(separator: " ")

        if titles.contains("DemoScienceMuseumTrip.txt") && titles.contains("Teacher_Trip_Update.txt") {
            complete(with: DemoData.twoDocIssues)
        } else if allContent.contains("sun hat") && allContent.contains("Hats are not allowed") {
            complete(with: DemoData.singleDocIssues)
        } else {
            state = .failed(
                "On-device AI (Apple Intelligence) is not available in this environment. " +
                "To run a real consistency check, open this project in Xcode 26 and deploy " +
                "to a physical device with Apple Intelligence enabled.\n\n" +
                "Tap \"Interactive Demo\" on the home screen to see how the app works."
            )
            return
        }
    }

    private func complete(with foundIssues: [ConsistencyIssue]) {
        issues = foundIssues
        reportURL = writeReportFile()
        state = .completed
    }

    // MARK: - Export

    func exportAsText() -> String {
        var report = "Context Guard — Consistency Report\n"
        report += String(AttributedString(localized: "Checked ^[\(documents.count) document](inflect: true)\n").characters)
        report += String(AttributedString(localized: "Found ^[\(issues.count) issue](inflect: true)\n").characters)
        report += String(repeating: "=", count: 40) + "\n\n"

        for (index, issue) in issues.enumerated() {
            let srcP = locateParagraph(quote: issue.sourceText, inDocument: issue.sourceDocument)
            let tgtP = locateParagraph(quote: issue.targetText, inDocument: issue.targetDocument)

            report += "Issue #\(index + 1) [\(issue.severity.uppercased())]\n"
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
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("ContextGuard_Report.txt")
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }
}
