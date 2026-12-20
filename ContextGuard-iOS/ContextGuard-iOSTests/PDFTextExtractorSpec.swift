//
//  PDFTextExtractorSpec.swift
//  ContextGuard-iOSTests
//

import Foundation
import Quick
import Nimble
@testable import ContextGuard_iOS

final class PDFTextExtractorSpec: QuickSpec {
    override class func spec() {
        describe("paragraphs(fromLines:)") {
            it("joins lines that wrap inside a paragraph") {
                let lines = [
                    "The museum trip leaves from the school gate at eight in",
                    "the morning and returns in the afternoon after lunch.",
                    "Bring a packed lunch and a bottle of water for the day."
                ]
                expect(PDFTextExtractor.paragraphs(fromLines: lines)).to(equal([
                    "The museum trip leaves from the school gate at eight in the morning and returns in the afternoon after lunch.",
                    "Bring a packed lunch and a bottle of water for the day."
                ]))
            }

            it("keeps lines that end a sentence as separate paragraphs") {
                let lines = ["Doors open at nine in the morning on weekdays.", "Closed on Sunday."]
                expect(PDFTextExtractor.paragraphs(fromLines: lines)).to(equal(lines))
            }

            it("does not join a line into a following heading or list item") {
                let lines = [
                    "Members can borrow up to ten books at a time from the",
                    "OPENING HOURS",
                    "Members can borrow up to ten books at a time from the",
                    "- Monday to Friday"
                ]
                expect(PDFTextExtractor.paragraphs(fromLines: lines)).to(haveCount(4))
            }

            it("joins a hyphenated line break without a space") {
                let lines = [
                    "The camp starts on Monday and every child needs a well-",
                    "fitting sun hat for the outdoor activities this week."
                ]
                expect(PDFTextExtractor.paragraphs(fromLines: lines).first).to(contain("well-fitting"))
            }

            it("splits on empty lines") {
                expect(PDFTextExtractor.paragraphs(fromLines: ["One", "", "Two"])).to(equal(["One", "Two"]))
            }

            it("is empty for no text") {
                expect(PDFTextExtractor.paragraphs(fromLines: ["", "  "])).to(beEmpty())
            }
        }
    }
}
