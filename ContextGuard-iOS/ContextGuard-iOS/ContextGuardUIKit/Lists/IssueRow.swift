import SwiftUI

/// One contradiction in the results: what is wrong and the start of both quotes.
/// Opens the contradiction.
struct IssueRow: View {
    let model: Model
    var onSelect: () -> Void = {}

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: CTXSpacing.s3) {
                if model.isSolved {
                    Image(systemName: CTXSymbol.done)
                        .font(CTXFont.title3)
                        .foregroundStyle(CTXTint.green.color)
                        .accessibilityHidden(true) // VoiceOver would call the row "selected"
                }
                VStack(alignment: .leading, spacing: CTXSpacing.s1) {
                    Text(model.rationale)
                        .font(CTXFont.subheadlineSemibold)
                        .foregroundStyle(model.isSolved && model.isSelected != true ? CTXColor.textSecondary : CTXColor.textPrimary)
                        .multilineTextAlignment(.leading)
                    quote(model.source)
                    quote(model.target)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if model.isSelected == nil {
                    Image(systemName: CTXSymbol.next)
                        .font(CTXFont.caption)
                        .foregroundStyle(CTXColor.textTertiary)
                }
            }
            .padding(.horizontal, CTXSpacing.s4)
            .padding(.vertical, CTXSpacing.s3)
            .background(CTXColor.accent.opacity(model.isSelected == true ? CTXOpacity.badge : 0))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(spokenText)
        .accessibilityAddTraits(model.isSelected == true ? .isSelected : [])
    }

    private func quote(_ quote: Model.Quote) -> some View {
        Text(verbatim: "“\(quote.text)”")
            .font(CTXFont.footnote)
            .italic()
            .foregroundStyle(CTXColor.textPrimary)
            .lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
            .multilineTextAlignment(.leading)
            .padding(.leading, CTXSize.quoteBar + CTXSpacing.s2)
            .overlay(alignment: .leading) {
                Capsule().fill(quote.tint.color).frame(width: CTXSize.quoteBar)
            }
    }

    private var spokenText: String {
        let quotes = [model.source, model.target].map { "\($0.document): \($0.text)." }
        return ((model.isSolved ? ["Solved."] : []) + [model.rationale] + quotes).joined(separator: " ")
    }
}

#if DEBUG
#Preview("IssueRow") {
    VStack(spacing: 0) {
        IssueRow(model: .previewOpen)
        IssueRow(model: .previewSelected)
        IssueRow(model: .previewSolved)
    }
    .ctxCard()
    .padding(CTXSpacing.s5)
}
#endif
