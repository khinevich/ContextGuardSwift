import SwiftUI

/// Color tokens. The system colors adapt to light and dark mode by themselves.
enum CTXColor {
    static let textPrimary = Color(uiColor: .label)
    static let textSecondary = Color(uiColor: .secondaryLabel)
    /// Chevrons, preview lines.
    static let textTertiary = Color(uiColor: .tertiaryLabel)
    /// Symbols on a filled tile.
    static let onFill = Color.white
    /// Paper of a `PageThumbnail`.
    static let page = Color(uiColor: .systemBackground)
    /// Hairlines and the folded corner of a `PageThumbnail`.
    static let pageDetail = Color.gray
    static let shadow = Color.black
    /// Main buttons and the app's own symbols.
    static let accent = Color.blue
    /// Low severity: a yellow that is dark enough to read.
    static let gold = Color(red: 0.82, green: 0.68, blue: 0.15)
    /// Sustainability card in the demo.
    static let leaf = Color(red: 0.2, green: 0.65, blue: 0.35)

    /// One color per document. No red, orange or yellow: those stand for severity.
    static let documents: [Color] = [
        Color(red: 0.37, green: 0.55, blue: 0.85),  // Blue
        Color(red: 0.55, green: 0.40, blue: 0.80),  // Purple
        Color(red: 0.25, green: 0.65, blue: 0.65),  // Teal
        Color(red: 0.80, green: 0.50, blue: 0.25),  // Amber
        Color(red: 0.45, green: 0.65, blue: 0.40),  // Green
    ]
}
