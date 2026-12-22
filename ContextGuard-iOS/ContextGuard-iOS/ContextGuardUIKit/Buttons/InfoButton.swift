import SwiftUI

/// Small button with a symbol and no background that opens background information: "About" on Home.
struct InfoButton: View {
    let model: Model
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            HStack(spacing: CTXSpacing.s2) {
                Image(systemName: model.symbol)
                    .accessibilityHidden(true)
                Text(model.title)
            }
            .font(CTXFont.subheadlineMedium)
            .foregroundStyle(model.tint.text)
            .frame(minHeight: CTXSize.tap)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#if DEBUG
#Preview("InfoButton") {
    InfoButton(model: .previewAbout)
        .padding(CTXSpacing.s5)
}
#endif
