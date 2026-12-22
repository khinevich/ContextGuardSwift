//
//  RunCheckSpec.swift
//  ContextGuard-iOSTests
//

import Foundation
import Quick
import Nimble
@testable import ContextGuard_iOS

/// A whole check, from the button to the result, with a fake model.
final class RunCheckSpec: AsyncSpec {
    override class func spec() {
        nonisolated(unsafe) var finder: FakeFinder!
        nonisolated(unsafe) var checker: ConsistencyChecker!

        beforeEach { @MainActor in
            finder = FakeFinder()
            checker = ConsistencyChecker(finder: finder)
            checker.addDocument(makeDocument("trip.txt", "The trip costs $15."))
            checker.addDocument(makeDocument("update.txt", "The trip costs $30."))
        }

        /// Starts a check and waits until it has asked the model.
        @MainActor func startAndWait(waiting count: Int = 1) async {
            checker.startCheck()
            await expect(finder.waitingCount).toEventually(equal(count))
        }

        it("sends the tagged text of all documents and shows the result") { @MainActor in
            await startAndWait()
            expect(checker.state).to(equal(.analyzing))
            expect(finder.prompts).to(equal(["[trip.txt §1] The trip costs $15.\n[update.txt §1] The trip costs $30."]))

            finder.finishNext(.success([makeIssue(source: "$15", in: "trip.txt", target: "$30", in: "update.txt")]))
            await expect(checker.state).toEventually(equal(.completed))
            expect(checker.issues).to(haveCount(1))
            let report = try String(contentsOf: try unwrap(checker.reportURL), encoding: .utf8)
            expect(report).to(contain("Found 1 issue"))
        }

        it("ignores a second tap while a check is running") { @MainActor in
            await startAndWait()
            checker.startCheck()
            finder.finishNext()
            await expect(checker.state).toEventually(equal(.completed))
            expect(finder.prompts).to(haveCount(1))
        }

        it("fails without asking the model when it isn't available") { @MainActor in
            let failure = CheckFailure(title: "AI Not Available", message: "Not available.")
            finder.unavailable = failure
            checker.startCheck()
            await expect(checker.state).toEventually(equal(.failed(failure)))
            expect(finder.prompts).to(beEmpty())
        }

        it("fails without asking the model when the text is too long") { @MainActor in
            finder.overflow = 400
            checker.startCheck()
            await expect(checker.state).toEventually(equal(.failed(AnalysisErrorMessage.tooLong(byTokens: 400))))
            expect(finder.prompts).to(beEmpty())
        }

        it("shows a readable message when the model fails, and can run again") { @MainActor in
            await startAndWait()
            finder.finishNext(.failure(NSError(domain: "Test", code: 1)))
            await expect(checker.state).toEventuallyNot(equal(.analyzing))
            guard case .failed(let failure) = checker.state else { return fail("Expected a failure") }
            expect(failure.message).to(beginWith("The analysis could not be completed."))

            checker.returnToDocuments()
            await startAndWait()
            finder.finishNext()
            await expect(checker.state).toEventually(equal(.completed))
        }

        describe("cancelling") {
            it("returns to the documents and ignores the late result") { @MainActor in
                await startAndWait()
                checker.cancelCheck()
                finder.finishNext(.success([makeIssue(source: "$15", in: "trip.txt", target: "$30", in: "update.txt")]))
                try await Task.sleep(for: .milliseconds(50))
                expect(checker.state).to(equal(.idle))
                expect(checker.issues).to(beEmpty())
                expect(checker.documents).to(haveCount(2))
            }

            it("ignores a late \"too long\" answer") { @MainActor in
                finder.countingWaits = true
                finder.overflow = 400
                await startAndWait()
                checker.cancelCheck()
                finder.finishNext()
                try await Task.sleep(for: .milliseconds(50))
                expect(checker.state).to(equal(.idle))
            }

            it("still works for a new check after an earlier cancelled one has ended") { @MainActor in
                await startAndWait()
                checker.cancelCheck()
                await startAndWait(waiting: 2)
                finder.finishNext()   // the cancelled check ends now
                try await Task.sleep(for: .milliseconds(50))
                expect(checker.state).to(equal(.analyzing))

                checker.cancelCheck()
                finder.finishNext()
                try await Task.sleep(for: .milliseconds(50))
                expect(checker.state).to(equal(.idle))
            }
        }

        it("keeps the reports of two windows apart") { @MainActor in
            await startAndWait()
            finder.finishNext(.success([makeIssue(source: "$15", in: "trip.txt", target: "$30", in: "update.txt")]))
            await expect(checker.state).toEventually(equal(.completed))

            let otherFinder = FakeFinder()
            let other = ConsistencyChecker(finder: otherFinder)
            other.addDocument(makeDocument("other.txt", "Text"))
            other.startCheck()
            await expect(otherFinder.waitingCount).toEventually(equal(1))
            otherFinder.finishNext()
            await expect(other.state).toEventually(equal(.completed))

            let report = try String(contentsOf: try unwrap(checker.reportURL), encoding: .utf8)
            expect(report).to(contain("Found 1 issue"))
        }

        it("deletes the report when the result is closed") { @MainActor in
            await startAndWait()
            finder.finishNext()
            await expect(checker.state).toEventually(equal(.completed))
            let url = try unwrap(checker.reportURL)
            checker.clear()
            expect(checker.reportURL).to(beNil())
            expect(FileManager.default.fileExists(atPath: url.path)).to(beFalse())
        }

        describe("confirming what the model found") {
            let price = makeIssue(source: "$15", in: "trip.txt", target: "$30", in: "update.txt")

            /// Runs a check in which the model finds `issues`, until it has ended.
            @MainActor func check(finding issues: [ConsistencyIssue]) async {
                await startAndWait()
                finder.finishNext(.success(issues))
                await expect(checker.state).toEventuallyNot(equal(.analyzing))
            }

            it("reports how far it is") { @MainActor in
                nonisolated(unsafe) var seen: [CheckProgress] = []
                finder.verdict = { @MainActor _, _ in
                    seen.append(checker.progress)
                    return true
                }
                checker.addDocument(makeDocument("menu.txt", "Lunch costs $5."))
                await startAndWait()
                expect(checker.progress).to(equal(.comparing))
                // The invented quote is dropped before, so it doesn't count.
                let invented = makeIssue(source: "$15", in: "trip.txt", target: "$99", in: "update.txt")
                finder.finishNext(.success([price, invented, makeIssue(source: "$15", in: "trip.txt", target: "$5", in: "menu.txt")]))
                await expect(checker.state).toEventually(equal(.completed))
                expect(seen).to(equal([.confirming(current: 1, total: 2), .confirming(current: 2, total: 2)]))
            }

            it("doesn't let a cancelled check change the progress of the next one") { @MainActor in
                await startAndWait()
                checker.cancelCheck()
                await startAndWait(waiting: 2)
                finder.finishNext(.success([price]))   // the cancelled check gets its answer now
                try await Task.sleep(for: .milliseconds(50))
                expect(checker.state).to(equal(.analyzing))
                expect(checker.progress).to(equal(.comparing))
                expect(finder.judgedPairs).to(beEmpty())
                checker.cancelCheck()
                finder.finishNext()
            }

            it("updates the report when a finding is solved or dismissed") { @MainActor in
                await check(finding: [price])
                let id = try unwrap(checker.findings.first?.id)
                @MainActor func report() throws -> String {
                    let url = checker.reportURL
                    return try String(contentsOf: unwrap(url), encoding: .utf8)
                }

                checker.toggleSolved(id)
                let solvedReport = try report()
                expect(solvedReport).to(contain("Issue #1 [HIGH] (solved)"))
                checker.dismiss(id)
                let dismissedReport = try report()
                expect(dismissedReport).to(contain("Found 0 issues"))
                checker.restoreDismissed()
                let restoredReport = try report()
                expect(restoredReport).to(contain("Found 1 issue\n", "Issue #1 [HIGH]\n"))
            }

            it("asks about the full paragraphs and keeps only confirmed issues") { @MainActor in
                checker.addDocument(makeDocument("menu.txt", "Lunch costs $5."))
                finder.verdict = { _, second in second.contains("$30") }
                await check(finding: [price, makeIssue(source: "$15", in: "trip.txt", target: "$5", in: "menu.txt")])
                expect(finder.judgedPairs).to(equal([
                    ["The trip costs $15.", "The trip costs $30."],
                    ["The trip costs $15.", "Lunch costs $5."],
                ]))
                expect(checker.issues.map(\.targetText)).to(equal(["$30"]))
            }

            it("recognizes document names the model wrote slightly differently") { @MainActor in
                await check(finding: [makeIssue(source: "$15", in: "Trip", target: "$30", in: "[update.txt §1]")])
                expect(checker.issues.map(\.sourceDocument)).to(equal(["trip.txt"]))
                expect(checker.issues.map(\.targetDocument)).to(equal(["update.txt"]))
            }

            it("drops invented quotes, unknown documents, repeats and a passage compared with itself") { @MainActor in
                await check(finding: [
                    price,
                    makeIssue(source: "$30", in: "update.txt", target: "$15", in: "trip.txt"),
                    makeIssue(source: "$15", in: "trip.txt", target: "$99", in: "update.txt"),
                    makeIssue(source: "$15", in: "trip.txt", target: "$30", in: "unknown.txt"),
                    makeIssue(source: "The trip costs", in: "trip.txt", target: "the trip costs", in: "update.txt"),
                ])
                expect(checker.issues).to(haveCount(1))
                expect(finder.judgedPairs).to(haveCount(1))
            }

            it("compares only the quotes when both are in one paragraph") { @MainActor in
                checker.addDocument(makeDocument("camp.txt", "Hats are required. Hats are banned."))
                await check(finding: [makeIssue(source: "Hats are required", in: "camp.txt", target: "Hats are banned", in: "camp.txt")])
                expect(finder.judgedPairs).to(equal([["Hats are required", "Hats are banned"]]))
            }

            it("fails instead of reporting nothing when an issue could not be judged") { @MainActor in
                finder.verdict = { _, _ in throw NSError(domain: "Test", code: 1) }
                await check(finding: [price])
                guard case .failed = checker.state else { return fail("Expected a failure") }
            }

            it("keeps confirmed issues when another one could not be judged") { @MainActor in
                checker.addDocument(makeDocument("menu.txt", "Lunch costs $5."))
                finder.verdict = { _, second in
                    if second.contains("$5") { throw NSError(domain: "Test", code: 1) }
                    return true
                }
                await check(finding: [makeIssue(source: "$15", in: "trip.txt", target: "$5", in: "menu.txt"), price])
                expect(checker.state).to(equal(.completed))
                expect(checker.issues.map(\.targetText)).to(equal(["$30"]))
            }

            it("can be cancelled while issues are judged") { @MainActor in
                finder.verdict = { _, _ in
                    try? await Task.sleep(for: .milliseconds(100))
                    return true
                }
                await startAndWait()
                finder.finishNext(.success([price]))
                await expect(finder.judgedPairs).toEventually(haveCount(1))
                checker.cancelCheck()
                try await Task.sleep(for: .milliseconds(200))
                expect(checker.state).to(equal(.idle))
                expect(checker.issues).to(beEmpty())
                expect(checker.reportURL).to(beNil())
            }
        }
    }
}
