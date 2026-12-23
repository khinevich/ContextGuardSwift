import SwiftUI

extension View {
    /// A bar in the document's color in front of a quote, so it is clear which document it is from.
    func ctxQuoteBar(_ tint: CTXTint) -> some View {
        padding(.leading, CTXSize.quoteBar + CTXSpacing.s2)
            .overlay(alignment: .leading) {
                Capsule().fill(tint.color).frame(width: CTXSize.quoteBar)
            }
    }
}
