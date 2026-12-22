import SwiftUI

extension View {
    /// Material surface with rounded corners: action cards, rows, groups of issues, passages.
    func ctxCard(radius: CGFloat = CTXRadius.lg) -> some View {
        background(.ultraThinMaterial, in: CTXRadius.shape(radius))
    }
}
