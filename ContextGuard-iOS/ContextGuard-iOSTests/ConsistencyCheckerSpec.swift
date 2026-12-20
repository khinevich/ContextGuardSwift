//
//  ConsistencyCheckerSpec.swift
//  ContextGuard-iOSTests
//

import Foundation
import Quick
import Nimble
@testable import ContextGuard_iOS

final class ConsistencyCheckerSpec: QuickSpec {
    override class func spec() {
        var checker: ConsistencyChecker!

        beforeEach { checker = ConsistencyChecker() }

        describe("adding documents") {
            it("keeps unique titles as they are") {
                checker.addDocument(makeDocument("Notes.txt", "A"))
                checker.addDocument(makeDocument("Plan.txt", "B"))
                expect(checker.documents.map(\.title)).to(equal(["Notes.txt", "Plan.txt"]))
            }

            it("numbers repeated titles before the extension") {
                checker.addDocument(makeDocument("Notes.txt", "A"))
                checker.addDocument(makeDocument("Notes.txt", "B"))
                checker.addDocument(makeDocument("Notes.txt", "C"))
                expect(checker.documents.map(\.title)).to(equal(["Notes.txt", "Notes 2.txt", "Notes 3.txt"]))
            }

            it("numbers repeated titles without an extension") {
                checker.addDocument(makeDocument("Scanned Document", "A"))
                checker.addDocument(makeDocument("Scanned Document", "B"))
                expect(checker.documents.last?.title).to(equal("Scanned Document 2"))
            }

            it("counts the remaining slots down to zero") {
                expect(checker.remainingSlots).to(equal(ConsistencyChecker.maxDocuments))
                for i in 1...ConsistencyChecker.maxDocuments {
                    checker.addDocument(makeDocument("\(i).txt", "text"))
                }
                expect(checker.remainingSlots).to(equal(0))
                expect(checker.canAddMore).to(beFalse())
            }

            it("removes a document by id") {
                let doc = makeDocument("a.txt", "A")
                checker.addDocument(doc)
                checker.removeDocument(id: doc.id)
                expect(checker.documents).to(beEmpty())
            }
        }

        describe("buildChunkedText") {
            it("tags every paragraph with its file name and number") {
                checker.addDocument(makeDocument("a.txt", "One.\n\nTwo."))
                checker.addDocument(makeDocument("b.txt", "Three."))
                expect(checker.buildChunkedText()).to(equal("""
                    [a.txt §1] One.
                    [a.txt §2] Two.
                    [b.txt §1] Three.
                    """))
            }
        }

        describe("locateParagraph") {
            beforeEach {
                checker.addDocument(makeDocument("a.txt", "Intro.\nThe fee is $15 per student."))
            }

            it("finds the paragraph in the named document") {
                expect(checker.locateParagraph(quote: "$15 per student", inDocument: "a.txt")).to(equal(2))
            }

            it("returns 0 for an unknown document or a missing quote") {
                expect(checker.locateParagraph(quote: "$15 per student", inDocument: "b.txt")).to(equal(0))
                expect(checker.locateParagraph(quote: "$30", inDocument: "a.txt")).to(equal(0))
            }
        }

        describe("startCheck") {
            it("does nothing without documents") {
                checker.startCheck()
                expect(checker.state).to(equal(.idle))
            }
        }

        describe("returnToDocuments and clear") {
            beforeEach {
                checker.addDocument(makeDocument("a.txt", "A"))
                checker.issues = [makeIssue(source: "A", in: "a.txt", target: "A", in: "a.txt")]
                checker.state = .completed
            }

            it("returnToDocuments keeps the documents and drops the results") {
                checker.returnToDocuments()
                expect(checker.documents).to(haveCount(1))
                expect(checker.issues).to(beEmpty())
                expect(checker.state).to(equal(.idle))
            }

            it("clear removes everything") {
                checker.clear()
                expect(checker.documents).to(beEmpty())
                expect(checker.issues).to(beEmpty())
                expect(checker.state).to(equal(.idle))
            }
        }
    }
}
