//
//  ResultsView.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 27.02.26.
//

import SwiftUI

@available(iOS 26.0, *)
struct ResultsView: View {
    var checker: ConsistencyChecker

    @Environment(\.horizontalSizeClass) private var sizeClass

    private var layout: AppLayout {
        AppLayout.current(for: sizeClass)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                ResultSummaryBanner(
                    issueCount: checker.issues.count,
                    documentCount: checker.documents.count
                )

                if checker.issues.isEmpty {
                    AllClearView(message: "No contradictions were detected between your documents.")
                } else {
                    issuesList
                }
            }
            .padding(.vertical, 24)
            .padding(.horizontal, layout.horizontalPadding)
        }
    }

    // MARK: - Issues List

    private var issuesList: some View {
        let allTitles = checker.documents.map { $0.title }
        return VStack(spacing: 16) {
            ForEach(Array(checker.issues.enumerated()), id: \.offset) { index, issue in
                IssueCard(issue: issue, index: index + 1, allDocumentTitles: allTitles)
            }
        }
    }
}

@available(iOS 26.0, *)
#Preview("Results — Issues Found") {
    let checker = ConsistencyChecker()

    NavigationStack {
        ResultsView(checker: checker)
            .navigationTitle("Context Guard")
            .onAppear {
                checker.addDocument(Document(id: UUID(), title: "DocA_Penguins.txt", content: "..."))
                checker.addDocument(Document(id: UUID(), title: "DocB_Penguins.txt", content: "..."))
                checker.issues = [
                    ConsistencyIssue(
                        severity: "HIGH",
                        rationale: "The habitat of Emperor penguins is described contradictorily.",
                        sourceText: "They are native to Antarctica",
                        sourceDocument: "DocA_Penguins.txt",
                        targetText: "commonly found in the Arctic region",
                        targetDocument: "DocB_Penguins.txt",
                        suggestedFix: "Emperor penguins are native to Antarctica, not the Arctic."
                    ),
                    ConsistencyIssue(
                        severity: "LOW",
                        rationale: "Diet sources differ between documents.",
                        sourceText: "fish, squid, and krill",
                        sourceDocument: "DocA_Penguins.txt",
                        targetText: "freshwater fish from Arctic rivers",
                        targetDocument: "DocB_Penguins.txt",
                        suggestedFix: "Emperor penguins feed in the Southern Ocean."
                    )
                ]
            }
    }
}

@available(iOS 26.0, *)
#Preview("Results — All Clear") {
    let checker = ConsistencyChecker()

    NavigationStack {
        ResultsView(checker: checker)
            .navigationTitle("Context Guard")
            .onAppear {
                checker.addDocument(Document(id: UUID(), title: "Notes.txt", content: "..."))
            }
    }
}
