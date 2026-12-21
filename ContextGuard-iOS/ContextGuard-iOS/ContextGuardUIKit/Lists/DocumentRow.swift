import SwiftUI

/// One document in a list: an icon on iPhone, a page thumbnail and a preview line on iPad.
/// Used for the loaded documents on Home and in the demo.
struct DocumentRow: View {
    let model: Model
    var onTap: () -> Void = {}

    @Environment(\.horizontalSizeClass) private var sizeClass

    private var isCompact: Bool { sizeClass == .compact }
    private var padding: CGFloat { isCompact ? CTXSpacing.s3 : CTXSpacing.s4 }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: padding) {
                if isCompact {
                    Image(systemName: CTXSymbol.document)
                        .foregroundStyle(model.tint?.color ?? CTXColor.accent)
                        .accessibilityHidden(true)
                } else {
                    PageThumbnail(model: .init(text: model.pageText, tint: model.tint))
                }

                VStack(alignment: .leading, spacing: CTXSpacing.s0) {
                    Text(model.title)
                        .font(isCompact ? CTXFont.subheadlineMedium : CTXFont.bodyMedium)
                        .foregroundStyle(model.tint?.color ?? CTXColor.textPrimary)
                        .multilineTextAlignment(.leading)
                    Text(model.detail)
                        .font(CTXFont.caption)
                        .foregroundStyle(CTXColor.textSecondary)
                    if !isCompact {
                        Text(model.pageText.replacingOccurrences(of: "\n", with: " "))
                            .font(CTXFont.caption)
                            .foregroundStyle(CTXColor.textTertiary)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: CTXSymbol.next)
                    .font(CTXFont.caption)
                    .foregroundStyle(CTXColor.textTertiary)
                    .accessibilityHidden(true)
            }
            .padding(padding)
            .frame(minHeight: isCompact ? CTXSize.tap : CTXSize.documentRowRegular)
            .ctxCard(radius: CTXRadius.md)
            .contentShape(CTXRadius.shape(CTXRadius.md))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(model.title), \(model.detail)")
        .accessibilityHint("Shows a preview of the document.")
    }
}

#if DEBUG
#Preview("DocumentRow · iPhone") {
    VStack(spacing: CTXSpacing.s2) {
        DocumentRow(model: .previewPlain)
        DocumentRow(model: .previewTinted)
        DocumentRow(model: .previewLongTitle)
    }
    .padding(CTXSpacing.s5)
    .environment(\.horizontalSizeClass, .compact)
}

#Preview("DocumentRow · iPad") {
    VStack(spacing: CTXSpacing.s2) {
        DocumentRow(model: .previewPlain)
        DocumentRow(model: .previewTinted)
    }
    .padding(CTXSpacing.s5)
    .environment(\.horizontalSizeClass, .regular)
}
#endif
