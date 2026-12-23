import Foundation

/// The second demo step: the user looks for the contradictions between the two school letters.
enum DemoPuzzle {

    /// One contradiction to find. In the order of `DemoData.twoDocIssues`.
    enum Topic: String, CaseIterable {
        case place = "Place"
        case dateAndTime = "Date and time"
        case food = "Food"
        case clothing = "Clothing"

        private var issue: ConsistencyIssue { DemoData.twoDocIssues[Self.allCases.firstIndex(of: self)!] }

        /// The words in the letter that contradict the other one.
        func quote(in letter: Letter) -> String {
            letter == .trip ? issue.sourceText : issue.targetText
        }
    }

    enum Letter: CaseIterable {
        case trip, update

        var other: Letter { self == .trip ? .update : .trip }
        var document: Document { self == .trip ? DemoData.tripDoc : DemoData.teacherDoc }
        var sentences: [Sentence] { self == .trip ? DemoPuzzle.trip : DemoPuzzle.update }
    }

    struct Sentence: Identifiable {
        let text: String
        /// `nil` = the other letter doesn't contradict it.
        let topic: Topic?

        var id: String { text }
    }

    /// Only some sentences of each letter. The letters contradict each other in more places, such as the
    /// price. The sample result doesn't list those, so they must not be shown here.
    static let trip: [Sentence] = [
        .init(text: "We are excited to go on a trip to the Science Museum in the city center.", topic: .place),
        .init(text: "The bus will leave from the school gate on Monday, June 1st at 8:00 AM.", topic: .dateAndTime),
        .init(text: "Please bring a packed lunch from home.", topic: .food),
        .init(text: "Students must wear their blue school uniform so we can stay together.", topic: .clothing),
        .init(text: "We hope every student can join us for this fun day of learning!", topic: nil),
    ]

    static let update: [Sentence] = [
        .init(text: "Here is the final plan for our big trip to the Water Park at the beach!", topic: .place),
        .init(text: "The train leaves from the station on Wednesday, June 3rd at 10:00 AM.", topic: .dateAndTime),
        .init(text: "You do not need to bring food.", topic: .food),
        .init(text: "Do not wear your school uniform because it will get wet and messy.", topic: .clothing),
    ]

    /// Compares what the user found with the sample result. Contains `**bold**`.
    static func summary(found: Set<Topic>) -> String {
        let missed = Topic.allCases.filter { !found.contains($0) }.map { "**\($0.rawValue.lowercased())**" }
        let total = Topic.allCases.count
        if found.isEmpty { return "This is how a check shows contradictions between the two letters." }
        if missed.isEmpty { return "You found **all \(total)**. This is how a check shows them." }
        let list = missed.formatted(.list(type: .and).locale(Locale(identifier: "en_US")))
        return "You found **\(found.count) of \(total)**. The sample result also has \(list)."
    }
}
