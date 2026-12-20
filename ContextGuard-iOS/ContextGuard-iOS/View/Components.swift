import SwiftUI

// MARK: - Document Color Registry

/// Assigns consistent neutral colors to documents.
/// The same filename always gets the same color across all issue cards.
struct DocumentColorRegistry {
    /// Neutral palette — avoids red/orange/yellow which are reserved for severity.
    static let palette: [Color] = [
        Color(red: 0.37, green: 0.55, blue: 0.85),  // Blue
        Color(red: 0.55, green: 0.40, blue: 0.80),  // Purple
        Color(red: 0.25, green: 0.65, blue: 0.65),  // Teal
        Color(red: 0.80, green: 0.50, blue: 0.25),  // Amber
        Color(red: 0.45, green: 0.65, blue: 0.40),  // Green
    ]

    private static func uniqueOrdered(_ titles: [String]) -> [String] {
        var seen = Set<String>()
        return titles.filter { seen.insert($0).inserted }
    }

    /// Unknown titles (e.g. a file name the model got wrong) get neutral gray
    /// instead of silently borrowing the first document's color.
    static func color(for title: String, among allTitles: [String]) -> Color {
        guard let index = uniqueOrdered(allTitles).firstIndex(of: title) else { return .gray }
        return palette[index % palette.count]
    }
}

// MARK: - Action Card

struct ActionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 32))
                    .foregroundStyle(color)

                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 28)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title): \(subtitle)")
    }
}

// MARK: - Issue Card

struct IssueCard: View {
    let issue: ConsistencyIssue
    let index: Int
    /// The checked documents: used for colors and to find each quote's paragraph.
    let documents: [Document]

    @State private var isExpanded = true
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var isCompact: Bool { sizeClass == .compact }

    // Severity colors — red/orange/yellow only for the badge, never for documents
    private var severityColor: Color {
        switch issue.severity {
        case .high:   return .red
        case .medium: return .orange
        case .low:    return Color(red: 0.82, green: 0.68, blue: 0.15)
        }
    }

    // Document colors — neutral palette, consistent per filename
    private var sourceColor: Color {
        DocumentColorRegistry.color(for: issue.sourceDocument, among: documents.map(\.title))
    }
    private var targetColor: Color {
        DocumentColorRegistry.color(for: issue.targetDocument, among: documents.map(\.title))
    }

    // MARK: Body

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    isExpanded.toggle()
                }
            } label: {
                header
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Issue \(index), \(issue.severity.label.capitalized) severity. \(issue.rationale)")
            .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")
            .accessibilityAddTraits(.isButton)
            .accessibilityHint(isExpanded ? "Hides the quotes and the suggested fix." : "Shows the quotes and the suggested fix.")

            if isExpanded {
                Divider()
                expandedContent
            }
        }
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(severityColor.opacity(0.3), lineWidth: 1)
        )
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark")
                .font(.caption.bold())
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(severityColor, in: RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 2) {
                Text("Issue #\(index)")
                    .font(.subheadline.weight(.medium))

                Text(issue.rationale)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(isExpanded ? nil : 1)
            }

            Spacer()

            Text(issue.severity.label)
                .font(.caption2.bold())
                .foregroundStyle(severityColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(severityColor.opacity(0.12), in: Capsule())

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .rotationEffect(.degrees(isExpanded ? 90 : 0))
        }
        .padding(16)
    }

    // MARK: Expanded Content

    private var expandedContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            contradictionComparison
            suggestedFixSection
        }
        .padding(16)
    }

    @ViewBuilder
    private var contradictionComparison: some View {
        if isCompact {
            VStack(spacing: 12) {
                contradictionBlock(
                    documentTitle: issue.sourceDocument,
                    text: issue.sourceText,
                    color: sourceColor
                )
                Image(systemName: "arrow.up.arrow.down")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)
                contradictionBlock(
                    documentTitle: issue.targetDocument,
                    text: issue.targetText,
                    color: targetColor
                )
            }
        } else {
            HStack(alignment: .top, spacing: 12) {
                contradictionBlock(
                    documentTitle: issue.sourceDocument,
                    text: issue.sourceText,
                    color: sourceColor
                )
                Image(systemName: "arrow.left.arrow.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 28)
                    .accessibilityHidden(true)
                contradictionBlock(
                    documentTitle: issue.targetDocument,
                    text: issue.targetText,
                    color: targetColor
                )
            }
        }
    }

    private var suggestedFixSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Suggested Fix", systemImage: "lightbulb.fill")
                .font(.caption.bold())
                .foregroundStyle(.green)

            Text(issue.suggestedFix)
                .font(.callout)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.green.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Suggested fix: \(issue.suggestedFix)")
    }

    /// Each contradiction block shows:
    /// 1. **Filename** — big title, colored (the primary identifier)
    /// 2. **Quoted text** — the contradicting passage
    private func paragraphNumber(of quote: String, in title: String) -> Int? {
        documents.first { $0.title == title }?.paragraphNumber(containing: quote)
    }

    private func contradictionBlock(
        documentTitle: String,
        text: String,
        color: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(documentTitle)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(color)

                if let paragraph = paragraphNumber(of: text, in: documentTitle) {
                    Text("¶ \(paragraph)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }

            Text("\"\(text)\"")
                .font(.callout)
                .italic()
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(color.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(quoteAccessibilityLabel(documentTitle: documentTitle, text: text))
    }

    private func quoteAccessibilityLabel(documentTitle: String, text: String) -> String {
        if let paragraph = paragraphNumber(of: text, in: documentTitle) {
            return "\(documentTitle), paragraph \(paragraph): \(text)"
        }
        return "\(documentTitle): \(text)"
    }
}

// MARK: - Result Summary Banner

/// "N Issues Found / Checked N documents" header, shared by the real results and the demo.
struct ResultSummaryBanner: View {
    let issueCount: Int
    let documentCount: Int

    private var hasIssues: Bool { issueCount > 0 }

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: hasIssues ? "exclamationmark.triangle.fill" : "checkmark.shield.fill")
                .font(.system(size: 36))
                .foregroundStyle(hasIssues ? .orange : .green)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Group {
                    if hasIssues {
                        Text("^[\(issueCount) Issue](inflect: true) Found")
                    } else {
                        Text("No Contradictions Found")
                    }
                }
                .font(.title2.bold())

                Text("Checked ^[\(documentCount) document](inflect: true)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(20)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - All Clear

/// Shown in place of the issue list when no contradictions were found.
struct AllClearView: View {
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "party.popper.fill")
                .font(.system(size: 48))
                .foregroundStyle(.green)
                .accessibilityHidden(true)

            Text("All Clear")
                .font(.title3.weight(.medium))

            Text(message)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 32)
    }
}

