//
//  DemoFlowView.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 28.02.26.
//

import SwiftUI

@available(iOS 26.0, *)
struct DemoFlowView: View {
    var checker: ConsistencyChecker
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
                    colors: [Color(.systemBackground), Color.blue.opacity(0.03)],
                    startPoint: .top, endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    ProgressView(value: progress)
                        .tint(.blue)
                        .padding(.horizontal, layout.horizontalPadding)
                        .padding(.top, 8)

                    Text("Step \(step.rawValue + 1) of \(DemoStep.allCases.count)")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .padding(.top, 6)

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
                        .padding(.vertical, 16)
                }
            }
            .navigationTitle(step.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Skip") { dismiss() }
                        .foregroundStyle(.secondary)
                }
            }
        }
        .sheet(item: $previewDocument) { doc in
            DocumentPreviewSheet(document: doc)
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
                icon: "doc.on.doc.fill",
                iconColor: .blue,
                description: "Imagine a school sends these two communications about a field trip. Can you spot the contradictions?",
                docs: [DemoData.tripDoc, DemoData.teacherDoc],
                nextHint: "Tap **Next** to run the AI check.",
                onPreview: { previewDocument = $0 }
            )

        case .twoDocsAnalyzing:
            analyzingStep([DemoData.tripDoc, DemoData.teacherDoc])

        case .twoDocsResults:
            IntroductionResultsView(
                docCount: 2,
                description: "The AI found these contradictions between the two school trip documents:",
                issues: DemoData.twoDocIssues,
                allTitles: [DemoData.tripDoc.title, DemoData.teacherDoc.title],
                footerIcon: "lightbulb.fill",
                footerColor: .orange,
                footerContent: "Each issue shows **which documents** conflict, **what text** contradicts, and a **suggested fix**. Colors are consistent per document."
            )

        case .singleDoc:
            IntroductionDocumentStepView(
                title: "Contradictions within one document",
                icon: "doc.text.fill",
                iconColor: .purple,
                description: "Context Guard also catches contradictions **inside a single document**. This camp guide has several rules that contradict each other:",
                docs: [DemoData.campDoc],
                nextHint: "Tap **Next** to find the internal contradictions.",
                onPreview: { previewDocument = $0 }
            )

        case .singleDocAnalyzing:
            analyzingStep([DemoData.campDoc])

        case .singleDocResults:
            IntroductionResultsView(
                docCount: 1,
                description: "The AI found contradictions **within the same document** — the camp guide contradicts its own rules:",
                issues: DemoData.singleDocIssues,
                allTitles: [DemoData.campDoc.title],
                footerIcon: nil, footerColor: nil, footerContent: nil
            )

        case .libraryDoc:
            IntroductionDocumentStepView(
                title: "A well-written document",
                icon: "checkmark.seal.fill",
                iconColor: .green,
                description: "Not every document has contradictions. Here's a well-written library guide — let's see if the AI finds any issues:",
                docs: [DemoData.libraryDoc],
                nextHint: "Tap **Next** to run the check.",
                onPreview: { previewDocument = $0 }
            )

        case .libraryDocAnalyzing:
            analyzingStep([DemoData.libraryDoc])

        case .libraryDocResults:
            IntroductionResultsView(
                docCount: 1,
                description: "",
                issues: [],
                allTitles: [DemoData.libraryDoc.title],
                footerIcon: "info.circle.fill",
                footerColor: .blue,
                footerContent: "When no contradictions are found, Context Guard confirms your document is consistent. This is the result you want to see for your own documents."
            )

        case .tips:
            IntroductionTipsView { dismiss() }
        }
    }

    // MARK: - Step Helpers

    /// Simulated analysis: shows the real analyzing screen, then moves on.
    /// `.task` is cancelled when the step changes or the demo is skipped.
    private func analyzingStep(_ docs: [Document]) -> some View {
        AnalyzingView(documents: docs)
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
                    Label("Back", systemImage: "chevron.left")
                }
                .tint(.secondary)
            }

            Spacer()

            if step == .tips {
                // "Get Started" button is in the content
            } else if step.isAnalyzing {
                Text("Please wait...")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Button {
                    advance()
                } label: {
                    Label("Next", systemImage: "chevron.right")
                        .labelStyle(.titleAndIcon)
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
            }
        }
    }
}

// MARK: - Previews

@available(iOS 26.0, *)
#Preview("Demo Flow") {
    DemoFlowView(checker: ConsistencyChecker())
}
