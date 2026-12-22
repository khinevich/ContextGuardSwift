import SwiftUI

/// Large symbol, title, message and an optional button.
/// Used when a check found nothing and when a check failed.
struct StatusMessage: View {
    let model: Model
    var onAction: () -> Void = {}

    var body: some View {
        VStack(spacing: CTXSpacing.s4) {
            Image(systemName: model.style == .success ? CTXSymbol.nothingFound : CTXSymbol.error)
                .font(CTXFont.symbol(CTXSize.statusSymbol))
                .foregroundStyle(model.style == .success ? CTXTint.green.color : CTXTint.red.color)
                .accessibilityHidden(true)
            Text(model.title)
                .font(CTXFont.title2)
                .foregroundStyle(CTXColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text(model.message)
                .font(CTXFont.body)
                .foregroundStyle(CTXColor.textSecondary)
            if let legend = model.legend {
                DocumentLegend(model: legend)
            }
            if let actionTitle = model.actionTitle {
                SecondaryButton(model: .init(title: actionTitle), action: onAction)
            }
        }
        .multilineTextAlignment(.center)
        .padding(.vertical, CTXSpacing.s7)
        .frame(maxWidth: .infinity)
    }
}

#if DEBUG
#Preview("StatusMessage") {
    VStack {
        StatusMessage(model: .previewSuccess)
        StatusMessage(model: .previewError)
    }
    .padding(CTXSpacing.s5)
}
#endif
