import SwiftUI

extension Text {
    /// Shows `**bold**` as bold. Only for the app's own texts, never for text from documents:
    /// a file name such as `my_notes_v2.txt` would lose its underscores.
    init(ctxMarkdown text: String) {
        self.init(LocalizedStringKey(text))
    }
}
