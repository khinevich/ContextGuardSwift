import Foundation

/// Picks the color of a document, so the same file has the same color in rows and issue cards.
enum DocumentTint {
    /// Unknown titles (e.g. a file name the model got wrong) are gray
    /// instead of silently borrowing another document's color.
    static func tint(for title: String, among allTitles: [String]) -> CTXTint {
        var seen = Set<String>()
        let unique = allTitles.filter { seen.insert($0).inserted }
        return unique.firstIndex(of: title).map(CTXTint.document) ?? .gray
    }
}
