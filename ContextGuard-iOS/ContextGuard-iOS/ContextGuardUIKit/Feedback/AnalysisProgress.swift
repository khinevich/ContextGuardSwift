import SwiftUI

/// Spinner with the names of the documents being checked. Used for a real check and, without Cancel, in the demo.
struct AnalysisProgress: View {
    let model: Model
    var onCancel: () -> Void = {}

    var body: some View {
        VStack(spacing: CTXSpacing.s6) {
            ProgressView()
                .controlSize(.large)

            Text(model.title)
                .font(CTXFont.title2Medium)
                .foregroundStyle(CTXColor.textPrimary)

            Text(model.message)
                .font(CTXFont.body)
                .foregroundStyle(CTXColor.textSecondary)

            VStack(spacing: CTXSpacing.s2) {
                ForEach(Array(model.documentNames.enumerated()), id: \.offset) { _, name in
                    HStack(spacing: CTXSpacing.s2) {
                        Image(systemName: CTXSymbol.document)
                            .foregroundStyle(CTXColor.accent)
                            .accessibilityHidden(true)
                        Text(name)
                            .foregroundStyle(CTXColor.textSecondary)
                    }
                    .font(CTXFont.caption)
                }
            }

            if let cancelTitle = model.cancelTitle {
                SecondaryButton(model: .init(title: cancelTitle), action: onCancel)
            }
        }
        .multilineTextAlignment(.center)
        .padding(.vertical, CTXSpacing.s8)
        .frame(maxWidth: .infinity)
    }
}

#if DEBUG
#Preview("AnalysisProgress") {
    VStack {
        AnalysisProgress(model: .previewCancellable)
        AnalysisProgress(model: .previewDemo)
    }
    .padding(CTXSpacing.s5)
}
#endif
