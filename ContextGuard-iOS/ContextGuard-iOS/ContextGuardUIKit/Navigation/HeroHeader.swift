import SwiftUI

/// App icon or large symbol, title and an optional line below. Top of Home and of the first and last demo step.
struct HeroHeader: View {
    let model: Model

    var body: some View {
        VStack(spacing: CTXSpacing.s3) {
            picture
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

    @ViewBuilder
    private var picture: some View {
        switch model.image {
        case .appIcon:
            // iOS can't show the app icon itself, so this is a picture of `ContextGuard.icon`.
            Image(.contextGuardIcon)
                .resizable()
                .frame(width: CTXSize.appIcon, height: CTXSize.appIcon)
        case .symbol(let name, let tint):
            Image(systemName: name)
                .font(CTXFont.symbol(CTXSize.heroSymbol))
                .foregroundStyle(tint.color)
        }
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
