//
//  DemoFlowView.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 28.02.26.
//

import SwiftUI

struct DemoFlowView: View {
    /// What the user chose in the last step. The caller opens it once the demo is closed.
    enum Exit {
        case importFiles, scan
    }

    /// `false` = Home already has as many documents as a check can take.
    let canAddMore: Bool
    let onExit: (Exit) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.dynamicTypeSize) private var typeSize

    @State private var step: DemoStep = .welcome
    /// The contradictions the user spotted. Kept here, so they are still there after Back.
    @State private var found: Set<DemoPuzzle.Topic> = []
    @State private var previewDocument: Document?
    @State private var goingForward = true

    private var layout: AppLayout { AppLayout.current(for: sizeClass) }

    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack(spacing: layout.sectionSpacing) {
                        stepContent
                        // Very large buttons would cover the content, so they scroll with it there.
                        if typeSize.isAccessibilitySize { navigationBar }
                    }
                    .padding(.horizontal, layout.horizontalPadding)
                    .padding(.vertical, layout.sectionSpacing)
                }
                .id(step) // every step starts at the top
                .transition(.asymmetric(
                    insertion: .move(edge: goingForward ? .trailing : .leading).combined(with: .opacity),
                    removal: .move(edge: goingForward ? .leading : .trailing).combined(with: .opacity)
                ))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                LinearGradient(
                    colors: [CTXColor.page, CTXColor.accent.opacity(CTXOpacity.surface / 2)],
                    startPoint: .top, endPoint: .bottom
                )
                .ignoresSafeArea()
            }
            // Bars without a background: the content scrolls behind them and is only blurred.
            .safeAreaBar(edge: .top, spacing: 0) {
                StepProgress(model: .init(current: step.rawValue + 1, total: DemoStep.allCases.count))
                    .padding(.horizontal, layout.horizontalPadding)
                    .padding(.vertical, CTXSpacing.s2)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
            .safeAreaBar(edge: .bottom, spacing: 0) {
                if !typeSize.isAccessibilitySize {
                    navigationBar
                        .padding(.horizontal, layout.horizontalPadding)
                        .padding(.vertical, CTXSpacing.s3)
                }
            }
            .navigationTitle(step.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if step.next != nil {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Skip") { dismiss() }
                            .foregroundStyle(CTXColor.textSecondary)
                    }
                }
            }
        }
        .sheet(item: $previewDocument) { doc in
            DocumentSheet(model: .init(document: doc)) { previewDocument = nil }
        }
    }

    @ViewBuilder
    private var stepContent: some View {
        switch step {
        case .welcome:
            IntroductionWelcomeView()
        case .puzzle:
            IntroductionPuzzleView(found: $found) { previewDocument = $0 }
        case .compare:
            IntroductionCompareView(found: found) { previewDocument = $0 }
        case .examples:
            IntroductionExamplesView { previewDocument = $0 }
        case .yourTurn:
            IntroductionYourTurnView(
                canAddMore: canAddMore,
                onImport: { onExit(.importFiles) },
                onScan: { onExit(.scan) }
            )
        }
    }

    // MARK: - Navigation Bar

    private var navigationBar: some View {
        // Below each other when very large text doesn't fit in one row.
        ViewThatFits(in: .horizontal) {
            HStack {
                backButton
                Spacer()
                nextButton
            }
            VStack(spacing: CTXSpacing.s1) {
                nextButton
                backButton
            }
            .frame(maxWidth: .infinity)
        }
    }

    @ViewBuilder
    private var backButton: some View {
        if let previous = step.previous {
            Button { go(to: previous, forward: false) } label: {
                Label("Back", systemImage: CTXSymbol.back)
                    .lineLimit(1)
                    .frame(minHeight: CTXSize.inlineButtonLabel)
            }
            .buttonStyle(.glass) // readable on top of the content behind it
        }
    }

    @ViewBuilder
    private var nextButton: some View {
        if let next = step.next {
            PrimaryButton(model: .init(title: step.nextTitle, symbol: step.nextSymbol, size: .inline)) {
                go(to: next, forward: true)
            }
        } else {
            SecondaryButton(model: .init(title: "Done")) { dismiss() }
        }
    }

    private func go(to step: DemoStep, forward: Bool) {
        goingForward = forward
        withAnimation(.easeInOut(duration: 0.3)) { self.step = step }
    }
}

// MARK: - Previews

#Preview("Demo Flow") {
    DemoFlowView(canAddMore: true) { _ in }
}
