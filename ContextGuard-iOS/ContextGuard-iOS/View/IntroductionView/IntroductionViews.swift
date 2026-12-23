//
//  IntroductionViews.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 28.02.26.
//

import SwiftUI

// MARK: - 1. Welcome

/// The texts about the motivation are the same as in `WhyContextGuardView`.
struct IntroductionWelcomeView: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: CTXSpacing.s5) {
            HeroHeader(model: .init(image: .appIcon, title: "What is Context Guard?"))

            InfoCard(model: .init(
                symbol: CTXSymbol.question,
                tint: .indigo,
                title: "What is an inconsistency?",
                paragraphs: [.body(Motivation.inconsistency), .detail(Motivation.cognitiveLoad)],
                linkTitle: "Based on: Dietrich et al., Koli Calling 2025"
            )) { openURL(Motivation.paperURL) }

            InfoCard(model: .init(
                symbol: CTXSymbol.intelligence,
                tint: .purple,
                paragraphs: [
                    .body("Context Guard uses **on-device AI** to find factual contradictions in your documents — completely offline, fully private."),
                    .detail("**Requirement:** Turn on Apple Intelligence in \(AIProblem.settingsPath) to use the AI check."),
                ]
            ))

            InfoCard(model: .init(
                symbol: CTXSymbol.documents,
                tint: .blue,
                paragraphs: [.body("It works across **multiple documents** (e.g. a permission slip vs. a teacher's note) and **within a single document** (e.g. a guide that contradicts itself).")]
            ))

            InfoCard(model: .init(
                symbol: CTXSymbol.privacy,
                tint: .green,
                paragraphs: [.body("All processing happens on your iPhone or iPad using Apple Intelligence. **No data ever leaves your device.** No internet connection needed.")]
            ))

            InfoCard(model: .init(
                symbol: CTXSymbol.leaf,
                tint: .leaf,
                title: "Sustainability & Accessibility",
                paragraphs: [
                    .body(Motivation.materialWaste),
                    .body(Motivation.networkEnergy),
                    .detail(Motivation.accessibility),
                ]
            ))

            Text("Let's walk through three examples. They use sample documents and prepared results.")
                .font(CTXFont.subheadline)
                .foregroundStyle(CTXColor.textSecondary)
                .multilineTextAlignment(.center)
        }
    }
}

// MARK: - 2. Find the Contradictions

struct IntroductionPuzzleView: View {
    @Binding var found: Set<DemoPuzzle.Topic>
    let onPreview: (Document) -> Void

    /// Tapped sentences that the other letter doesn't contradict.
    @State private var harmless: Set<DemoPuzzle.Sentence.ID> = []

    private var isComplete: Bool { found.count == DemoPuzzle.Topic.allCases.count }

    private var countText: String {
        let total = DemoPuzzle.Topic.allCases.count
        return isComplete ? "All \(total) contradictions found" : "\(found.count) of \(total) contradictions found"
    }

    var body: some View {
        VStack(spacing: CTXSpacing.s5) {
            InfoCard(model: .init(
                symbol: CTXSymbol.tap,
                tint: .blue,
                paragraphs: [
                    .body("These two letters are about the same school trip, but they contradict each other."),
                    .body("**Tap a sentence that doesn't match the other letter.**"),
                ]
            ))

            HStack(spacing: CTXSpacing.s2) {
                if isComplete {
                    Image(systemName: CTXSymbol.done)
                        .foregroundStyle(CTXTint.green.color)
                        .accessibilityHidden(true)
                }
                Text(countText)
                    .foregroundStyle(CTXColor.textPrimary)
                    .contentTransition(.numericText())
            }
            .font(CTXFont.headline)

            SideBySideOnPad {
                letter(.trip)
                letter(.update)
            }
        }
        .sensoryFeedback(.success, trigger: found.count) { $0 < $1 }
    }

