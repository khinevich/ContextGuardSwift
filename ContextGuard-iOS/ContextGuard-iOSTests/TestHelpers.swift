//
//  TestHelpers.swift
//  ContextGuard-iOSTests
//

import Foundation
import UIKit
@testable import ContextGuard_iOS

func makeDocument(_ title: String, _ content: String) -> Document {
    Document(id: UUID(), title: title, content: content)
}

func makeIssue(
    severity: Severity = .high,
    source: String, in sourceDocument: String,
    target: String, in targetDocument: String,
    rationale: String = "The two passages disagree.",
    fix: String = "Use one value in both places."
) -> ConsistencyIssue {
    ConsistencyIssue(
        sourceDocument: sourceDocument,
        sourceText: source,
        targetDocument: targetDocument,
        targetText: target,
        rationale: rationale,
        severity: severity,
        suggestedFix: fix
    )
}

/// A finder the test controls. Each check waits until the test answers it, so a test can
/// cancel or restart a check while it runs.
final class FakeFinder: ContradictionFinder {
    var unavailable: CheckFailure?
    var overflow: Int?
    /// When set, `tokenOverflow` waits like `candidates` does.
    var countingWaits = false
    private(set) var prompts: [String] = []
    private var waiting: [CheckedContinuation<[ConsistencyIssue], any Error>] = []

    /// Checks that wait for an answer.
    var waitingCount: Int { waiting.count }

    func tokenOverflow(of prompt: String) async -> Int? {
        if countingWaits { _ = try? await answer() }
        return overflow
    }

    func candidates(in prompt: String) async throws -> [ConsistencyIssue] {
        prompts.append(prompt)
        return try await answer()
    }

    /// The verdict on each pair of passages. Confirms everything unless a test changes it.
    var verdict: (_ first: String, _ second: String) async throws -> Bool = { _, _ in true }
    private(set) var judgedPairs: [[String]] = []

    func isContradiction(_ first: String, _ second: String) async throws -> Bool {
        judgedPairs.append([first, second])
        return try await verdict(first, second)
    }

    /// Answers the check that has waited longest.
    func finishNext(_ result: Result<[ConsistencyIssue], any Error> = .success([])) {
        waiting.removeFirst().resume(with: result)
    }

    private func answer() async throws -> [ConsistencyIssue] {
        try await withCheckedThrowingContinuation { waiting.append($0) }
    }
}

/// A fresh folder in the temporary directory, removed by the caller.
func makeTemporaryFolder() -> URL {
    let url = FileManager.default.temporaryDirectory
        .appendingPathComponent("ContextGuardSpecs-\(UUID().uuidString)", isDirectory: true)
    try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    return url
}

/// Writes a one-page PDF. With `text`, the text is drawn as real (selectable) text;
/// without it, the page only has a filled rectangle, like a scanned image.
@discardableResult
func writePDF(named name: String, in folder: URL, text: String?, password: String? = nil) -> URL {
    let url = folder.appendingPathComponent(name)
    let page = CGRect(x: 0, y: 0, width: 612, height: 792)
    let format = UIGraphicsPDFRendererFormat()
    if let password {
        format.documentInfo = [kCGPDFContextUserPassword as String: password, kCGPDFContextOwnerPassword as String: password]
    }
    let data = UIGraphicsPDFRenderer(bounds: page, format: format).pdfData { context in
        context.beginPage()
        if let text {
            (text as NSString).draw(
                in: page.insetBy(dx: 72, dy: 72),
                withAttributes: [.font: UIFont.systemFont(ofSize: 12)]
            )
        } else {
            UIColor.gray.setFill()
            context.fill(page.insetBy(dx: 72, dy: 72))
        }
    }
    try? data.write(to: url)
    return url
}
