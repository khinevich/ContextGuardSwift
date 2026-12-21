/// How strong a tint is when it is used as a background or border.
enum CTXOpacity {
    /// Quotes and info cards.
    static let surface: Double = 0.06
    /// Icon tiles and badges.
    static let badge: Double = 0.12
    /// Borders of cards and pages.
    static let border: Double = 0.3
    /// Neutral hairline, fold and shadow of a page.
    static let pageDetail: Double = 0.15
    /// Text on a page.
    static let pageText: Double = 0.6
}
