import SwiftUI

/// Symbol with explaining text. Used in the demo, and on Home for the limit note and the AI disclaimer.
struct InfoCard: View {
    let model: Model
    var onLinkTap: () -> Void = {}

    var body: some View {
        switch model.style {
        case .card:
            content
                .padding(CTXSpacing.s4)
                .ctxTintedSurface(model.tint)
        case .compact:
            content
                .padding(CTXSpacing.s3)
                .ctxTintedSurface(model.tint)
        case .plain:
            content
        }
    }

    private var content: some View {
        HStack(alignment: .firstTextBaseline, spacing: model.style == .card ? CTXSpacing.s3 : CTXSpacing.s2) {
            Image(systemName: model.symbol)
                .font(symbolFont)
                .foregroundStyle(model.tint.color)
                .frame(width: model.style == .card ? CTXSize.infoSymbolColumn : nil)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: CTXSpacing.s2) {
                if let title = model.title {
                    Text(title)
                        .font(CTXFont.subheadlineSemibold)
                        .foregroundStyle(CTXColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                }
                ForEach(Array(model.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                    text(for: paragraph)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let linkTitle = model.linkTitle {
                    Button(action: onLinkTap) {
                        Label(linkTitle, systemImage: CTXSymbol.document)
                            .font(CTXFont.caption)
                            .foregroundStyle(model.tint.color)
                            .multilineTextAlignment(.leading)
                            .frame(minHeight: CTXSize.tap)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityRemoveTraits(.isButton)
                    .accessibilityAddTraits(.isLink)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var symbolFont: Font {
        switch model.style {
        case .card: CTXFont.body
        case .compact: CTXFont.subheadline
        case .plain: CTXFont.footnote
        }
    }

    private func text(for paragraph: Model.Paragraph) -> some View {
        switch paragraph {
        case .body(let text):
            Text(ctxMarkdown: text).font(CTXFont.subheadline).foregroundStyle(CTXColor.textPrimary)
        case .detail(let text):
            Text(ctxMarkdown: text).font(CTXFont.caption).foregroundStyle(CTXColor.textSecondary)
        }
    }
}

#if DEBUG
#Preview("InfoCard") {
    ScrollView {
        VStack(spacing: CTXSpacing.s5) {
            InfoCard(model: .previewCard)
            InfoCard(model: .previewFull)
            InfoCard(model: .previewCompact)
            InfoCard(model: .previewPlain)
        }
        .padding(CTXSpacing.s5)
    }
}
#endif
