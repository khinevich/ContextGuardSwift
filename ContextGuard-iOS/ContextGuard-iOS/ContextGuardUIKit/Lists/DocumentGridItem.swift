import SwiftUI

/// One document as a page with its name below, like in the Files app. Used in the grid on Home, iPad only.
struct DocumentGridItem: View {
    let model: Model
    var onTap: () -> Void = {}

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: CTXSpacing.s2) {
                PageThumbnail(model: .init(text: model.pageText, size: .large))
                Text(model.title)
                    .font(CTXFont.caption)
                    .foregroundStyle(CTXColor.textPrimary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                Text(model.detail)
                    .font(CTXFont.caption2)
                    .foregroundStyle(CTXColor.textSecondary)
            }
            .frame(width: CTXSize.gridItem)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(model.title), \(model.detail)")
        .accessibilityHint("Shows a preview of the document.")
    }
}

#if DEBUG
#Preview("DocumentGridItem") {
    HStack(alignment: .top, spacing: CTXSpacing.s5) {
        DocumentGridItem(model: .previewDocument)
        DocumentGridItem(model: .previewLongTitle)
    }
    .padding(CTXSpacing.s5)
}
#endif
