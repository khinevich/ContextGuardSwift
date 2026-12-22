import SwiftUI

extension DocumentLegend {
    /// Data shown by a `DocumentLegend`. Display data only.
    struct Model: Equatable {
        var documents: [Item]

        struct Item: Equatable {
            var name: String
            var tint: CTXTint
        }
    }
}

#if DEBUG
extension DocumentLegend.Model {
    static let previewTwo = Self(documents: [
        .init(name: "DocA_Penguins.txt", tint: .document(0)),
        .init(name: "DocB_Penguins.txt", tint: .document(1)),
    ])
    static let previewOne = Self(documents: [.init(name: "DocA_Penguins.txt", tint: .document(0))])
}
#endif
