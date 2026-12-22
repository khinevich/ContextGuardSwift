import SwiftUI

/// A paragraph of a document with the contradicting words highlighted in the document's color.
struct PassageBlock: View {
    let model: Model

    var body: some View {
        VStack(alignment: .leading, spacing: CTXSpacing.s2) {
            HStack(alignment: .firstTextBaseline, spacing: CTXSpacing.s2) {
                Text(model.document)
                    .font(CTXFont.subheadlineSemibold)
                    .foregroundStyle(model.tint.text)
                if let paragraph = model.paragraph {
                    Text("¶ \(paragraph)")
                        .font(CTXFont.caption)
                        .monospacedDigit()
                        .foregroundStyle(CTXColor.textSecondary)
                        .fixedSize()
                }
            }
            Text(passage)
                .font(CTXFont.subheadline)
                .foregroundStyle(CTXColor.textSecondary)
                .padding(CTXSpacing.s3)
                .frame(maxWidth: .infinity, alignment: .leading)
                .ctxCard(radius: CTXRadius.md)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenText)
    }

    private var passage: AttributedString {
        var quote = AttributedString(model.quote)
        quote.foregroundColor = CTXColor.textPrimary
        quote.backgroundColor = model.tint.color.opacity(CTXOpacity.highlight)
        quote.font = CTXFont.subheadlineMedium
        return AttributedString(model.before) + quote + AttributedString(model.after)
    }

    /// Says the quote first, because VoiceOver can't show which words are highlighted.
    private var spokenText: String {
        guard let paragraph = model.paragraph else { return "\(model.document): \(model.quote)" }
        let start = "\(model.document), paragraph \(paragraph): \(model.quote)."
        guard !model.before.isEmpty || !model.after.isEmpty else { return start }
        return "\(start) Full paragraph: \(model.before)\(model.quote)\(model.after)"
    }
}

#if DEBUG
#Preview("PassageBlock") {
    VStack(spacing: CTXSpacing.s5) {
        PassageBlock(model: .previewQuote)
        PassageBlock(model: .previewOtherQuote)
        PassageBlock(model: .previewNoParagraph)
    }
    .padding(CTXSpacing.s5)
}
#endif
