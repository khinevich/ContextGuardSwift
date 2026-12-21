import SwiftUI

/// Heading with a text on a tinted surface. Used three times in an `IssueCard`: both quotes and the fix.
struct PassageBlock: View {
    let model: Model

    var body: some View {
        VStack(alignment: .leading, spacing: CTXSpacing.s2) {
            heading
            passage
                .font(CTXFont.callout)
                .foregroundStyle(CTXColor.textPrimary)
                .padding(CTXSpacing.s3)
                .frame(maxWidth: .infinity, alignment: .leading)
                .ctxTintedSurface(tint)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenText)
    }

    @ViewBuilder
    private var heading: some View {
        switch model.style {
        case .quote:
            HStack(alignment: .firstTextBaseline, spacing: CTXSpacing.s2) {
                Text(model.heading)
                    .font(CTXFont.subheadlineSemibold)
                    .foregroundStyle(tint.color)
                if let paragraph = model.paragraph {
                    Text("¶ \(paragraph)")
                        .font(CTXFont.caption)
                        .monospacedDigit()
                        .foregroundStyle(CTXColor.textSecondary)
                        .fixedSize()
                }
            }
        case .suggestion:
            Label(model.heading, systemImage: CTXSymbol.suggestion)
                .font(CTXFont.captionBold)
                .foregroundStyle(tint.color)
        }
    }

    private var passage: Text {
        switch model.style {
        case .quote: Text(verbatim: "\"\(model.text)\"").italic()
        case .suggestion: Text(model.text)
        }
    }

    private var tint: CTXTint {
        switch model.style {
        case .quote(let tint): tint
        case .suggestion: .green
        }
    }

    private var spokenText: String {
        if let paragraph = model.paragraph {
            "\(model.heading), paragraph \(paragraph): \(model.text)"
        } else {
            "\(model.heading): \(model.text)"
        }
    }
}

#if DEBUG
#Preview("PassageBlock") {
    VStack(spacing: CTXSpacing.s5) {
        PassageBlock(model: .previewQuote)
        PassageBlock(model: .previewNoParagraph)
        PassageBlock(model: .previewSuggestion)
    }
    .padding(CTXSpacing.s5)
}
#endif