    private func letter(_ letter: DemoPuzzle.Letter) -> some View {
        VStack(spacing: CTXSpacing.s3) {
            DocumentRow(model: .init(document: letter.document, tint: letter.tint)) { onPreview(letter.document) }
            VStack(spacing: CTXSpacing.s2) {
                ForEach(letter.sentences) { row($0, in: letter) }
            }
        }
    }

    private func row(_ sentence: DemoPuzzle.Sentence, in letter: DemoPuzzle.Letter) -> some View {
        let topic = sentence.topic.flatMap { found.contains($0) ? $0 : nil }
        let isHarmless = harmless.contains(sentence.id)
        let shape = CTXRadius.shape(CTXRadius.md)

        return Button { tap(sentence, in: letter) } label: {
            VStack(alignment: .leading, spacing: CTXSpacing.s2) {
                Text(highlighted(sentence.text, topic?.quote(in: letter), tint: letter.tint))
                    .font(CTXFont.subheadline)
                    .ctxQuoteBar(letter.tint)
                if let topic {
                    VStack(alignment: .leading, spacing: CTXSpacing.s1) {
                        Text("But the other letter says:")
                            .font(CTXFont.captionBold)
                        Text(verbatim: "“\(topic.quote(in: letter.other))”")
                            .font(CTXFont.footnote)
                            .italic()
                            .ctxQuoteBar(letter.other.tint)
                    }
                } else if isHarmless {
                    Text(Self.harmlessNote)
                        .font(CTXFont.caption)
                        .foregroundStyle(CTXColor.textSecondary)
                }
            }
            .foregroundStyle(CTXColor.textPrimary)
            .multilineTextAlignment(.leading)
            .padding(CTXSpacing.s3)
            .frame(maxWidth: .infinity, minHeight: CTXSize.tap, alignment: .leading)
            .background(letter.tint.color.opacity(topic == nil ? 0 : CTXOpacity.badge), in: shape)
            .ctxCard(radius: CTXRadius.md)
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(sentence.text)
        .accessibilityValue(topic.map { spokenConflict($0, in: letter) } ?? (isHarmless ? Self.harmlessNote : ""))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { tap(sentence, in: letter) }
    }

    private static let harmlessNote = "No contradiction. The other letter says nothing about this."

    private func spokenConflict(_ topic: DemoPuzzle.Topic, in letter: DemoPuzzle.Letter) -> String {
        "Contradiction. The other letter says: \(topic.quote(in: letter.other))."
    }

    /// The contradicting words look the same as in a result.
    private func highlighted(_ text: String, _ quote: String?, tint: CTXTint) -> AttributedString {
        var result = AttributedString(text)
        if let quote, let range = result.range(of: quote) {
            result[range].backgroundColor = tint.color.opacity(CTXOpacity.highlight)
            result[range].font = CTXFont.subheadlineMedium
        }
        return result
    }

    /// One tap marks both sentences of a contradiction.
    private func tap(_ sentence: DemoPuzzle.Sentence, in letter: DemoPuzzle.Letter) {
        withAnimation {
            if let topic = sentence.topic {
                guard found.insert(topic).inserted else { return }
                AccessibilityNotification.Announcement("\(spokenConflict(topic, in: letter)) \(countText)").post()
            } else {
                harmless.insert(sentence.id)
                AccessibilityNotification.Announcement(Self.harmlessNote).post()
            }
        }
    }
}

private extension DemoPuzzle.Letter {
    /// The same color as in the results.
    var tint: CTXTint { .document(self == .trip ? 0 : 1) }
}

// MARK: - 3. Compare

struct IntroductionCompareView: View {
    let found: Set<DemoPuzzle.Topic>
    let onPreview: (Document) -> Void

