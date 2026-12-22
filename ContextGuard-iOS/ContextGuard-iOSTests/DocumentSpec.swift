//
//  DocumentSpec.swift
//  ContextGuard-iOSTests
//

import Foundation
import Quick
import Nimble
@testable import ContextGuard_iOS

final class DocumentSpec: QuickSpec {
    override class func spec() {
        describe("paragraphs") {
            it("trims lines and drops empty ones") {
                let doc = makeDocument("a.txt", "  First line. \n\n\n Second line.\n   \nThird")
                expect(doc.paragraphs).to(equal(["First line.", "Second line.", "Third"]))
            }

            it("splits Windows, old Mac and Unicode line endings") {
                expect(makeDocument("a.txt", "One\r\nTwo\rThree\u{2028}Four").paragraphs).to(equal(["One", "Two", "Three", "Four"]))
            }

            it("is empty for blank content") {
                expect(makeDocument("a.txt", " \n \n").paragraphs).to(beEmpty())
            }
        }

        describe("paragraphNumber(containing:)") {
            let doc = makeDocument("trip.txt", """
                Dear parents,

                We are going to the Science Museum in the city center.
                The bus leaves on Monday, June 1st at 8:00 AM.
                """)

            it("returns the 1-based paragraph that contains the quote") {
                expect(doc.paragraphNumber(containing: "Monday, June 1st at 8:00 AM")).to(equal(3))
            }

            it("ignores case") {
                expect(doc.paragraphNumber(containing: "the science museum")).to(equal(2))
            }

            it("matches on the first 30 characters, so a quote that drifts later still matches") {
                let quote = "We are going to the Science Museum, which is far away"
                expect(doc.paragraphNumber(containing: quote)).to(equal(2))
            }

            it("prefers the paragraph with the whole quote over one that only starts the same") {
                let doc = makeDocument("rules.txt", """
                    The deadline for the registration is on May 5.
                    The deadline for the registration is on May 9.
                    """)
                expect(doc.paragraphNumber(containing: "The deadline for the registration is on May 9")).to(equal(2))
            }

            it("ignores typographic quotes, dashes and spaces") {
                let doc = makeDocument("a.txt", "Intro.\nStudents\u{2019} lunch\u{00A0}is 12\u{2013}1 PM in the \u{201C}Blue\u{201D} room.")
                expect(doc.paragraphNumber(containing: "Students' lunch is 12-1 PM in the \"Blue\" room")).to(equal(2))
            }

            it("is nil when the quote is not in the document") {
                expect(doc.paragraphNumber(containing: "Water Park")).to(beNil())
            }

            it("is nil for an empty quote") {
                expect(doc.paragraphNumber(containing: "")).to(beNil())
            }
        }

        describe("passage(containing:)") {
            /// The words of the document that are highlighted for `quote`.
            func highlighted(_ quote: String, in content: String) -> String? {
                makeDocument("a.txt", content).passage(containing: quote).map { String($0.paragraph[$0.quote]) }
            }

            it("marks exactly the quoted words") {
                let passage = makeDocument("a.txt", "Intro.\nThe fee is $15 per student.").passage(containing: "$15 per student")
                expect(passage?.number).to(equal(2))
                expect(passage?.paragraph).to(equal("The fee is $15 per student."))
                expect(highlighted("$15 per student", in: "Intro.\nThe fee is $15 per student.")).to(equal("$15 per student"))
            }

            it("returns the document's own spelling, whatever the model wrote") {
                let text = "The \u{201C}Blue\u{201D}\u{00A0} \u{00A0}Room \u{2013} ÄÖ \u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467} opens at 9."
                expect(highlighted("\"the \"blue\" room - äö \u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467} opens", in: text))
                    .to(equal("The \u{201C}Blue\u{201D}\u{00A0} \u{00A0}Room \u{2013} ÄÖ \u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467} opens"))
            }

            it("stops where a quote drifts away from the text") {
                expect(highlighted(
                    "We are going to the Science Museum, which is far away",
                    in: "We are going to the Science Museum in the city center."
                )).to(equal("We are going to the Science Museum"))
            }

            it("handles a quote at the very end and one longer than the text") {
                expect(highlighted("per student.", in: "It is $15 per student.")).to(equal("per student."))
                expect(highlighted("It is $15 per student and day", in: "It is $15 per student")).to(beNil())
            }

            it("is nil when the words are not in the document") {
                expect(highlighted("Water Park", in: "Science Museum")).to(beNil())
            }
        }
    }
}
