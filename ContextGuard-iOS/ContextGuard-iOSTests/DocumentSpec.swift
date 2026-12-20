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

            it("is nil when the quote is not in the document") {
                expect(doc.paragraphNumber(containing: "Water Park")).to(beNil())
            }

            it("is nil for an empty quote") {
                expect(doc.paragraphNumber(containing: "")).to(beNil())
            }
        }
    }
}
