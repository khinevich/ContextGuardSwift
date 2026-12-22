//
//  ContradictionFinder.swift
//  ContextGuard
//

import Foundation
import FoundationModels

/// Finds contradictions in the tagged text of the loaded documents.
/// A protocol, so tests can run a check without the real model.
protocol ContradictionFinder {
    /// Why a check can't run right now, or `nil` if it can.
    var unavailable: CheckFailure? { get }
    /// How many tokens the prompt is over the limit, or `nil` if it fits.
    func tokenOverflow(of prompt: String) async -> Int?
    /// Possible contradictions. Many are false alarms, so each one still has to be confirmed.
    func candidates(in prompt: String) async throws -> [ConsistencyIssue]
    /// Whether the two passages really contradict each other.
    func isContradiction(_ first: String, _ second: String) async throws -> Bool
}

/// Asks Apple's on-device model, first for candidates and then about each candidate on its own.
/// Asking only once missed most contradictions, or reported false ones.
struct OnDeviceContradictionFinder: ContradictionFinder {

    private var model: SystemLanguageModel { .default }

    var unavailable: CheckFailure? {
        AnalysisErrorMessage.failure(for: model.availability)
    }

    /// Tokens kept free for the model's answer: the topics and up to six issues of about 100 tokens each.
    static let responseTokenReserve = 900

    /// `nil` also when the sizes are unknown, in which case the model itself decides.
    func tokenOverflow(of prompt: String) async -> Int? {
        guard let contextSize = await ContextSize.current() else { return nil }
        do {
            let instructionTokens = try await model.tokenCount(for: Instructions(Self.instructions))
            let promptTokens = try await model.tokenCount(for: prompt)
            let schemaTokens = try await model.tokenCount(for: ContradictionReport.generationSchema)
            let needed = instructionTokens + promptTokens + schemaTokens + Self.responseTokenReserve
            let overflow = needed - contextSize
            return overflow > 0 ? overflow : nil
        } catch {
            return nil
        }
    }

    func candidates(in prompt: String) async throws -> [ConsistencyIssue] {
        try await retryingOnce { _ in
            // The limit stops an answer that never ends.
            try await LanguageModelSession(instructions: Self.instructions)
                .respond(to: prompt, generating: ContradictionReport.self, options: .init(maximumResponseTokens: 2000))
                .content.contradictions
        }
    }

    func isContradiction(_ first: String, _ second: String) async throws -> Bool {
        let verdict = try await retryingOnce { isRetry in
            try await LanguageModelSession(instructions: Self.verdictInstructions)
                .respond(
                    to: "Passage A: \(first)\n\nPassage B: \(second)",
                    generating: Verdict.self,
                    // Greedy gives stable verdicts, but would also repeat the failure.
                    options: .init(samplingMode: isRetry ? nil : .greedy, maximumResponseTokens: 200)
                )
                .content
        }
        return verdict.sameSubject && !verdict.bothCanBeTrue
    }

    /// The model's safety filter sometimes blocks harmless text. A second try usually works.
    private func retryingOnce<Answer>(_ ask: (_ isRetry: Bool) async throws -> Answer) async throws -> Answer {
        do {
            return try await ask(false)
        } catch {
            try Task.checkCancellation()
            return try await ask(true)
        }
    }

    static let instructions = """
        You find factual contradictions in documents. Each line is tagged [filename §N] \
        where N is the paragraph number.

        A contradiction: two passages about the SAME thing that cannot both be true, such as \
        a different place, date, time, price, amount or rule. The passages can be in different \
        documents or in the same document. Documents about the same event describe the same \
        thing, even if one is an update.

        Compare every topic one by one and report EVERY contradiction, one entry per topic.

        Do NOT report:
        - Different wording with the same meaning
        - More detail in one passage than in another
        - Information that only one document has
        - Rules or facts for different places, days or groups

        sourceDocument/targetDocument: only the filename. sourceText/targetText: the \
        conflicting phrase, verbatim, under 15 words.
        """

    static let verdictInstructions = """
        You judge whether two passages contradict each other. Both come from texts about the \
        same event or place. Two values for one fact contradict: when it starts, where it \
        leaves from, what it costs, who does it, whether something is allowed. Facts for \
        separately listed days, rooms, groups or items do not contradict. A detail and a \
        summary, or the same fact in other words, do not contradict.
        """
}

/// Listing the topics first makes the model compare more than the most obvious one.
@Generable
private struct ContradictionReport {
    @Guide(description: "Every topic that is stated more than once, e.g. place, date, time, price, food, clothing, rules. A few words each.", .maximumCount(8))
    var topics: [String]

    @Guide(description: "Every contradiction among these topics. Empty if there is none.", .maximumCount(6))
    var contradictions: [ConsistencyIssue]
}

@Generable
private struct Verdict {
    @Guide(description: "One short sentence: what each passage says.")
    var comparison: String

    @Guide(description: "True if both passages state a fact or rule about the same thing.")
    var sameSubject: Bool

    @Guide(description: "True if a reader can follow or believe both passages at the same time.")
    var bothCanBeTrue: Bool
}
