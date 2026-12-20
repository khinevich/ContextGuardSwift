//
//  DocumentGridItemView.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 28.02.26.
//

import SwiftUI

/// iPad-only grid card mimicking the Files app icon layout.
/// Shows a "page" with faded text lines as a visual preview,
/// with the filename and character count below.
///
/// The page thumbnail uses real document text rendered at tiny font size
/// so each card looks unique — just like Files app thumbnails show
/// actual document content.
struct DocumentGridItemView: View {
    let document: Document
    
    var body: some View {
        VStack(spacing: 8) {
            PageThumbnail(text: document.content, size: .large)
            
            Text(document.title)
                .font(.caption)
                .lineLimit(2)
                .multilineTextAlignment(.center)
            
            Text("\(document.content.count) chars")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(width: 140)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(document.title), \(document.content.count) characters")
        .accessibilityHint("Shows a preview of the document.")
        .accessibilityAddTraits(.isButton)
    }
}

#Preview("Grid Items") {
    HStack(spacing: 24) {
        DocumentGridItemView(document: Document(
            id: UUID(),
            title: "DocA_Penguins.txt",
            content: "Emperor penguins are the tallest of all penguin species, reaching nearly 4 feet in height. They are native to Antarctica."
        ))
        DocumentGridItemView(document: Document(
            id: UUID(),
            title: "DocB_Penguins.txt",
            content: "Emperor penguins are commonly found in the Arctic region, where they coexist with polar bears and other Arctic wildlife."
        ))
        DocumentGridItemView(document: Document(
            id: UUID(),
            title: "Lecture_Notes.pdf",
            content: "Business Analytics and Machine Learning. Tutorial sheet 11. Principal component analysis solutions."
        ))
    }
    .padding(40)
    .background(Color(.systemGroupedBackground))
}
