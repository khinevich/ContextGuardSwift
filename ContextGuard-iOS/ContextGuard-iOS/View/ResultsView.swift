//
//  ResultsView.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 27.02.26.
//

import SwiftUI

/// The result of a check. On iPad, the list and the open contradiction are side by side.
/// On iPhone and with very large text, a contradiction opens on its own page.
struct ResultsView: View {
    var checker: ConsistencyChecker

    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Kept while its page closes, so the page doesn't go blank.
    @State private var selected: Finding?
    @State private var isPageOpen = false

    private var isSplit: Bool { sizeClass == .regular && !typeSize.isAccessibilitySize }
    private var layout: AppLayout { AppLayout.current(for: sizeClass) }

    /// iPad always shows a contradiction: the first one until the user picks another.
    private var shown: Finding? {
        checker.findings.first { $0.id == selected?.id } ?? checker.findings.first
    }

    var body: some View {
        Group {
            if checker.findings.isEmpty {
                nothingLeft
            } else if isSplit {
                HStack(spacing: 0) {
                    list(padding: CTXSpacing.s5, selectedID: shown?.id)
                        .frame(width: CTXSize.resultsList)
                    Divider()
                    detail
                }
            } else {
                list(padding: layout.horizontalPadding, selectedID: nil)
            }
        }
        .navigationDestination(isPresented: Binding(
            get: { isPageOpen && !isSplit },
            // A wider window closes the page too, but then it should come back with the narrow one.
            set: { if !isSplit { isPageOpen = $0 } }
        )) {
            IssueDetailPage(findings: checker.findings, documents: checker.documents, selected: $selected) { finding in
                actions(for: finding)
            }
        }
    }

    private func list(padding: CGFloat, selectedID: Finding.ID?) -> some View {
        ScrollView {
            VStack(spacing: CTXSpacing.s5) {
                IssueList(findings: checker.findings, documents: checker.documents, selectedID: selectedID) {
                    selected = $0
                    isPageOpen = true
                }
                if checker.dismissedCount > 0 { restoreButton }
                Text(AIDisclaimerView.summary)
                    .font(CTXFont.footnote)
                    .foregroundStyle(CTXColor.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.vertical, CTXSpacing.s5)
            .padding(.horizontal, padding)
        }
    }

    @ViewBuilder
    private var detail: some View {
        if let shown {
            ScrollView {
                VStack(alignment: .leading, spacing: CTXSpacing.s6) {
                    IssueDetail(finding: shown, documents: checker.documents)
                    actions(for: shown)
                }
                .padding(.vertical, CTXSpacing.s5)
                .padding(.horizontal, CTXSpacing.s7)
            }
            .id(shown.id) // starts at the top again
        }
    }

    private func actions(for finding: Finding) -> some View {
        IssueActions(isSolved: finding.status == .solved) {
            dismiss(finding)
        } onToggleSolved: {
            withAnimation { checker.toggleSolved(finding.id) }
        }
    }

    /// iPhone goes back to the list; iPad moves on to the next contradiction.
    private func dismiss(_ finding: Finding) {
        if isSplit {
            let findings = checker.findings
            let index = findings.firstIndex { $0.id == finding.id } ?? 0
            selected = findings.dropFirst(index + 1).first ?? findings.dropLast().last
        }
        isPageOpen = false
        withAnimation { checker.dismiss(finding.id) }
    }

    /// Nothing was found, or the user dismissed everything.
    private var nothingLeft: some View {
        ScrollView {
            VStack(spacing: 0) {
                StatusMessage(model: checker.dismissedCount == 0
                    ? .noContradictions(in: checker.documents, actionTitle: StatusMessage.Model.backToDocuments)
                    : .allDismissed(count: checker.dismissedCount, documents: checker.documents)
                ) {
                    withAnimation { checker.returnToDocuments() }
                }
                if checker.dismissedCount > 0 { restoreButton }
            }
            .padding(.horizontal, CTXSpacing.s7)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
    }

    /// The way back after "Not a Contradiction" was tapped by mistake.
    private var restoreButton: some View {
        Button {
            withAnimation { checker.restoreDismissed() }
        } label: {
            Text("Undo “Not a Contradiction” (\(checker.dismissedCount))")
                .font(CTXFont.footnoteMedium)
                .foregroundStyle(CTXTint.blue.text)
                .frame(minHeight: CTXSize.tap)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview("Results — Issues Found") {
    let checker = ConsistencyChecker()

    NavigationStack {
        ResultsView(checker: checker)
            .navigationTitle("Results")
            .onAppear {
                checker.addDocument(Document(id: UUID(), title: "DocA_Penguins.txt", content: "..."))
                checker.addDocument(Document(id: UUID(), title: "DocB_Penguins.txt", content: "..."))
                checker.issues = [
                    ConsistencyIssue(
                        sourceDocument: "DocA_Penguins.txt",
                        sourceText: "They are native to Antarctica",
                        targetDocument: "DocB_Penguins.txt",
                        targetText: "commonly found in the Arctic region",
                        rationale: "The habitat of Emperor penguins is described contradictorily.",
                        severity: .high,
                        suggestedFix: "Emperor penguins are native to Antarctica, not the Arctic."
                    ),
                    ConsistencyIssue(
                        sourceDocument: "DocA_Penguins.txt",
                        sourceText: "fish, squid, and krill",
                        targetDocument: "DocB_Penguins.txt",
                        targetText: "freshwater fish from Arctic rivers",
                        rationale: "Diet sources differ between documents.",
                        severity: .low,
                        suggestedFix: "Emperor penguins feed in the Southern Ocean."
                    )
                ]
            }
    }
}

#Preview("Results — All Clear") {
    let checker = ConsistencyChecker()

    NavigationStack {
        ResultsView(checker: checker)
            .navigationTitle("Results")
            .onAppear {
                checker.addDocument(Document(id: UUID(), title: "Notes.txt", content: "..."))
            }
    }
}