// MARK: - Page Thumbnail

/// A tiny "page" that renders the start of a document's real text,
/// so each document gets a unique, Files-app-like preview.
struct PageThumbnail: View {
    enum Size {
        /// Row thumbnail (44 × 56).
        case small
        /// Grid card (120 × 160) with a folded corner.
        case large
    }

    let text: String
    var size: Size = .small
    /// Tints the border with the document's color; `nil` uses a neutral gray hairline.
    var borderColor: Color? = nil

    var body: some View {
        let isLarge = size == .large
        let cornerRadius: CGFloat = isLarge ? 8 : 4

        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(.background)
                .shadow(color: .black.opacity(isLarge ? 0.15 : 0.1), radius: isLarge ? 4 : 2, y: isLarge ? 2 : 1)

            Text(String(text.prefix(isLarge ? 300 : 100)))
                .font(.system(size: isLarge ? 5 : 4, design: .monospaced))
                .foregroundStyle(.secondary.opacity(isLarge ? 0.6 : 0.5))
                .lineSpacing(1)
                .padding(isLarge ? 8 : 4)

            if isLarge {
                PageFold()
                    .fill(.gray.opacity(0.15))
                    .frame(width: 16, height: 16)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            }
        }
        .frame(width: isLarge ? 120 : 44, height: isLarge ? 160 : 56)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .strokeBorder(
                    borderColor?.opacity(0.3) ?? .gray.opacity(0.2),
                    lineWidth: borderColor == nil ? 0.5 : 1
                )
        )
        .accessibilityHidden(true)
    }
}

/// Triangle for the folded top-right page corner.
private struct PageFold: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Previews

#Preview("Action Cards") {
    HStack(spacing: 20) {
        ActionCard(icon: "folder.badge.plus", title: "Import Files", subtitle: "Select .txt or .pdf", color: .blue) {}
        ActionCard(icon: "document.viewfinder", title: "Scan Files", subtitle: "Use device camera", color: .green) {}
    }
    .padding(40)
}

#Preview("Issue Card — HIGH") {
    IssueCard(
        issue: ConsistencyIssue(
            severity: .high,
            rationale: "The habitat of Emperor penguins is described contradictorily across documents.",
            sourceText: "They are native to Antarctica",
            sourceDocument: "DocA_Penguins.txt",
            targetText: "commonly found in the Arctic region",
            targetDocument: "DocB_Penguins.txt",
            suggestedFix: "Verify the correct habitat. Emperor penguins are native to Antarctica, not the Arctic."
        ),
        index: 1,
        documents: [
            Document(id: UUID(), title: "DocA_Penguins.txt", content: "Emperor penguins are tall.\nThey are native to Antarctica."),
            Document(id: UUID(), title: "DocB_Penguins.txt", content: "Emperor penguins are commonly found in the Arctic region.")
        ]
    )
    .padding(40)
}

#Preview("Same Document — MEDIUM") {
    IssueCard(
        issue: ConsistencyIssue(
            severity: .medium,
            rationale: "Paragraph 2 contradicts paragraph 5 within the same document.",
            sourceText: "The project deadline is March 15th",
            sourceDocument: "Meeting_Notes.txt",
            targetText: "Final submission is due by April 1st",
            targetDocument: "Meeting_Notes.txt",
            suggestedFix: "Clarify the actual deadline."
        ),
        index: 2,
        documents: [Document(id: UUID(), title: "Meeting_Notes.txt", content: "The project deadline is March 15th.\nFinal submission is due by April 1st.")]
    )
    .padding(40)
}
