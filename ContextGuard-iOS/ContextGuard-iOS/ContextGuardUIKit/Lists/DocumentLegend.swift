import SwiftUI

/// Names of the checked documents, each with a dot in the color its quotes have.
struct DocumentLegend: View {
    let model: Model

    var body: some View {
        VStack(alignment: .leading, spacing: CTXSpacing.s1) {
            ForEach(Array(model.documents.enumerated()), id: \.offset) { _, document in
                HStack(alignment: .firstTextBaseline, spacing: CTXSpacing.s2) {
                    Circle()
                        .fill(document.tint.color)
                        .frame(width: CTXSize.legendDot, height: CTXSize.legendDot)
                        .accessibilityHidden(true)
                    Text(document.name)
                        .foregroundStyle(document.tint.text)
                        .multilineTextAlignment(.leading)
                }
            }
        }
        .font(CTXFont.footnote)
    }
}

#if DEBUG
#Preview("DocumentLegend") {
    DocumentLegend(model: .previewTwo)
        .padding(CTXSpacing.s5)
}
#endif
