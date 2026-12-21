import SwiftUI

/// Large symbol, title and an optional line below. Top of Home and of the first and last demo step.
struct HeroHeader: View {
    let model: Model

    @Environment(\.horizontalSizeClass) private var sizeClass

    private var symbolSize: CGFloat {
        model.size == .screen && sizeClass == .compact ? CTXSize.heroSymbolCompact : CTXSize.heroSymbol
    }

    var body: some View {
        VStack(spacing: CTXSpacing.s3) {
            Image(systemName: model.symbol)
                .font(CTXFont.symbol(symbolSize))
                .foregroundStyle(model.tint.color)
                .accessibilityHidden(true)

            Text(model.title)
                .font(model.size == .screen ? CTXFont.largeTitle : CTXFont.title2)
                .foregroundStyle(CTXColor.textPrimary)
                .accessibilityAddTraits(.isHeader)

            if let message = model.message {
                Text(message)
                    .font(model.size == .screen ? CTXFont.body : CTXFont.subheadline)
                    .foregroundStyle(CTXColor.textSecondary)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }
}

#if DEBUG
#Preview("HeroHeader") {
    VStack(spacing: CTXSpacing.s8) {
        HeroHeader(model: .previewScreen)
        HeroHeader(model: .previewStep)
        HeroHeader(model: .previewStepMessage)
    }
    .padding(CTXSpacing.s5)
}
#endif
