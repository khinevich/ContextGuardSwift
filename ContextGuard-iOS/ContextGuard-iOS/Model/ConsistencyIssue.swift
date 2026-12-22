//
//  ConsistencyIssue.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 27.02.26.
//

import Foundation

import FoundationModels

/// Severity scale, ranked by kind of conflict (see Documentation/INCONSISTENCIES.md, section 7).
/// An enum so the model can only return one of the three levels.
@Generable
enum Severity: CaseIterable {
    case high, medium, low

    /// "HIGH", "MEDIUM" or "LOW", as shown in the results and in the export.
    var label: String { String(describing: self).uppercased() }
}

/// The model writes the properties in this order: it has to quote both passages before it
/// explains and rates the conflict.
@Generable(description: "A factual contradiction between two text passages")
struct ConsistencyIssue {
    @Guide(description: "Filename of the first passage, from its tag.")
    var sourceDocument: String

    @Guide(description: "The conflicting phrase, copied verbatim from the first passage. Under 15 words.")
    var sourceText: String

    @Guide(description: "Filename of the second passage, from its tag. Can be the same file.")
    var targetDocument: String

    @Guide(description: "The conflicting phrase, copied verbatim from the second passage. Under 15 words.")
    var targetText: String

    @Guide(description: "One short sentence: what exactly contradicts.")
    var rationale: String

    @Guide(description: "high = direct factual conflict (place A vs place B). medium = numerical or temporal mismatch (date, price, time). low = minor or implicit conflict.")
    var severity: Severity

    @Guide(description: "One concrete action to resolve the contradiction.")
    var suggestedFix: String
}
