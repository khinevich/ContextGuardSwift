import SwiftUI

/// One contradiction: header, both quotes and a suggested fix. Used in the results and in the demo.
struct IssueCard: View {
    let model: Model
    var onToggle: () -> Void = {}

    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onToggle) { header }
                .buttonStyle(.plain)
                .accessibilityLabel("\(model.title), \(model.severity.title.capitalized) severity. \(model.rationale)")
                .accessibilityValue(model.isExpanded ? "Expanded" : "Collapsed")
                .accessibilityHint(model.isExpanded ? "Hides the quotes and the suggested fix." : "Shows the quotes and the suggested fix.")

            if model.isExpanded {
                Divider()
                VStack(alignment: .leading, spacing: CTXSpacing.s4) {
                    quotes
                    PassageBlock(model: model.fix)
                }
                .padding(CTXSpacing.s4)
            }
        }
        .ctxCard()
        .overlay(
            CTXRadius.shape(CTXRadius.lg)
                .strokeBorder(model.severity.level.tint.color.opacity(CTXOpacity.border), lineWidth: 1)
        )
    }

    /// With very large text, the texts move below the icon and get the full width.
    private var header: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: CTXSpacing.s3) {
                    HStack(spacing: CTXSpacing.s3) {
                        icon
                        SeverityBadge(model: model.severity)
                        Spacer(minLength: 0)
                        chevron
                    }
                    texts
                }
            } else {
                HStack(spacing: CTXSpacing.s3) {
                    icon
                    texts
                    SeverityBadge(model: model.severity)
                    chevron
                }
            }
        }
        .padding(CTXSpacing.s4)
        .contentShape(Rectangle())
    }

    private var icon: some View {
        IconTile(model: .init(symbol: CTXSymbol.issue, tint: model.severity.level.tint, style: .solid))
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: CTXSpacing.s0) {
            Text(model.title)
                .font(CTXFont.subheadlineMedium)
                .foregroundStyle(CTXColor.textPrimary)
            Text(model.rationale)
                .font(CTXFont.caption)
                .foregroundStyle(CTXColor.textSecondary)
                .lineLimit(model.isExpanded ? nil : 1)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var chevron: some View {
        Image(systemName: CTXSymbol.next)
            .font(CTXFont.caption)
            .foregroundStyle(CTXColor.textTertiary)
            .rotationEffect(.degrees(model.isExpanded ? 90 : 0))
    }

    /// Below each other on iPhone and with very large text, otherwise side by side.
    @ViewBuilder
    private var quotes: some View {
        if sizeClass == .compact || typeSize.isAccessibilitySize {
            VStack(spacing: CTXSpacing.s3) {
                PassageBlock(model: model.source)
                versus(CTXSymbol.versusVertical)
                PassageBlock(model: model.target)
            }
        } else {
            HStack(alignment: .top, spacing: CTXSpacing.s3) {
                PassageBlock(model: model.source)
                versus(CTXSymbol.versusHorizontal)
                    .padding(.top, CTXSpacing.s7) // next to the first line of the quotes
                PassageBlock(model: model.target)
            }
        }
    }

    private func versus(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(CTXFont.caption)
            .foregroundStyle(CTXColor.textSecondary)
            .accessibilityHidden(true)
    }
}

#if DEBUG
#Preview("IssueCard") {
    ScrollView {
        VStack(spacing: CTXSpacing.s4) {
            IssueCard(model: .previewHigh)
            IssueCard(model: .previewMedium)
            IssueCard(model: .previewLow)
            IssueCard(model: .previewCollapsed)
        }
        .padding(CTXSpacing.s5)
    }
}
#endif
