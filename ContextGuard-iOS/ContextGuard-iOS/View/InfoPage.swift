//
//  InfoPage.swift
//  ContextGuard
//

import SwiftUI

/// Scrolling page of texts the user reads once. Opened from `AboutView`, which has the navigation.
struct InfoPage<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CTXSpacing.s5) { content }
                .padding(CTXSpacing.s5)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// A paragraph in an `InfoPage`, with or without a heading. The text can contain `**bold**`.
struct InfoSection: View {
    var title: String?
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: CTXSpacing.s2) {
            if let title {
                Text(title)
                    .font(CTXFont.headline)
                    .foregroundStyle(CTXColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
            }
            Text(ctxMarkdown: text)
                .font(CTXFont.subheadline)
                .foregroundStyle(CTXColor.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
