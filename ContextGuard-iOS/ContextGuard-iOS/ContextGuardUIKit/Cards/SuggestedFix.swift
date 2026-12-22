import SwiftUI

/// What the AI suggests to resolve a contradiction. Last part of the page of a contradiction.
struct SuggestedFix: View {
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: CTXSpacing.s3) {
            Image(systemName: CTXSymbol.suggestion)
                .foregroundStyle(CTXTint.green.color)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: CTXSpacing.s0) {
                Text("Suggested Fix")
                    .font(CTXFont.subheadlineSemibold)
                    .foregroundStyle(CTXTint.green.text)
                Text(text)
                    .font(CTXFont.subheadline)
                    .foregroundStyle(CTXColor.textPrimary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview("SuggestedFix") {
    SuggestedFix(text: "Verify the correct habitat. Emperor penguins are native to Antarctica.")
        .padding(CTXSpacing.s5)
}
#endif
