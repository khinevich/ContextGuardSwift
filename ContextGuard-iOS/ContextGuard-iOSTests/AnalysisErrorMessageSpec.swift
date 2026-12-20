//
//  AnalysisErrorMessageSpec.swift
//  ContextGuard-iOSTests
//

import Foundation
import Quick
import Nimble
@testable import ContextGuard_iOS

final class AnalysisErrorMessageSpec: QuickSpec {
    override class func spec() {
        describe("tooLong(byTokens:)") {
            it("names the overflow in tokens and words") {
                let message = AnalysisErrorMessage.tooLong(byTokens: 400)
                expect(message).to(contain(400.formatted(), "~\(300.formatted()) words"))
            }

            it("never suggests removing fewer than 10 words") {
                expect(AnalysisErrorMessage.tooLong(byTokens: 1)).to(contain("~10 words"))
            }
        }

        describe("message(for:)") {
            it("falls back to a readable message for other errors") {
                let error = NSError(domain: "Test", code: 1, userInfo: [NSLocalizedDescriptionKey: "Disk full"])
                let message = AnalysisErrorMessage.message(for: error)
                expect(message).to(beginWith("The analysis could not be completed."))
                expect(message).to(contain("Disk full"))
            }
        }
    }
}
