import SwiftUI

/// Symbol on a small rounded square. Used in `IssueCard` and `TipRow`.
struct IconTile: View {
    let model: Model

    /// Grows with the text size, so the symbol never outgrows its tile.
    @ScaledMetric(relativeTo: .title3) private var side = CTXSize.iconTile

    var body: some View {
        Image(systemName: model.symbol)
            .font(model.style == .solid ? CTXFont.captionBold : CTXFont.title3)
            .foregroundStyle(model.style == .solid ? CTXColor.onFill : model.tint.color)
            .frame(width: side, height: side)
            .background(
                model.tint.color.opacity(model.style == .solid ? 1 : CTXOpacity.badge),
                in: CTXRadius.shape(CTXRadius.sm)
            )
            .accessibilityHidden(true)
    }
}

#if DEBUG
#Preview("IconTile") {
    HStack(spacing: CTXSpacing.s3) {
        IconTile(model: .previewSolid)
        IconTile(model: .previewTinted)
    }
    .padding(CTXSpacing.s5)
}
#endif
