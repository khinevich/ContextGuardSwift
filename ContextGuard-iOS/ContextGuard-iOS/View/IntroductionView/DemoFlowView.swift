//
//  DemoFlowView.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 28.02.26.
//

import SwiftUI

struct DemoFlowView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var sizeClass

    @State private var step: DemoStep = .welcome
    @State private var previewDocument: Document? = nil
    @State private var goingForward: Bool = true

    private var layout: AppLayout { AppLayout.current(for: sizeClass) }
    private var progress: Double {
        Double(step.rawValue) / Double(DemoStep.allCases.count - 1)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(.systemBackground), CTXColor.accent.opacity(CTXOpacity.surface / 2)],
                    startPoint: .top, endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    ProgressView(value: progress)
                        .tint(CTXColor.accent)
                        .padding(.horizontal, layout.horizontalPadding)
                        .padding(.top, CTXSpacing.s2)

                    Text("Step \(step.rawValue + 1) of \(DemoStep.allCases.count)")
                        .font(CTXFont.caption2)
                        .foregroundStyle(CTXColor.textTertiary)
                        .padding(.top, CTXSpacing.s2)

                    ScrollView {
                        VStack(spacing: layout.sectionSpacing) {
                            stepContent
                                .id(step)
                                .transition(
                                    .asymmetric(
                                        insertion: .move(edge: goingForward ? .trailing : .leading)
                                            .combined(with: .opacity),
                                        removal: .move(edge: goingForward ? .leading : .trailing)
                                            .combined(with: .opacity)
                                    )
                                )
                        }
                        // No .animation modifier — all step changes use explicit withAnimation
                        .padding(.horizontal, layout.horizontalPadding)
                        .padding(.vertical, layout.sectionSpacing)
                    }

                    Divider()
                    navigationBar
                        .padding(.horizontal, layout.horizontalPadding)
                        .padding(.vertical, CTXSpacing.s4)
                }
            }
            .navigationTitle(step.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Skip") { dismiss() }
                        .foregroundStyle(CTXColor.textSecondary)
                }
            }
        }
        .sheet(item: $previewDocument) { doc in
            DocumentSheet(model: .init(document: doc)) { previewDocument = nil }
        }
    }

    // MARK: - Step Router

    @ViewBuilder
    private var stepContent: some View {
        switch step {
        case .welcome:
            IntroductionWelcomeView()

        case .twoDocs:
            IntroductionDocumentStepView(
                title: "Two contradictory documents",
                symbol: CTXSymbol.documentsFilled,
                tint: .blue,
                description: "Imagine a school sends these two communications about a field trip. Can you spot the contradictions?",
                docs: [DemoData.tripDoc, DemoData.teacherDoc],
                nextHint: "Tap **Next** to run the AI check.",
                onPreview: { previewDocument = $0 }
            )

        case .twoDocsAnalyzing:
            analyzingStep([DemoData.tripDoc, DemoData.teacherDoc])

        case .twoDocsResults:
            IntroductionResultsView(
                documents: [DemoData.tripDoc, DemoData.teacherDoc],
                description: "The AI found these contradictions between the two school trip documents:",
                issues: DemoData.twoDocIssues,
                explanation: .init(
                    symbol: CTXSymbol.suggestion,
                    tint: .orange,
                    paragraphs: [.body("Each issue shows **which documents** conflict, **what text** contradicts, and a **suggested fix**. Colors are consistent per document.")]
                )
            )

        case .singleDoc:
            IntroductionDocumentStepView(
                title: "Contradictions within one document",
                symbol: CTXSymbol.document,
                tint: .purple,
                description: "Context Guard also catches contradictions **inside a single document**. This camp guide has several rules that contradict each other:",
                docs: [DemoData.campDoc],
                nextHint: "Tap **Next** to find the internal contradictions.",
                onPreview: { previewDocument = $0 }
            )

        case .singleDocAnalyzing:
            analyzingStep([DemoData.campDoc])

        case .singleDocResults:
            IntroductionResultsView(
                documents: [DemoData.campDoc],
                description: "The AI found contradictions **within the same document** — the camp guide contradicts its own rules:",
                issues: DemoData.singleDocIssues
            )

        case .libraryDoc:
            IntroductionDocumentStepView(
                title: "A well-written document",
                symbol: CTXSymbol.verified,
                tint: .green,
                description: "Not every document has contradictions. Here's a well-written library guide — let's see if the AI finds any issues:",
                docs: [DemoData.libraryDoc],
                nextHint: "Tap **Next** to run the check.",
                onPreview: { previewDocument = $0 }
            )

        case .libraryDocAnalyzing:
            analyzingStep([DemoData.libraryDoc])

        case .libraryDocResults:
            IntroductionResultsView(
                documents: [DemoData.libraryDoc],
                issues: [],
                explanation: .init(
                    symbol: CTXSymbol.info,
                    tint: .blue,
                    paragraphs: [.body("When no contradictions are found, Context Guard confirms your document is consistent. This is the result you want to see for your own documents.")]
                )
            )

        case .tips:
            IntroductionTipsView { dismiss() }
        }
    }

    // MARK: - Step Helpers

    /// Simulated analysis: shows the real analyzing screen, then moves on.
    /// `.task` is cancelled when the step changes or the demo is skipped.
    private func analyzingStep(_ docs: [Document]) -> some View {
        AnalysisProgress(model: .init(documents: docs, canCancel: false))
            .task {
                guard (try? await Task.sleep(for: .seconds(2.5))) != nil else { return }
                advance()
            }
    }

    private func advance() {
        guard let next = step.nextStep else { return }
        goingForward = true
        withAnimation(.easeInOut(duration: 0.3)) {
            step = next
        }
    }

    // MARK: - Navigation Bar

    private var navigationBar: some View {
        HStack {
            // Back button — skips analyzing steps
            if let prev = step.previousStep, !step.isAnalyzing {
                Button {
                    goingForward = false
                    withAnimation(.easeInOut(duration: 0.3)) {
                        step = prev
                    }
                } label: {
                    Label("Back", systemImage: CTXSymbol.back)
                        .frame(minHeight: CTXSize.tap)
                        .contentShape(Rectangle())
                }
                .tint(CTXColor.textSecondary)
            }

            Spacer()

            if step == .tips {
                // "Get Started" button is in the content
            } else if step.isAnalyzing {
                Text("Please wait...")
                    .font(CTXFont.subheadline)
                    .foregroundStyle(CTXColor.textSecondary)
            } else {
                PrimaryButton(model: .init(title: "Next", symbol: CTXSymbol.next, size: .inline), action: advance)
            }
        }
    }
}

// MARK: - Previews

#Preview("Demo Flow") {
    DemoFlowView()
}
