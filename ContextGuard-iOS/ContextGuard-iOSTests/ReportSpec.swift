//
//  ReportSpec.swift
//  ContextGuard-iOSTests
//

import Foundation
import Quick
import Nimble
@testable import ContextGuard_iOS

final class ReportSpec: QuickSpec {
    override class func spec() {
        describe("exportAsText") {
            var checker: ConsistencyChecker!

            beforeEach {
                checker = ConsistencyChecker()
                checker.addDocument(makeDocument("trip.txt", "Dear parents,\nThe trip costs $15 per student."))
                checker.addDocument(makeDocument("update.txt", "The trip costs $30 for each person."))
            }

            it("uses singular and plural counts") {
                checker.issues = [makeIssue(source: "x", in: "trip.txt", target: "y", in: "update.txt")]
                let report = checker.exportAsText()
                expect(report).to(contain("Checked 2 documents", "Found 1 issue\n"))
            }

            it("lists each issue with severity, quotes, paragraphs and fix") {
                checker.issues = [makeIssue(
                    severity: .medium,
                    source: "costs $15 per student", in: "trip.txt",
                    target: "costs $30 for each person", in: "update.txt",
                    fix: "Use one price."
                )]
                let report = checker.exportAsText()
                expect(report).to(contain(
                    "Issue #1 [MEDIUM]",
                    "trip.txt (Paragraph 2):",
                    "\"costs $15 per student\"",
                    "update.txt (Paragraph 1):",
                    "Suggested Fix: Use one price."
                ))
            }

            it("leaves out the paragraph when the quote isn't found") {
                checker.issues = [makeIssue(source: "not in the text", in: "trip.txt", target: "nor this", in: "update.txt")]
                let report = checker.exportAsText()
                expect(report).to(contain("  trip.txt:\n"))
                expect(report).toNot(contain("Paragraph"))
            }
        }

        describe("Severity.label") {
            it("is the upper-case case name") {
                expect([Severity.high, .medium, .low].map(\.label)).to(equal(["HIGH", "MEDIUM", "LOW"]))
            }
        }
    }
}
