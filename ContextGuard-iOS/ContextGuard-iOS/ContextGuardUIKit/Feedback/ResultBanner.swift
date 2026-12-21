import SwiftUI

/// Outcome of a check in one line. Top of the results, in the app and in the demo.
struct ResultBanner: View {
    let model: Model

    var body: some View {
        HStack(spacing: CTXSpacing.s4) {
            Image(systemName: model.outcome == .issuesFound ? CTXSymbol.issuesFound : CTXSymbol.noIssues)
                .font(CTXFont.symbol(CTXSize.bannerSymbol))
                .foregroundStyle(model.outcome == .issuesFound ? CTXTint.orange.color : CTXTint.green.color)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: CTXSpacing.s1) {
                Text(model.title)
                    .font(CTXFont.title2)
                    .foregroundStyle(CTXColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                Text(model.subtitle)
                    .font(CTXFont.subheadline)
                    .foregroundStyle(CTXColor.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(CTXSpacing.s5)
        .ctxCard()
    }
}

#if DEBUG
#Preview("ResultBanner") {
    VStack(spacing: CTXSpacing.s4) {
        ResultBanner(model: .previewIssues)
        ResultBanner(model: .previewNoIssues)
    }
    .padding(CTXSpacing.s5)
}
#endif
