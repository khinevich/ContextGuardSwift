import SwiftUI

/// Quieter action on a light fill: "Cancel", "Try Again", "Interactive Demo".
struct SecondaryButton: View {
    let model: Model
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            switch model.style {
            case .neutral:
                label
                    .frame(minHeight: CTXSize.inlineButtonLabel)
            case .highlighted:
                label
                    .font(CTXFont.subheadlineMedium)
                    .frame(minHeight: CTXSize.inlineButtonLabel)
                    .padding(.horizontal, CTXSpacing.s5)
            }
        }
        .buttonStyle(.bordered)
        .tint(model.style == .highlighted ? CTXTint.orange.color : nil) // nil = gray fill, accent text
    }

    @ViewBuilder
    private var label: some View {
        if let symbol = model.symbol {
            Label(model.title, systemImage: symbol)
        } else {
            Text(model.title)
        }
    }
}

#if DEBUG
#Preview("SecondaryButton") {
    VStack(spacing: CTXSpacing.s4) {
        SecondaryButton(model: .previewNeutral)
        SecondaryButton(model: .previewHighlighted)
    }
    .padding(CTXSpacing.s5)
}
#endif
