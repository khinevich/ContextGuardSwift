import SwiftUI

/// Text styles, so Dynamic Type works.
enum CTXFont {
    /// Name of the app on Home.
    static let largeTitle = Font.largeTitle.bold()
    /// Result banner, titles of demo steps.
    static let title2 = Font.title2.bold()
    /// Status and progress screens.
    static let title2Medium = Font.title2.weight(.medium)
    /// Symbol on a tinted `IconTile`.
    static let title3 = Font.title3
    /// Section titles, action cards, large buttons.
    static let headline = Font.headline
    static let body = Font.body
    /// Document name on iPad.
    static let bodyMedium = Font.body.weight(.medium)
    /// Quotes and suggested fixes.
    static let callout = Font.callout
    static let subheadline = Font.subheadline
    /// Document name on iPhone, issue number.
    static let subheadlineMedium = Font.subheadline.weight(.medium)
    /// Titles inside cards.
    static let subheadlineSemibold = Font.subheadline.weight(.semibold)
    static let footnote = Font.footnote
    static let footnoteMedium = Font.footnote.weight(.medium)
    static let caption = Font.caption
    static let captionBold = Font.caption.bold()
    static let caption2 = Font.caption2
    /// Severity badge.
    static let caption2Bold = Font.caption2.bold()

    /// Decorative symbols with a fixed size from `CTXSize`.
    static func symbol(_ size: CGFloat) -> Font { .system(size: size) }
    /// The tiny text on a `PageThumbnail`; a picture, not meant to be read.
    static func page(_ size: CGFloat) -> Font { .system(size: size, design: .monospaced) }
}
