import SwiftUI

/// Pill that says how serious an issue is. Used in the header of an `IssueCard`.
struct SeverityBadge: View {
    let model: Model

    var body: some View {
        Text(model.title)
            .font(CTXFont.caption2Bold)
            .foregroundStyle(model.level.tint.color)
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
