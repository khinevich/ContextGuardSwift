/// How strong a tint is when it is used as a background or border.
enum CTXOpacity {
    /// Info cards.
    static let surface: Double = 0.06
    /// Badges, selected or marked rows and the demo on Home.
    static let badge: Double = 0.12
    /// Quoted words inside a paragraph.
    static let highlight: Double = 0.22
    /// Borders of pages.
    static let border: Double = 0.3
    /// Neutral hairline, fold and shadow of a page.
    static let pageDetail: Double = 0.15
    /// Text on a page.
    static let pageText: Double = 0.6
}
