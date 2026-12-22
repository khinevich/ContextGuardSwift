import SwiftUI

/// One contradiction: why it is one, both passages in full and the suggested fix.
struct IssueDetail: View {
    let finding: Finding
    let documents: [Document]

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let issue = finding.issue
        VStack(alignment: .leading, spacing: CTXSpacing.s6) {
            VStack(alignment: .leading, spacing: CTXSpacing.s3) {
                HStack(spacing: CTXSpacing.s3) {
                    SeverityBadge(model: .init(severity: issue.severity))
                        .accessibilityLabel("\(issue.severity.label.capitalized) severity")
                    if finding.status == .solved {
                        Label("Solved", systemImage: CTXSymbol.done)
                            .font(CTXFont.captionBold)
                            .foregroundStyle(CTXTint.green.text)
                    }
                }
                Text(issue.rationale)
                    .font(CTXFont.title2)
                    .foregroundStyle(CTXColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
            }

            passages(
                PassageBlock(model: .init(quote: issue.sourceText, from: issue.sourceDocument, among: documents)),
                PassageBlock(model: .init(quote: issue.targetText, from: issue.targetDocument, among: documents))
            )

            SuggestedFix(text: issue.suggestedFix)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Side by side where both have enough room, otherwise below each other.
    @ViewBuilder
    private func passages(_ first: PassageBlock, _ second: PassageBlock) -> some View {
        let column = VStack(spacing: CTXSpacing.s5) {
            first
            second
        }
        if typeSize.isAccessibilitySize {
            column
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: CTXSpacing.s5) {
                    first.frame(minWidth: CTXSize.passageWidth, idealWidth: CTXSize.passageWidth, maxWidth: .infinity)
                    second.frame(minWidth: CTXSize.passageWidth, idealWidth: CTXSize.passageWidth, maxWidth: .infinity)
                }
                column
            }
        }
    }
}

/// What the user can decide about a contradiction. Not in the demo, where nothing is real.
struct IssueActions: View {
    let isSolved: Bool
    let onDismiss: () -> Void
    let onToggleSolved: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: CTXSpacing.s3) { buttons }
            VStack(spacing: CTXSpacing.s2) { buttons }
        }
    }

    @ViewBuilder
    private var buttons: some View {
        SecondaryButton(model: .init(title: "Not a Contradiction"), action: onDismiss)
        if isSolved {
            SecondaryButton(model: .init(title: "Mark as Not Solved"), action: onToggleSolved)
        } else {
            PrimaryButton(model: .init(title: "Mark as Solved", size: .inline), action: onToggleSolved)
        }
    }
}

/// `IssueDetail` on a page of its own, with arrows to the previous and next contradiction.
struct IssueDetailPage<Actions: View>: View {
    let findings: [Finding]
    let documents: [Document]
    @Binding var selected: Finding?
    /// `nil` = only to read.
    let actions: ((Finding) -> Actions)?

    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.dynamicTypeSize) private var typeSize

    private var index: Int? { findings.firstIndex { $0.id == selected?.id } }
    /// `selected` itself is the fallback while the page closes after "Not a Contradiction".
    private var current: Finding? { index.map { findings[$0] } ?? selected }

    var body: some View {
        ScrollView {
            if let current {
                VStack(spacing: CTXSpacing.s6) {
                    IssueDetail(finding: current, documents: documents)
                    if let actions, typeSize.isAccessibilitySize { actions(current) }
                }
                .padding(.vertical, CTXSpacing.s5)
                .padding(.horizontal, AppLayout.current(for: sizeClass).horizontalPadding)
            }
        }
        .id(selected?.id) // starts at the top again
        .safeAreaInset(edge: .bottom) {
            // Very large buttons would cover the passages, so they scroll with the page there.
            if let current, let actions, !typeSize.isAccessibilitySize {
                actions(current)
                    .padding(CTXSpacing.s3)
                    .frame(maxWidth: .infinity)
                    .background(.bar)
            }
        }
        .navigationTitle(index.map { "\($0 + 1) of \(findings.count)" } ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if findings.count > 1 {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    step(by: -1, "Previous Contradiction", CTXSymbol.previousIssue)
                    step(by: 1, "Next Contradiction", CTXSymbol.nextIssue)
                }
            }
        }
    }

    private func step(by offset: Int, _ title: String, _ symbol: String) -> some View {
        let target = index.map { $0 + offset }.flatMap { findings.indices.contains($0) ? findings[$0] : nil }
        return Button(title, systemImage: symbol) { selected = target }
            .disabled(target == nil)
    }
}

extension IssueDetailPage where Actions == EmptyView {
    /// Only to read, without actions: demo and Test Bench.
    init(findings: [Finding], documents: [Document], selected: Binding<Finding?>) {
        self.init(findings: findings, documents: documents, selected: selected, actions: nil)
    }
}

extension View {
    /// Shows a contradiction in a sheet, only to read.
    func issueSheet(
        isPresented: Binding<Bool>,
        findings: [Finding],
        documents: [Document],
        selected: Binding<Finding?>
    ) -> some View {
        sheet(isPresented: isPresented) {
            NavigationStack {
                IssueDetailPage(findings: findings, documents: documents, selected: selected)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button("Done") { isPresented.wrappedValue = false }
                        }
                    }
            }
        }
    }
}
