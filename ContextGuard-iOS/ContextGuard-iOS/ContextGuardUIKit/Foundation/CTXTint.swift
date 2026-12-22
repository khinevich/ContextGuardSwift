import SwiftUI

/// The color a component is tinted with. Models store this instead of a `Color`.
enum CTXTint: Hashable, Sendable {
    case blue, green, orange, purple, indigo, teal, leaf, red, gold, gray
    /// Color of the document at this position in the list of checked documents.
    case document(Int)

    /// Fills, icons, borders and surfaces. Too light for text: use `text` there.
    var color: Color {
        switch self {
        case .blue: .blue
        case .green: .green
        case .orange: .orange
        case .purple: .purple
        case .indigo: .indigo
        case .teal: .teal
        case .leaf: CTXColor.leaf
        case .red: .red
        case .gold: CTXColor.gold
        case .gray: .gray
        case .document(let index): CTXColor.documents[index % CTXColor.documents.count]
        }
    }

    /// The same hue for words: at least 4.5:1 on the page, on cards and on the tint's own badge fill.
    var text: Color {
        switch self {
        case .blue: CTXColor.adaptive(light: 0x0065BE, dark: 0x0C96FF)
        case .green: CTXColor.adaptive(light: 0x1F7836, dark: 0x30D158)
        case .orange: CTXColor.adaptive(light: 0xA94F00, dark: 0xFF9230)
        case .purple: CTXColor.adaptive(light: 0xA81CBB, dark: 0xE051F4)
        case .indigo: CTXColor.adaptive(light: 0x5346F4, dark: 0x7B89FF)
        case .teal: CTXColor.adaptive(light: 0x00737A, dark: 0x00D2E0)
        case .leaf: CTXColor.adaptive(light: 0x24763F, dark: 0x34A95B)
        case .red: CTXColor.adaptive(light: 0xCB0004, dark: 0xFF5457)
        case .gold: CTXColor.adaptive(light: 0x7C6717, dark: 0xD1AD26)
        case .gray: CTXColor.adaptive(light: 0x66666B, dark: 0x949499)
        case .document(let index): CTXColor.documentTexts[index % CTXColor.documentTexts.count]
        }
    }
}
