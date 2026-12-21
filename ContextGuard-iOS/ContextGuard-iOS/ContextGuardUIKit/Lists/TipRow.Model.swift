import SwiftUI

extension TipRow {
    /// Data shown by a `TipRow`. Display data only.
    struct Model: Equatable {
        var icon: IconTile.Model
        var title: String
        /// Can contain `**bold**`.
        var detail: String
    }
}

#if DEBUG
extension TipRow.Model {
    static let previewScan = Self(
        icon: .previewTinted, title: "Scan Paper Documents",
        detail: "Use your iPhone or iPad camera to **scan printed handouts**, whiteboards, or notes."
    )
}
#endif
