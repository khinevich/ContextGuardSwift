//
//  ComponentModelsSpec.swift
//  ContextGuard-iOSTests
//

import Foundation
import Quick
import Nimble
@testable import ContextGuard_iOS

/// The mappers from the app's types to the models of the UI kit.
final class ComponentModelsSpec: QuickSpec {
    override class func spec() {
        let trip = makeDocument("trip.txt", "Dear parents,\nThe trip costs $15 per student.")
        let update = makeDocument("update.txt", "The trip costs $30 for each person.")

        describe("IssueCard.Model") {
            let issue = makeIssue(
                severity: .medium,
                source: "costs $15 per student", in: "trip.txt",
                target: "costs $30 for each person", in: "update.txt",
                rationale: "The price differs.", fix: "Use one price."
            )

            it("shows number, severity, quotes with paragraph and color, and the fix") {
                let model = IssueCard.Model(issue: issue, number: 2, documents: [trip, update], isExpanded: true)
                expect(model.title).to(equal("Issue #2"))
                expect(model.rationale).to(equal("The price differs."))
                expect(model.severity).to(equal(.init(title: "MEDIUM", level: .medium)))
                expect(model.source).to(equal(.init(
                    heading: "trip.txt", paragraph: 2, text: "costs $15 per student", style: .quote(.document(0))
                )))
                expect(model.target).to(equal(.init(
                    heading: "update.txt", paragraph: 1, text: "costs $30 for each person", style: .quote(.document(1))
                )))
                expect(model.fix).to(equal(.init(heading: "Suggested Fix", text: "Use one price.", style: .suggestion)))
            }

            it("passes on whether the card is open") {
                expect(IssueCard.Model(issue: issue, number: 1, documents: [], isExpanded: false).isExpanded).to(beFalse())
            }

            it("is gray and has no paragraph when the document isn't loaded") {
                let model = IssueCard.Model(issue: issue, number: 1, documents: [update], isExpanded: true)
                expect(model.source.paragraph).to(beNil())
                expect(model.source.style).to(equal(.quote(.gray)))
            }
        }

        describe("SeverityBadge.Model") {
            it("maps every severity") {
                expect(SeverityBadge.Model(severity: .high)).to(equal(.init(title: "HIGH", level: .high)))
                expect(SeverityBadge.Model(severity: .medium)).to(equal(.init(title: "MEDIUM", level: .medium)))
                expect(SeverityBadge.Model(severity: .low)).to(equal(.init(title: "LOW", level: .low)))
            }
        }

        describe("document models") {
            it("show title, length and the given tint") {
                let model = DocumentRow.Model(document: makeDocument("a.txt", "Hello"), tint: .document(1))
                expect(model).to(equal(.init(title: "a.txt", detail: "5 characters", pageText: "Hello", tint: .document(1))))
            }

            it("use the singular for one character") {
                expect(DocumentGridItem.Model(document: makeDocument("a.txt", "x")).detail).to(equal("1 character"))
            }

            it("keep only the start of a long text for the thumbnail, and all of it for the sheet") {
                let long = makeDocument("a.txt", String(repeating: "x", count: 5000))
                expect(DocumentRow.Model(document: long).pageText).to(haveCount(300))
                expect(DocumentSheet.Model(document: long).text).to(haveCount(5000))
            }
        }

        describe("ResultBanner.Model") {
            it("counts issues and documents") {
                expect(ResultBanner.Model(issueCount: 4, documentCount: 2))
                    .to(equal(.init(title: "4 Issues Found", subtitle: "Checked 2 documents", outcome: .issuesFound)))
                expect(ResultBanner.Model(issueCount: 1, documentCount: 1))
                    .to(equal(.init(title: "1 Issue Found", subtitle: "Checked 1 document", outcome: .issuesFound)))
            }

            it("says so when nothing was found") {
                expect(ResultBanner.Model(issueCount: 0, documentCount: 1))
                    .to(equal(.init(title: "No Contradictions Found", subtitle: "Checked 1 document", outcome: .noIssues)))
            }
        }

        describe("AnalysisProgress.Model") {
            it("lists the documents and offers Cancel only for a real check") {
                let real = AnalysisProgress.Model(documents: [trip, update], canCancel: true)
                expect(real.title).to(equal("Analyzing 2 documents…"))
                expect(real.documentNames).to(equal(["trip.txt", "update.txt"]))
                expect(real.cancelTitle).to(equal("Cancel"))
                expect(AnalysisProgress.Model(documents: [trip], canCancel: false).cancelTitle).to(beNil())
            }
        }
    }
}
