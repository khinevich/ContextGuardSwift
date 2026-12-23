import SwiftUI

/// Full error view for something the user has to set up first: what is wrong, the steps to fix it,
/// a button to Settings and a link to more help.
struct SetupGuide: View {
    let model: Model
    var onAction: () -> Void = {}
    var onLinkTap: () -> Void = {}

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: CTXSpacing.s5) {
            VStack(spacing: CTXSpacing.s3) {
                Image(systemName: model.symbol)
                    .font(CTXFont.symbol(CTXSize.heroSymbol))
                    .foregroundStyle(model.tint.color)
                    .accessibilityHidden(true)
                Text(model.title)
                    .font(CTXFont.title2)
                    .foregroundStyle(CTXColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                Text(model.message)
                    .font(CTXFont.body)
                    .foregroundStyle(CTXColor.textSecondary)
            }
            .multilineTextAlignment(.center)

            if !model.steps.isEmpty {
                VStack(alignment: .leading, spacing: CTXSpacing.s4) {
                    ForEach(Array(model.steps.enumerated()), id: \.offset) { index, step in
                        row(index + 1, step)
                    }
                }
                .padding(CTXSpacing.s4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .ctxCard()
            }

            VStack(spacing: CTXSpacing.s2) {
                if let actionTitle = model.actionTitle {
                    PrimaryButton(model: .init(title: actionTitle, symbol: CTXSymbol.settings), action: onAction)
                }
                Button(action: onLinkTap) {
                    HStack(spacing: CTXSpacing.s2) {
                        Text(model.linkTitle)
                        Image(systemName: CTXSymbol.external)
                            .font(CTXFont.caption)
                            .accessibilityHidden(true)
                    }
                    .font(CTXFont.subheadline)
                    .foregroundStyle(CTXTint.blue.text)
                    .frame(minHeight: CTXSize.tap)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityRemoveTraits(.isButton)
                .accessibilityAddTraits(.isLink)
            }
        }
        // Very large text needs the full width on iPad.
        .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : CTXSize.stepsWidth)
        .frame(maxWidth: .infinity)
    }

    private func row(_ number: Int, _ step: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: CTXSpacing.s3) {
            Text("\(number)")
                .font(CTXFont.headline)
                .monospacedDigit()
                .foregroundStyle(CTXTint.blue.text)
                .accessibilityLabel("Step \(number)")
            Text(ctxMarkdown: step)
                .font(CTXFont.subheadline)
                .foregroundStyle(CTXColor.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview("SetupGuide") {
    ScrollView {
        VStack(spacing: CTXSpacing.s8) {
            SetupGuide(model: .previewSteps)
            SetupGuide(model: .previewNoSteps)
        }
        .padding(CTXSpacing.s5)
    }
}
#endif
