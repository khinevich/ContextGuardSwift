import SwiftUI

extension ActionCard {
    /// Data shown by an `ActionCard`. Display data only.
    struct Model: Equatable {
        var symbol: String
        var title: String
        var subtitle: String
        var tint: CTXTint
        /// `false`: gray symbol, no taps.
        var isEnabled: Bool = true
    }
}

#if DEBUG
extension ActionCard.Model {
    static let previewImport = Self(symbol: CTXSymbol.importFiles, title: "Import Files", subtitle: "Select .txt or .pdf", tint: .blue)
    static let previewScan = Self(symbol: CTXSymbol.scan, title: "Scan Files", subtitle: "Use iPhone/iPad camera", tint: .green)
    static let previewDisabled = Self(symbol: CTXSymbol.importFiles, title: "Import Files", subtitle: "Limit reached (3 docs)", tint: .blue, isEnabled: false)
}
#endif
