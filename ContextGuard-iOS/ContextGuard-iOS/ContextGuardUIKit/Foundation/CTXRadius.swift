import SwiftUI

enum CTXRadius {
    /// 4: small page thumbnail.
    static let xs: CGFloat = 4
    /// 8: icon tiles, large page thumbnail.
    static let sm: CGFloat = 8
    /// 12: rows, quotes and info cards.
    static let md: CGFloat = 12
    /// 16: large cards.
    static let lg: CGFloat = 16

    static func shape(_ radius: CGFloat) -> RoundedRectangle {
        RoundedRectangle(cornerRadius: radius)
    }
}
