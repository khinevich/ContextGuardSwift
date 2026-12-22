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

        describe("IssueRow.Model") {
            let issue = makeIssue(
                source: "costs $15 per student", in: "trip.txt",
                target: "costs $30 for each person", in: "update.txt",
                rationale: "The price differs."
            )

            it("shows the rationale and both quotes in the colors of their documents") {
                expect(IssueRow.Model(finding: Finding(issue: issue), documents: [trip, update])).to(equal(.init(
                    rationale: "The price differs.",
                    source: .init(text: "costs $15 per student", document: "trip.txt", tint: .document(0)),
                    target: .init(text: "costs $30 for each person", document: "update.txt", tint: .document(1))
                )))
            }

            it("passes on whether it is solved and selected") {
                let model = IssueRow.Model(finding: Finding(issue: issue, status: .solved), documents: [], isSelected: true)
                expect(model.isSolved).to(beTrue())
                expect(model.isSelected).to(beTrue())
                expect(model.source.tint).to(equal(.gray))
            }
        }

        describe("PassageBlock.Model") {
            it("shows the whole paragraph around the document's own words") {
                expect(PassageBlock.Model(quote: "COSTS $15", from: "trip.txt", among: [trip, update])).to(equal(.init(
                    document: "trip.txt", paragraph: 2,
                    before: "The trip ", quote: "costs $15", after: " per student.", tint: .document(0)
                )))
            }

            it("shows only the quote when it isn't in the document") {
                expect(PassageBlock.Model(quote: "costs $99", from: "trip.txt", among: [trip, update]))
                    .to(equal(.init(document: "trip.txt", quote: "costs $99", tint: .document(0))))
                expect(PassageBlock.Model(quote: "costs $15", from: "other.txt", among: [trip, update]))
                    .to(equal(.init(document: "other.txt", quote: "costs $15", tint: .gray)))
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

        describe("StatusMessage.Model") {
            it("doesn't promise that a text without findings has no contradictions") {
                let model = StatusMessage.Model.noContradictions(in: [trip, update])
                expect(model.title).to(equal("No Contradictions Found"))
                expect(model.message).to(contain("can miss some"))
                expect(model.legend?.documents.map(\.name)).to(equal(["trip.txt", "update.txt"]))
                expect(model.style).to(equal(.success))
            }

            it("doesn't say that nothing was found when the user dismissed everything") {
                let model = StatusMessage.Model.allDismissed(count: 2, documents: [trip])
                expect(model.title).toNot(contain("Found"))
                expect(model.message).to(equal("You marked 2 findings as not a contradiction."))
            }

            it("says what failed and where the button leads") {
                let model = StatusMessage.Model.failure(.init(title: "Too Much Text", message: "Shorten it."))
                expect(model).to(equal(.init(
                    title: "Too Much Text", message: "Shorten it.", actionTitle: "Back to Documents", style: .error
                )))
            }
        }

        describe("AnalysisProgress.Model") {
            it("starts with comparing, for as long as it takes") {
                let model = AnalysisProgress.Model(documents: [trip, update], progress: .comparing)
                expect(model.title).to(equal("Checking 2 documents"))
                expect(model.legend.documents.map(\.tint)).to(equal([.document(0), .document(1)]))
                expect(model.steps.map(\.state)).to(equal([.running(fraction: nil), .waiting]))
                expect(model.cancelTitle).to(equal("Cancel"))
                expect(model.message).to(beNil())
            }

            it("counts the candidates while it checks them again") {
                let model = AnalysisProgress.Model(documents: [trip], progress: .confirming(current: 2, total: 5))
                expect(model.title).to(equal("Checking 1 document"))
                expect(model.steps.map(\.detail)).to(equal(["5 possible contradictions", "2 of 5"]))
                expect(model.steps.map(\.state)).to(equal([.done, .running(fraction: 0.4)]))
            }

            it("says that the demo is an example and offers no Cancel") {
                let demo = AnalysisProgress.Model.demo(documents: [trip])
                expect(demo.message).to(beginWith("Example only."))
                expect(demo.cancelTitle).to(beNil())
            }
        }
    }
}
