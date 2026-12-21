import SwiftUI

extension View {
    /// Lightly colored surface with rounded corners: quotes, suggested fixes, info cards.
    func ctxTintedSurface(_ tint: CTXTint) -> some View {
        background(tint.color.opacity(CTXOpacity.surface), in: CTXRadius.shape(CTXRadius.md))
    }
}
