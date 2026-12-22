import SwiftUI

/// Color tokens. The system colors adapt to light and dark mode by themselves.
enum CTXColor {
    static let textPrimary = Color(uiColor: .label)
    /// The system's secondary label, but darker in light mode: at least 4.5:1 on cards and tinted surfaces.
    static let textSecondary = Color(uiColor: UIColor { traits in
        let label = UIColor.secondaryLabel.resolvedColor(with: traits)
        return traits.userInterfaceStyle == .dark ? label : label.withAlphaComponent(max(label.cgColor.alpha, 0.75))
    })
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
    /// Low severity: icon tiles, badge fills and borders. Text uses `CTXTint.text`.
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

    /// Text in a document's color, in the order of `documents`.
    static let documentTexts: [Color] = [
        adaptive(light: 0x2D64C0, dark: 0x6B95DC),
        adaptive(light: 0x784CC3, dark: 0xA283D6),
        adaptive(light: 0x2C7171, dark: 0x40A6A6),
        adaptive(light: 0x935927, dark: 0xCD8345),
        adaptive(light: 0x4B7142, dark: 0x73A666),
    ]

    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat(hex >> 16 & 0xFF) / 255,
                green: CGFloat(hex >> 8 & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}
