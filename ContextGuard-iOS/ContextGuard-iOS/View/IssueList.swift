import SwiftUI

/// The issue cards of one check. Remembers which cards are collapsed. Used by the results and the demo.
struct IssueList: View {
    let issues: [ConsistencyIssue]
    let documents: [Document]

    @State private var collapsed: Set<Int> = []

    var body: some View {
        VStack(spacing: CTXSpacing.s4) {
            ForEach(Array(issues.enumerated()), id: \.offset) { index, issue in
                IssueCard(model: .init(
                    issue: issue,
                    number: index + 1,
                    documents: documents,
                    isExpanded: !collapsed.contains(index)
                )) {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        collapsed.formSymmetricDifference([index])
                    }
                }
            }
        }
    }
}
