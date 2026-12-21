import SwiftUI

extension PageThumbnail {
    /// Data shown by a `PageThumbnail`. Display data only.
    struct Model: Equatable {
        /// Start of the document; what doesn't fit is cut off.
        var text: String
        var size: Size = .small
        /// Colors the border; `nil` = gray hairline.
        var tint: CTXTint?

        enum Size: Equatable {
            /// 44 × 56: document rows on iPad.
            case small
            /// 120 × 160 with a folded corner: document grid on iPad.
            case large

            var page: CGSize { self == .small ? CTXSize.pageSmall : CTXSize.pageLarge }
            var radius: CGFloat { self == .small ? CTXRadius.xs : CTXRadius.sm }
            var padding: CGFloat { self == .small ? CTXSpacing.s1 : CTXSpacing.s2 }
            var fontSize: CGFloat { self == .small ? 4 : 5 }
            var shadowRadius: CGFloat { self == .small ? 2 : 4 }
            /// More characters than this never fit on the page.
            var characterLimit: Int { self == .small ? 100 : 300 }
        }
    }
}

#if DEBUG
extension PageThumbnail.Model {
    private static let sampleText = "Emperor penguins are the tallest of all penguin species, reaching nearly 4 feet in height. They are native to Antarctica, where they endure harsh winters. Males incubate the eggs on their feet for over two months."

    static let previewSmall = Self(text: sampleText)
    static let previewTinted = Self(text: sampleText, tint: .document(1))
    static let previewLarge = Self(text: sampleText, size: .large)
}
#endif
