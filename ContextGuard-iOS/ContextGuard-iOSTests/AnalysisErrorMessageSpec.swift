//
//  AnalysisErrorMessageSpec.swift
//  ContextGuard-iOSTests
//

import Foundation
import FoundationModels
import Quick
import Nimble
@testable import ContextGuard_iOS

final class AnalysisErrorMessageSpec: QuickSpec {
    override class func spec() {
        describe("tooLong(byTokens:)") {
            it("names the overflow in tokens and words") {
                let message = AnalysisErrorMessage.tooLong(byTokens: 400).message
                expect(message).to(contain(400.formatted(), "~\(300.formatted()) words"))
            }

            it("never suggests removing fewer than 10 words") {
                expect(AnalysisErrorMessage.tooLong(byTokens: 1).message).to(contain("~10 words"))
            }
        }

        it("says in the title what happened, not only that something did") {
            let failures = [
                AnalysisErrorMessage.tooLong, AnalysisErrorMessage.safetyFilter, AnalysisErrorMessage.refused,
                AnalysisErrorMessage.busy, AnalysisErrorMessage.modelNotReady, AnalysisErrorMessage.unsupportedLanguage,
            ]
            expect(Set(failures.map(\.title))).to(haveCount(failures.count))
            expect(AnalysisErrorMessage.tooLong(byTokens: 400).title).to(equal("Too Much Text"))
        }

        describe("failure(for:) with the model's availability") {
            it("is nil when the model can be used") {
                expect(AnalysisErrorMessage.failure(for: SystemLanguageModel.Availability.available)).to(beNil())
            }

            it("names the reason when it can't") {
                func message(_ reason: SystemLanguageModel.Availability.UnavailableReason) -> String? {
                    AnalysisErrorMessage.failure(for: SystemLanguageModel.Availability.unavailable(reason))?.message
                }
                expect(message(.appleIntelligenceNotEnabled)).to(contain("enable Apple Intelligence"))
                expect(message(.deviceNotEligible)).to(contain("does not support"))
                expect(message(.modelNotReady)).to(contain("still downloading"))
            }
        }

        describe("failure(for:) with a model error") {
            it("explains the errors of iOS 26") {
                typealias ModelError = LanguageModelSession.GenerationError
                let context = ModelError.Context(debugDescription: "")
                func message(_ error: ModelError) -> CheckFailure { AnalysisErrorMessage.failure(for: error) }

                expect(message(.exceededContextWindowSize(context))).to(equal(AnalysisErrorMessage.tooLong))
                expect(message(.guardrailViolation(context))).to(equal(AnalysisErrorMessage.safetyFilter))
                expect(message(.refusal(.init(transcriptEntries: []), context))).to(equal(AnalysisErrorMessage.refused))
                expect(message(.rateLimited(context))).to(equal(AnalysisErrorMessage.busy))
                expect(message(.concurrentRequests(context))).to(equal(AnalysisErrorMessage.busy))
                expect(message(.unsupportedLanguageOrLocale(context))).to(equal(AnalysisErrorMessage.unsupportedLanguage))
                expect(message(.assetsUnavailable(context))).to(equal(AnalysisErrorMessage.modelNotReady))
                expect(message(.decodingFailure(context)).message).to(beginWith("The analysis could not be completed."))
            }

            it("explains the errors of iOS 27") {
                guard #available(iOS 27.0, *) else { return }
                func message(_ error: LanguageModelError) -> CheckFailure { AnalysisErrorMessage.failure(for: error) }

                expect(message(.contextSizeExceeded(.init(contextSize: 1, tokenCount: 2, debugDescription: "")))).to(equal(AnalysisErrorMessage.tooLong))
                expect(message(.guardrailViolation(.init(debugDescription: "")))).to(equal(AnalysisErrorMessage.safetyFilter))
                expect(message(.refusal(.init(explanation: "", debugDescription: "")))).to(equal(AnalysisErrorMessage.refused))
                expect(message(.rateLimited(.init(resetDate: nil, debugDescription: "")))).to(equal(AnalysisErrorMessage.busy))
            }
        }

        describe("failure(for:)") {
            it("falls back to a readable message for other errors") {
                let error = NSError(domain: "Test", code: 1, userInfo: [NSLocalizedDescriptionKey: "Disk full"])
                let message = AnalysisErrorMessage.failure(for: error).message
                expect(message).to(beginWith("The analysis could not be completed."))
                expect(message).to(contain("Disk full"))
            }
        }
    }
}
