import Foundation

extension String {
    /// Resolves `^[2 document](inflect: true)` to "2 documents".
    init(inflected text: String.LocalizationValue) {
        self.init(AttributedString(localized: text).characters)
    }
}
