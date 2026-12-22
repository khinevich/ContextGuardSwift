import SwiftUI

/// Quieter action on a light gray fill: "Cancel", "Back to Documents", "Not a Contradiction".
struct SecondaryButton: View {
    let model: Model
    var action: () -> Void = {}

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            label
                .foregroundStyle(isEnabled ? CTXTint.blue.text : CTXColor.textTertiary)
                .frame(minHeight: CTXSize.inlineButtonLabel)
        }
        .buttonStyle(.bordered)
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
        SecondaryButton(model: .previewPlain)
        SecondaryButton(model: .previewSymbol)
    }
    .padding(CTXSpacing.s5)
}
#endif
