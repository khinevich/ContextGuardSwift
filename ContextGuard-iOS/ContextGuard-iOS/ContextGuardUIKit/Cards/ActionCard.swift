import SwiftUI

/// Large card that starts something: "Import Files" and "Scan Files" on Home.
struct ActionCard: View {
    let model: Model
    var onTap: () -> Void = {}

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: CTXSpacing.s3) {
                Image(systemName: model.symbol)
                    .font(CTXFont.symbol(CTXSize.actionSymbol))
                    .foregroundStyle(model.isEnabled ? model.tint.color : CTXTint.gray.color)
                Text(model.title)
                    .font(CTXFont.headline)
                    .foregroundStyle(CTXColor.textPrimary)
                Text(model.subtitle)
                    .font(CTXFont.caption)
                    .foregroundStyle(CTXColor.textSecondary)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.vertical, CTXSize.actionCardPadding)
            .padding(.horizontal, CTXSpacing.s2)
            .ctxCard()
            .contentShape(CTXRadius.shape(CTXRadius.lg))
        }
        .buttonStyle(.plain)
        .disabled(!model.isEnabled)
        .accessibilityLabel("\(model.title): \(model.subtitle)")
    }
}

#if DEBUG
#Preview("ActionCard") {
    VStack(spacing: CTXSpacing.s3) {
        ActionCard(model: .previewImport)
        ActionCard(model: .previewScan)
        ActionCard(model: .previewDisabled)
    }
    .padding(CTXSpacing.s5)
}
#endif
