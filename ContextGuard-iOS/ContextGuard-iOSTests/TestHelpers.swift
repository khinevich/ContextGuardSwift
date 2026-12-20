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
        severity: severity,
        rationale: rationale,
        sourceText: source,
        sourceDocument: sourceDocument,
        targetText: target,
        targetDocument: targetDocument,
        suggestedFix: fix
    )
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
func writePDF(named name: String, in folder: URL, text: String?) -> URL {
    let url = folder.appendingPathComponent(name)
    let page = CGRect(x: 0, y: 0, width: 612, height: 792)
    let data = UIGraphicsPDFRenderer(bounds: page).pdfData { context in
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
