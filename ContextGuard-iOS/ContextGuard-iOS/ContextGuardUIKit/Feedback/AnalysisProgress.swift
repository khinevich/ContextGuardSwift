import SwiftUI

/// The steps of a running check and the documents it compares.
/// Used for a real check and, without Cancel, in the demo.
struct AnalysisProgress: View {
    let model: Model
    var onCancel: () -> Void = {}

    var body: some View {
        VStack(spacing: CTXSpacing.s5) {
            Text(model.title)
                .font(CTXFont.title2)
                .foregroundStyle(CTXColor.textPrimary)
                .accessibilityAddTraits(.isHeader)

            if let message = model.message {
                Text(message)
                    .font(CTXFont.body)
                    .foregroundStyle(CTXColor.textSecondary)
            }

            DocumentLegend(model: model.legend)

            VStack(alignment: .leading, spacing: CTXSpacing.s5) {
                ForEach(Array(model.steps.enumerated()), id: \.offset) { _, step in
                    row(step)
                }
            }
            .padding(CTXSpacing.s4)
            .frame(maxWidth: CTXSize.stepsWidth)
            .ctxCard()

            if let cancelTitle = model.cancelTitle {
                SecondaryButton(model: .init(title: cancelTitle), action: onCancel)
            }
        }
        .multilineTextAlignment(.center)
        .padding(.vertical, CTXSpacing.s8)
        .frame(maxWidth: .infinity)
    }

    private func row(_ step: Model.Step) -> some View {
        HStack(alignment: .top, spacing: CTXSpacing.s3) {
            icon(step.state)
                .frame(width: CTXSize.infoSymbolColumn)
                .accessibilityHidden(true) // the value says it
            VStack(alignment: .leading, spacing: CTXSpacing.s1) {
                Text(step.title)
                    .font(CTXFont.subheadlineSemibold)
                    .foregroundStyle(step.state == .waiting ? CTXColor.textSecondary : CTXColor.textPrimary)
                if let detail = step.detail {
                    Text(detail)
                        .font(CTXFont.caption)
                        .monospacedDigit()
                        .foregroundStyle(CTXColor.textSecondary)
                }
                if case .running(let fraction?) = step.state {
                    ProgressView(value: fraction)
                        .tint(CTXColor.accent)
                        .accessibilityHidden(true) // the detail says "2 of 5"
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(spokenState(step.state))
    }

    @ViewBuilder
    private func icon(_ state: Model.Step.State) -> some View {
        switch state {
        case .waiting:
            Image(systemName: CTXSymbol.stepWaiting).foregroundStyle(CTXColor.textTertiary)
        case .running:
            ProgressView()
        case .done:
            Image(systemName: CTXSymbol.done).foregroundStyle(CTXTint.green.color)
        }
    }

    private func spokenState(_ state: Model.Step.State) -> String {
        switch state {
        case .waiting: "Not started"
        case .running: "In progress"
        case .done: "Done"
        }
    }
}

#if DEBUG
#Preview("AnalysisProgress") {
    ScrollView {
        AnalysisProgress(model: .previewComparing)
        AnalysisProgress(model: .previewConfirming)
        AnalysisProgress(model: .previewDemo)
    }
    .padding(CTXSpacing.s5)
}
#endif
