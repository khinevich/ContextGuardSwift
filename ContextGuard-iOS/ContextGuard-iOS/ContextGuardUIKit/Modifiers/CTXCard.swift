import SwiftUI

extension View {
    /// Material surface with rounded corners: action cards, issue cards, rows.
    func ctxCard(radius: CGFloat = CTXRadius.lg) -> some View {
        background(.ultraThinMaterial, in: CTXRadius.shape(radius))
    }
}
