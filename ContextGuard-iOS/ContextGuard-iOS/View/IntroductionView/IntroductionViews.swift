//
//  IntroductionViews.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 28.02.26.
//

import SwiftUI

// MARK: - Welcome Step

struct IntroductionWelcomeView: View {
    private static let paperURL = URL(string: "https://dl.acm.org/doi/10.1145/3769994.3770042")!

    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: CTXSpacing.s5) {
            HeroHeader(model: .init(symbol: CTXSymbol.app, tint: .blue, title: "What is Context Guard?"))
                .padding(.top, CTXSpacing.s5)

            InfoCard(model: .init(
                symbol: CTXSymbol.question,
                tint: .indigo,
                title: "What is an inconsistency?",
                paragraphs: [
                    .body("An inconsistency is an unintentional contradiction where the **same entity or concept is described with conflicting facts** — across multiple documents or within a single one. For example, one letter says the school trip goes to a Science Museum, while another says it goes to a Water Park."),
                    .detail("Research shows that contradictions create **Extraneous Cognitive Load** (Mayer's Coherence Principle) — readers waste mental energy reconciling conflicting information instead of focusing on actual content."),
                ],
                linkTitle: "Based on: Dietrich et al., Koli Calling 2025"
            )) { openURL(Self.paperURL) }

            InfoCard(model: .init(
                symbol: CTXSymbol.intelligence,
                tint: .purple,
                paragraphs: [
                    .body("Context Guard uses **on-device AI** to find factual contradictions in your documents — completely offline, fully private."),
                    .detail("**Requirement:** Enable Apple Intelligence in your iPhone or iPad Settings (Settings → Apple Intelligence & Siri) to use the AI check."),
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
                    .body("Context Guard helps reduce **material waste** — catching contradictions before documents are printed, distributed, or published prevents recall and reprinting of flawed materials."),
                    .body("Unlike cloud AI tools, this app uses **zero network energy**: no servers, no data centers, no transmission costs. Every check runs locally on your device."),
                    .detail("Contradictions in educational materials create **cognitive barriers** that disproportionately affect learners with disabilities, who may struggle more to reconcile conflicting information. By surfacing inconsistencies automatically, Context Guard helps educators create more **accessible, inclusive materials** for all learners."),
                ]
            ))

            Text("Let's walk through three examples. They use sample documents and prepared results.")
                .font(CTXFont.subheadline)
                .foregroundStyle(CTXColor.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.top, CTXSpacing.s2)
        }
    }
}

// MARK: - Document Step

struct IntroductionDocumentStepView: View {
    let title: String
    let symbol: String
    let tint: CTXTint
    let description: String
    let docs: [Document]
    let nextHint: String
    let onPreview: (Document) -> Void

    var body: some View {
        let titles = docs.map(\.title)

        VStack(spacing: CTXSpacing.s5) {
            Label(title, systemImage: symbol)
                .font(CTXFont.headline)
                .foregroundStyle(tint.text)

            Text(ctxMarkdown: description)
                .font(CTXFont.subheadline)
                .foregroundStyle(CTXColor.textSecondary)
                .multilineTextAlignment(.center)

            VStack(spacing: CTXSpacing.s2) {
                ForEach(docs) { doc in
                    DocumentRow(model: .init(
                        document: doc,
                        tint: DocumentTint.tint(for: doc.title, among: titles)
                    )) { onPreview(doc) }
                }
            }

            Text(ctxMarkdown: nextHint)
                .font(CTXFont.caption)
                .foregroundStyle(CTXColor.textSecondary)
        }
    }
}

// MARK: - Results Step

struct IntroductionResultsView: View {
    private let documents: [Document]
    private let description: String?
    /// Shown before the results, so users know what they are looking at.
    private let explanation: InfoCard.Model?

    /// State, because every `Finding` gets its own id when it is made.
    @State private var findings: [Finding]
    @State private var selected: Finding?
    @State private var isDetailShown = false

