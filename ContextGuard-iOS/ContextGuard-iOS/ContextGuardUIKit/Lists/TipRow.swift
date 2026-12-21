import SwiftUI

/// Icon, title and a short explanation. Used in the last step of the demo.
struct TipRow: View {
    let model: Model

    var body: some View {
        HStack(alignment: .top, spacing: CTXSpacing.s3) {
            IconTile(model: model.icon)
            VStack(alignment: .leading, spacing: CTXSpacing.s0) {
                Text(model.title)
                    .font(CTXFont.subheadlineSemibold)
                    .foregroundStyle(CTXColor.textPrimary)
                Text(ctxMarkdown: model.detail)
                    .font(CTXFont.caption)
                    .foregroundStyle(CTXColor.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview("TipRow") {
    TipRow(model: .previewScan)
        .padding(CTXSpacing.s5)
}
#endif