    var body: some View {
        VStack(spacing: CTXSpacing.s5) {
            SampleNote()
            SideBySideOnPad(stackSpacing: CTXSpacing.s2) {
                ForEach(DemoPuzzle.Letter.allCases, id: \.self) { letter in
                    DocumentRow(model: .init(document: letter.document, tint: letter.tint)) { onPreview(letter.document) }
                }
            }
            demoText("\(DemoPuzzle.summary(found: found)) **Tap a contradiction** to read both passages and a suggested fix.")
            SampleResult(documents: DemoData.letters, issues: DemoData.twoDocIssues)
        }
    }
}

// MARK: - 4. Two More Examples

struct IntroductionExamplesView: View {
    let onPreview: (Document) -> Void

    var body: some View {
        VStack(spacing: CTXSpacing.s7) {
            VStack(spacing: CTXSpacing.s5) {
                SampleNote()
                demoText("**One document can contradict itself.** This camp guide does:")
                example(DemoData.campDoc, issues: DemoData.singleDocIssues)
            }
            Divider()
            VStack(spacing: CTXSpacing.s5) {
                demoText("**Not every document has contradictions.** For this library guide, the result looks like this:")
                example(DemoData.libraryDoc, issues: [])
            }
        }
    }

    @ViewBuilder
    private func example(_ document: Document, issues: [ConsistencyIssue]) -> some View {
        DocumentRow(model: .init(document: document, tint: .document(0))) { onPreview(document) }
        SampleResult(documents: [document], issues: issues)
    }
}

// MARK: - 5. Your Turn

struct IntroductionYourTurnView: View {
    let canAddMore: Bool
    let onImport: () -> Void
    let onScan: () -> Void

    var body: some View {
        if let problem = AIStatus.shared.problem {
            AISetupView(problem: problem)
        } else {
            VStack(spacing: CTXSpacing.s6) {
                HeroHeader(model: .init(
                    image: .symbol(CTXSymbol.done, .green),
                    title: "Check your own documents",
                    message: "Add up to \(ConsistencyChecker.maxDocuments) documents, then tap Check for Contradictions."
                ))
                ImportCards(canAddMore: canAddMore, onImport: onImport, onScan: onScan)
                PrivacyNote()
            }
        }
    }
}

// MARK: - Shared

private func demoText(_ text: String) -> some View {
    Text(ctxMarkdown: text)
        .font(CTXFont.subheadline)
        .foregroundStyle(CTXColor.textPrimary)
        .frame(maxWidth: .infinity, alignment: .leading)
}

/// Says that the results in the demo are prepared.
private struct SampleNote: View {
    var body: some View {
        InfoCard(model: .init(
            symbol: CTXSymbol.info,
            tint: .gray,
            paragraphs: [.detail("**Sample results.** Prepared for this demo to show what a check looks like. The on-device AI did not run.")],
            style: .compact
        ))
    }
}

/// Prepared results, shown like the ones of a real check. A contradiction opens in a sheet.
private struct SampleResult: View {
    let documents: [Document]

    /// State, because every `Finding` gets its own id when it is made.
    @State private var findings: [Finding]
    @State private var selected: Finding?
    @State private var isDetailShown = false

    init(documents: [Document], issues: [ConsistencyIssue]) {
        self.documents = documents
        _findings = State(initialValue: Finding.sorted(issues))
    }

    var body: some View {
        if findings.isEmpty {
            StatusMessage(model: .noContradictions(in: documents))
        } else {
            IssueList(findings: findings, documents: documents) {
                selected = $0
                isDetailShown = true
            }
            .issueSheet(isPresented: $isDetailShown, findings: findings, documents: documents, selected: $selected)
        }
    }
}

/// Two views next to each other on iPad, otherwise below each other.
private struct SideBySideOnPad<Content: View>: View {
    var stackSpacing = CTXSpacing.s5
    @ViewBuilder let content: Content

    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if sizeClass == .regular && !typeSize.isAccessibilitySize {
            HStack(alignment: .top, spacing: CTXSpacing.s5) { content }
                .fixedSize(horizontal: false, vertical: true) // equal rows have the same height on both sides
        } else {
            VStack(spacing: stackSpacing) { content }
        }
    }
}
