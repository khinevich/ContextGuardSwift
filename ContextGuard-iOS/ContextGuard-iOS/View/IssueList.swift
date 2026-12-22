import SwiftUI

/// Everything a check found: the number, the documents, and the contradictions grouped by severity.
struct IssueList: View {
    let findings: [Finding]
    let documents: [Document]
    /// The contradiction shown next to the list on iPad; `nil` = each one opens on its own page.
    var selectedID: Finding.ID?
    let onSelect: (Finding) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: CTXSpacing.s6) {
            VStack(alignment: .leading, spacing: CTXSpacing.s2) {
                Text(String(inflected: "^[\(findings.count) Contradiction](inflect: true) Found"))
                    .font(CTXFont.title2)
                    .foregroundStyle(CTXColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                DocumentLegend(model: .init(documents: documents))
            }

            ForEach(Severity.allCases, id: \.self) { severity in
                let group = findings.filter { $0.issue.severity == severity }
                if !group.isEmpty { section(severity, group) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func section(_ severity: Severity, _ group: [Finding]) -> some View {
        VStack(alignment: .leading, spacing: CTXSpacing.s2) {
            HStack(spacing: CTXSpacing.s2) {
                SeverityBadge(model: .init(severity: severity))
                Text("\(group.count)")
                    .font(CTXFont.caption)
                    .foregroundStyle(CTXColor.textSecondary)
            }
            .padding(.horizontal, CTXSpacing.s1)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(severity.label.capitalized) severity, \(group.count)")
            .accessibilityAddTraits(.isHeader)

            VStack(spacing: 0) {
                ForEach(group) { finding in
                    if finding.id != group.first?.id {
                        Divider().padding(.leading, CTXSpacing.s4)
                    }
                    IssueRow(model: .init(
                        finding: finding,
                        documents: documents,
                        isSelected: selectedID.map { $0 == finding.id }
                    )) { onSelect(finding) }
                }
            }
            .ctxCard()
            .clipShape(CTXRadius.shape(CTXRadius.lg))
        }
    }
}
