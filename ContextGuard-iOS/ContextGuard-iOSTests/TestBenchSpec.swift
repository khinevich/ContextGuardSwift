//
//  TestBenchSpec.swift
//  ContextGuard-iOSTests
//

import Foundation
import Quick
import Nimble
@testable import ContextGuard_iOS

/// The answer key and the scoring: if these are wrong, so is every quality number read from them.
final class TestBenchSpec: QuickSpec {
    override class func spec() {
        let cases = TestBenchCase.loadAll()

        describe("the answer key") {
            it("has cases whose files are all in the app") {
                expect(cases).toNot(beEmpty())
                for benchCase in cases {
                    expect(benchCase.loadDocuments()).to(haveCount(benchCase.files.count), description: benchCase.id)
                }
            }

            it("points every quote to the right paragraph") {
                for benchCase in cases {
                    let documents = benchCase.loadDocuments()
                    let locations = benchCase.issues.flatMap { $0.sideA + $0.sideB }
                        + (benchCase.traps + benchCase.optional).flatMap(\.locations)
                    for location in locations {
                        let paragraphs = documents.first { $0.title == location.file }?.paragraphs ?? []
                        let paragraph = paragraphs.indices.contains(location.paragraph - 1) ? paragraphs[location.paragraph - 1] : ""
                        expect(paragraph).to(contain(location.quote), description: "\(benchCase.id) \(location.file) §\(location.paragraph)")
                    }
                }
            }
        }

        describe("TestBenchScore") {
            let benchCase = cases.first { !$0.issues.isEmpty }!
            let documents = benchCase.loadDocuments()
            let key = benchCase.issues[0]
            let a = key.sideA[0], b = key.sideB[0]

            func score(_ findings: ConsistencyIssue...) -> TestBenchScore {
                TestBenchScore(issues: findings, benchCase: benchCase, documents: documents)
            }

            it("matches a finding in either order") {
                let match = score(makeIssue(source: a.quote, in: a.file, target: b.quote, in: b.file))
                expect(match.matchedBy).to(equal([key.id: 1]))
                let swapped = score(makeIssue(source: b.quote, in: b.file, target: a.quote, in: a.file))
                expect(swapped.matchedBy).to(equal([key.id: 1]))
                expect(swapped.found(tier: key.tier, in: benchCase).found).to(equal(1))
            }

            it("counts the same finding only once") {
                let finding = makeIssue(source: a.quote, in: a.file, target: b.quote, in: b.file)
                let result = score(finding, finding)
                expect(result.matchCount).to(equal(1))
                guard case .duplicate = result.verdicts[1] else { return fail("Expected a duplicate") }
            }

            it("calls a finding with one right side partial, and an unknown one unexpected") {
                let result = score(
                    makeIssue(source: a.quote, in: a.file, target: "not in the text", in: b.file),
                    makeIssue(source: "nothing", in: a.file, target: "not in the text", in: b.file)
                )
                expect(result.partialCount).to(equal(1))
                expect(result.unexpectedCount).to(equal(1))
                expect(result.matchCount).to(equal(0))
            }

            it("recognizes a trap") {
                let trapCase = cases.first { $0.issues.isEmpty && !$0.traps.isEmpty }!
                let trap = trapCase.traps[0].locations
                let result = TestBenchScore(
                    issues: [makeIssue(source: trap[0].quote, in: trap[0].file, target: trap.last!.quote, in: trap.last!.file)],
                    benchCase: trapCase, documents: trapCase.loadDocuments()
                )
                expect(result.trapCount).to(equal(1))
            }
        }
    }
}
