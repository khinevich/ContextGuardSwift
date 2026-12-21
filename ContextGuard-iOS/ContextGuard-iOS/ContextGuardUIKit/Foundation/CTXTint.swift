import SwiftUI

/// The color a component is tinted with. Models store this instead of a `Color`.
enum CTXTint: Hashable, Sendable {
    case blue, green, orange, purple, indigo, teal, leaf, red, gold, gray
    /// Color of the document at this position in the list of checked documents.
    case document(Int)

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
}
