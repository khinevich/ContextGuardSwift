//
//  DocumentRowView.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 27.02.26.
//

import SwiftUI

/// A single document row, used in the loaded documents list and in the demo.
///
/// Adapts to size class:
/// - iPhone (compact): icon + title + char count — same compact style
/// - iPad (regular): taller row with a mini page thumbnail on the left
///   showing real document text, plus a first-line preview
///
/// Pass `accentColor` to tint the icon, thumbnail border and title with the
/// document's color from `DocumentColorRegistry` (matches the issue cards).
struct DocumentRowView: View {
    let document: Document
    var accentColor: Color? = nil
    
    @Environment(\.horizontalSizeClass) private var sizeClass
    
    private var isCompact: Bool { sizeClass == .compact }
    
    var body: some View {
        HStack(spacing: isCompact ? 12 : 16) {
            if isCompact {
                Image(systemName: "doc.text.fill")
                    .foregroundStyle(accentColor ?? .blue)
            } else {
                PageThumbnail(text: document.content, borderColor: accentColor)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(document.title)
                    .font(isCompact ? .subheadline.weight(.medium) : .body.weight(.medium))
                    .foregroundStyle(accentColor ?? .primary)
                
                Text("\(document.content.count) characters")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                // iPad only: show first line of content
                if !isCompact {
                    Text(document.content.prefix(80).replacingOccurrences(of: "\n", with: " "))
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
            }
            
            Spacer()
            
            // Chevron hints that tapping opens a preview
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(isCompact ? 12 : 16)
        .frame(minHeight: isCompact ? 44 : 80)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
    }
}

#Preview("Document Row — iPhone") {
    VStack(spacing: 8) {
        DocumentRowView(document: Document(id: UUID(), title: "DocA_Penguins.txt", content: "Emperor penguins are native to Antarctica..."))
        DocumentRowView(document: Document(id: UUID(), title: "Lecture_Notes.pdf", content: String(repeating: "x", count: 3201)))
    }
    .padding(20)
    .environment(\.horizontalSizeClass, .compact)
}

#Preview("Document Row — iPad") {
    VStack(spacing: 8) {
        DocumentRowView(document: Document(id: UUID(), title: "DocA_Penguins.txt", content: "Emperor penguins are the tallest of all penguin species, reaching nearly 4 feet in height. They are native to Antarctica."))
        DocumentRowView(document: Document(id: UUID(), title: "Lecture_Notes.pdf", content: "Business Analytics and Machine Learning. Tutorial sheet 11. Solutions and worked examples."))
    }
    .padding(40)
    .environment(\.horizontalSizeClass, .regular)
}
