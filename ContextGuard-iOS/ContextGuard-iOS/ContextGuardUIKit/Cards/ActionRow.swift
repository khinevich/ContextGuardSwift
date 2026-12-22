import SwiftUI

/// Wide, tinted card with an icon that opens something: the demo on Home.
struct ActionRow: View {
    let model: Model
    var onTap: () -> Void = {}

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: CTXSpacing.s3) {
                IconTile(model: .init(symbol: model.symbol, tint: model.tint, style: .solid))

                VStack(alignment: .leading, spacing: CTXSpacing.s0) {
                    Text(model.title)
                        .font(CTXFont.subheadlineSemibold)
                        .foregroundStyle(CTXColor.textPrimary)
                    Text(model.subtitle)
                        .font(CTXFont.caption)
                        .foregroundStyle(CTXColor.textSecondary)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: CTXSymbol.next)
                    .font(CTXFont.caption)
                    .foregroundStyle(CTXColor.textTertiary)
                    .accessibilityHidden(true)
            }
            .padding(CTXSpacing.s4)
            .background(model.tint.color.opacity(CTXOpacity.badge), in: CTXRadius.shape(CTXRadius.lg))
            .contentShape(CTXRadius.shape(CTXRadius.lg))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(model.title): \(model.subtitle)")
    }
}

#if DEBUG
#Preview("ActionRow") {
    ActionRow(model: .previewDemo)
        .padding(CTXSpacing.s5)
}
#endif
