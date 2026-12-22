import SwiftUI

/// Tiny page with the start of a document's real text, so every document looks different.
/// Used in `DocumentRow` and `DocumentGridItem` on iPad.
struct PageThumbnail: View {
    let model: Model

    var body: some View {
        let size = model.size

        ZStack(alignment: .topLeading) {
            CTXRadius.shape(size.radius).fill(CTXColor.page)

            Text(String(model.text.prefix(size.characterLimit)))
                .font(CTXFont.page(size.fontSize))
                .foregroundStyle(CTXColor.textSecondary.opacity(CTXOpacity.pageText))
                .lineSpacing(1)
                .padding(size.padding)

            if size == .large {
                PageFold()
                    .fill(CTXColor.pageDetail.opacity(CTXOpacity.pageDetail))
                    .frame(width: CTXSize.pageFold, height: CTXSize.pageFold)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            }
        }
        .frame(width: size.page.width, height: size.page.height)
        .clipShape(CTXRadius.shape(size.radius))
        .overlay(CTXRadius.shape(size.radius).strokeBorder(borderColor, lineWidth: model.tint == nil ? 0.5 : 1))
        .shadow(
            color: CTXColor.shadow.opacity(CTXOpacity.pageDetail),
            radius: size.shadowRadius,
            y: size.shadowRadius / 2
        )
        .accessibilityHidden(true)
    }

    private var borderColor: Color {
        (model.tint?.color ?? CTXColor.pageDetail).opacity(CTXOpacity.border)
    }
}

/// Triangle for the folded top-right corner.
private nonisolated struct PageFold: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

#if DEBUG
#Preview("PageThumbnail") {
    HStack(alignment: .bottom, spacing: CTXSpacing.s5) {
        PageThumbnail(model: .previewSmall)
        PageThumbnail(model: .previewTinted)
        PageThumbnail(model: .previewLarge)
    }
    .padding(CTXSpacing.s5)
}
#endif
