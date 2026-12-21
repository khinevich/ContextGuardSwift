import Foundation

extension DocumentRow.Model {
    init(document: Document, tint: CTXTint? = nil) {
        self.init(
            title: document.title,
            detail: document.characterCountText,
            pageText: document.pageText,
            tint: tint
        )
    }
}

extension DocumentGridItem.Model {
    init(document: Document) {
        self.init(title: document.title, detail: document.characterCountText, pageText: document.pageText)
    }
}

extension DocumentSheet.Model {
    init(document: Document) {
        self.init(title: document.title, text: document.content)
    }
}

private extension Document {
    var characterCountText: String {
        String(inflected: "^[\(content.count) character](inflect: true)")
    }

    /// Enough text to fill the largest thumbnail.
    var pageText: String { String(content.prefix(300)) }
}
