//
//  DemoDataSpec.swift
//  ContextGuard-iOSTests
//

import SwiftUI
import Quick
import Nimble
@testable import ContextGuard_iOS

final class DemoDataSpec: QuickSpec {
    override class func spec() {
        describe("the sample results") {
            it("quote the sample documents word for word") {
                let documents = [DemoData.tripDoc, DemoData.teacherDoc, DemoData.campDoc]
                for issue in DemoData.twoDocIssues + DemoData.singleDocIssues {
                    for (quote, title) in [(issue.sourceText, issue.sourceDocument), (issue.targetText, issue.targetDocument)] {
                        let document = documents.first { $0.title == title }
                        expect(document?.content).to(contain(quote), description: "\(title): \(quote)")
                        expect(document?.paragraphNumber(containing: quote)).toNot(beNil(), description: quote)
                    }
                }
            }
        }

        describe("the sample files") {
            it("are in the app") {
                for name in ["DemoScienceMuseumTrip", "DemoTeacherTripUpdate", "DemoSummerCampGuide", "DemoCityLibraryGuide"] {
                    expect(DemoData.loadTextResource(name)).toNot(beNil(), description: name)
                }
            }

            it("are nil when missing") {
                expect(DemoData.loadTextResource("Missing")).to(beNil())
            }
        }

        describe("the steps") {
            it("run from the welcome to the tips") {
                var steps: [DemoStep] = [.welcome]
                while let next = steps.last?.nextStep { steps.append(next) }
                expect(steps).to(equal(DemoStep.allCases))
                expect(steps.last).to(equal(.tips))
            }

            it("go back without stopping at an analyzing screen") {
                for step in DemoStep.allCases {
                    expect(step.title).toNot(beEmpty())
                    guard let previous = step.previousStep else { continue }
                    expect(previous.isAnalyzing).to(beFalse(), description: "\(step)")
                    expect(previous.rawValue).to(beLessThan(step.rawValue))
                }
                expect(DemoStep.welcome.previousStep).to(beNil())
            }
        }

        describe("AppLayout") {
            it("uses less space on iPhone than on iPad") {
                let phone = AppLayout.current(for: .compact)
                let pad = AppLayout.current(for: .regular)
                expect(phone.horizontalPadding).to(beLessThan(pad.horizontalPadding))
                expect(phone.sectionSpacing).to(beLessThan(pad.sectionSpacing))
            }
        }
    }
}
