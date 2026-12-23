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
            it("are five, from the welcome to the user's own documents, and back") {
                expect(DemoStep.allCases).to(equal([.welcome, .puzzle, .compare, .examples, .yourTurn]))
                for (step, next) in zip(DemoStep.allCases, DemoStep.allCases.dropFirst()) {
                    expect(step.next).to(equal(next))
                    expect(next.previous).to(equal(step))
                }
                expect(DemoStep.welcome.previous).to(beNil())
                expect(DemoStep.yourTurn.next).to(beNil())
            }
        }

        describe("the puzzle") {
            it("shows sentences from the letters, word for word") {
                for (sentences, letter) in [(DemoPuzzle.trip, DemoData.tripDoc), (DemoPuzzle.update, DemoData.teacherDoc)] {
                    for sentence in sentences {
                        expect(letter.content).to(contain(sentence.text), description: sentence.text)
                    }
                }
            }

            it("has the same contradictions as the sample result, one sentence in each letter") {
                let topics = DemoPuzzle.Topic.allCases
                expect(topics).to(haveCount(DemoData.twoDocIssues.count))
                for (topic, issue) in zip(topics, DemoData.twoDocIssues) {
                    let first = DemoPuzzle.trip.filter { $0.topic == topic }
                    let second = DemoPuzzle.update.filter { $0.topic == topic }
                    expect(first).to(haveCount(1), description: topic.rawValue)
                    expect(second).to(haveCount(1), description: topic.rawValue)
                    expect(first.first?.text).to(contain(issue.sourceText))
                    expect(second.first?.text).to(contain(issue.targetText))
                    expect(topic.quote(in: .trip)).to(equal(issue.sourceText))
                    expect(topic.quote(in: .update)).to(equal(issue.targetText))
                }
            }

            it("compares what the user found with the sample result") {
                expect(DemoPuzzle.summary(found: [])).toNot(contain("You found"))
                expect(DemoPuzzle.summary(found: [.place, .dateAndTime]))
                    .to(equal("You found **2 of 4**. The sample result also has **food** and **clothing**."))
                expect(DemoPuzzle.summary(found: [.place, .food, .clothing]))
                    .to(equal("You found **3 of 4**. The sample result also has **date and time**."))
                expect(DemoPuzzle.summary(found: Set(DemoPuzzle.Topic.allCases))).to(contain("**all 4**"))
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
