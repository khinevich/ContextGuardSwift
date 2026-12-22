import SwiftUI

/// Pill that says how serious a contradiction is. Heads a group in the results and the page of a contradiction.
struct SeverityBadge: View {
    let model: Model

    var body: some View {
        Text(model.title)
            .font(CTXFont.caption2Bold)
            .foregroundStyle(model.level.tint.text)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, CTXSpacing.s2)
            .padding(.vertical, CTXSpacing.s1)
            .background(model.level.tint.color.opacity(CTXOpacity.badge), in: Capsule())
    }
}

#if DEBUG
#Preview("SeverityBadge") {
    HStack(spacing: CTXSpacing.s3) {
        SeverityBadge(model: .previewHigh)
        SeverityBadge(model: .previewMedium)
        SeverityBadge(model: .previewLow)
    }
    .padding(CTXSpacing.s5)
}
#endif
