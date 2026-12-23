import SwiftUI

/// White symbol on a small colored square. Used in `ActionRow`.
struct IconTile: View {
    let model: Model

    /// Grows with the text size, so the symbol never outgrows its tile.
    @ScaledMetric(relativeTo: .title3) private var side = CTXSize.iconTile

    var body: some View {
        Image(systemName: model.symbol)
            .font(CTXFont.captionBold)
            .foregroundStyle(CTXColor.onFill)
            .frame(width: side, height: side)
            .background(model.tint.color, in: CTXRadius.shape(CTXRadius.sm))
            .accessibilityHidden(true)
    }
}

#if DEBUG
#Preview("IconTile") {
    IconTile(model: .previewDemo).padding(CTXSpacing.s5)
}
#endif