    init(
        documents: [Document],
        description: String? = nil,
        issues: [ConsistencyIssue],
        explanation: InfoCard.Model? = nil
    ) {
        self.documents = documents
        self.description = description
        self.explanation = explanation
        _findings = State(initialValue: Finding.sorted(issues))
    }

    var body: some View {
        VStack(spacing: CTXSpacing.s5) {
            InfoCard(model: .init(
                symbol: CTXSymbol.info,
                tint: .gray,
                paragraphs: [.detail("**Sample result.** Prepared for this demo to show what a check looks like. The on-device AI did not run.")],
                style: .compact
            ))

            if let description {
                Text(ctxMarkdown: description)
                    .font(CTXFont.subheadline)
                    .foregroundStyle(CTXColor.textSecondary)
                    .multilineTextAlignment(.center)
            }

            if let explanation {
                InfoCard(model: explanation)
            }

            if findings.isEmpty {
                StatusMessage(model: .noContradictions(in: documents))
            } else {
                IssueList(findings: findings, documents: documents) {
                    selected = $0
                    isDetailShown = true
                }
            }
        }
        .issueSheet(isPresented: $isDetailShown, findings: findings, documents: documents, selected: $selected)
    }
}

// MARK: - Tips Step

struct IntroductionTipsView: View {
    let onFinish: () -> Void

    private let tips: [TipRow.Model] = [
        .init(
            icon: .init(symbol: CTXSymbol.importFiles, tint: .blue),
            title: "Import Files",
            detail: "Tap **Import Files** to load **.txt** or **.pdf** documents from the Files app. You can import up to **3 documents** at a time."
        ),
        .init(
            icon: .init(symbol: CTXSymbol.scan, tint: .green),
            title: "Scan Paper Documents",
            detail: "Use your iPhone or iPad camera to **scan printed handouts**, whiteboards, or notes. Built-in OCR converts the scanned image to text automatically."
        ),
        .init(
            icon: .init(symbol: CTXSymbol.check, tint: .purple),
            title: "Run the AI Check",
            detail: "Tap **Check for Contradictions** and the on-device AI will cross-reference all your documents. Results show **severity**, **exact quotes**, **paragraph locations**, and a **suggested fix**."
        ),
        .init(
            icon: .init(symbol: CTXSymbol.share, tint: .orange),
            title: "Export & Share",
            detail: "Share your consistency report via **AirDrop**, **Messages**, or save it to **Files**."
        ),
        .init(
            icon: .init(symbol: CTXSymbol.tap, tint: .teal),
            title: "Manage Documents",
            detail: "Tap any document to **preview** it. **Swipe left** to delete or preview. Use the **trash icon** to clear all documents at once."
        ),
    ]

    var body: some View {
        VStack(spacing: CTXSpacing.s5) {
            HeroHeader(model: .init(
                symbol: CTXSymbol.done,
                tint: .green,
                title: "You're all set!",
                message: "Here's how to check your own documents:"
            ))
            .padding(.top, CTXSpacing.s3)

            ForEach(tips, id: \.title) { TipRow(model: $0) }

            InfoCard(model: .init(
                symbol: CTXSymbol.magic,
                tint: .purple,
                title: "Apple Intelligence Required",
                paragraphs: [.detail("To run the AI consistency check, enable Apple Intelligence in your device settings: **Settings → Apple Intelligence & Siri**. The app requires an iPhone 15 Pro, an iPhone 16 or newer, or an iPad with an A17 Pro or M-series chip or newer.")]
            ))

            InfoCard(model: .init(
                symbol: CTXSymbol.lock,
                tint: .blue,
                paragraphs: [.body("Everything runs **100% on-device** using Apple Intelligence. No internet connection needed. Your documents never leave your iPhone or iPad.")]
            ))

            PrimaryButton(model: .init(title: "Get Started"), action: onFinish)
                .padding(.top, CTXSpacing.s2)
        }
    }
}
