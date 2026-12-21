import SwiftUI

/// Strongest action of a screen: "Check for Contradictions", "Get Started", "Next".
struct PrimaryButton: View {
    let model: Model
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            switch model.size {
            case .large:
                label
                    .font(CTXFont.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, CTXSize.largeButtonPadding)
            case .inline:
                label
                    .frame(minHeight: CTXSize.inlineButtonLabel)
            }
        }
        .buttonStyle(.borderedProminent)
        .tint(CTXColor.accent)
    }

    @ViewBuilder
    private var label: some View {
        if let symbol = model.symbol {
            Label(model.title, systemImage: symbol).labelStyle(.titleAndIcon)
        } else {
            Text(model.title)
        }
    }
}

#if DEBUG
#Preview("PrimaryButton") {
    VStack(spacing: CTXSpacing.s4) {
        PrimaryButton(model: .previewCheck)
        PrimaryButton(model: .previewPlain)
        PrimaryButton(model: .previewInline)
    }
    .padding(CTXSpacing.s5)
}
#endif
