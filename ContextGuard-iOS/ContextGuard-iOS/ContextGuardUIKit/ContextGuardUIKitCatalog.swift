#if DEBUG
import SwiftUI

/// DEBUG-only catalog of every component, grouped like the folders. Needs a surrounding `NavigationStack`.
struct ContextGuardUIKitCatalog: View {
    private enum Page: String, CaseIterable, Identifiable {
        case foundation = "Foundation"

        var id: String { rawValue }

        @ViewBuilder var destination: some View {
            switch self {
            case .foundation: FoundationPage()
            }
        }
    }

    var body: some View {
        List(Page.allCases) { page in
            NavigationLink(page.rawValue) {
                page.destination
                    .navigationTitle(page.rawValue)
                    .navigationBarTitleDisplayMode(.inline)
            }
        }
        .navigationTitle("ContextGuardUIKit")
    }
}

// MARK: - Helpers

private struct CatalogPage<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CTXSpacing.s6) { content }
                .padding(CTXSpacing.s4)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct Sample<Content: View>: View {
    let caption: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: CTXSpacing.s2) {
            Text(caption)
                .font(CTXFont.footnote)
                .foregroundStyle(CTXColor.textSecondary)
            content
        }
    }
}

// MARK: - Pages

private struct FoundationPage: View {
    private let tints: [(String, CTXTint)] = [
        ("blue", .blue), ("green", .green), ("orange", .orange), ("purple", .purple),
        ("indigo", .indigo), ("teal", .teal), ("leaf", .leaf), ("red", .red),
        ("gold", .gold), ("gray", .gray),
    ]
    private let documents: [(String, CTXTint)] = CTXColor.documents.indices.map { ("document \($0)", .document($0)) }
    private let texts: [(String, Color)] = [
        ("textPrimary", CTXColor.textPrimary), ("textSecondary", CTXColor.textSecondary),
        ("textTertiary", CTXColor.textTertiary), ("accent", CTXColor.accent),
    ]
    private let fonts: [(String, Font)] = [
        ("largeTitle", CTXFont.largeTitle), ("title2", CTXFont.title2), ("title2Medium", CTXFont.title2Medium),
        ("title3", CTXFont.title3), ("headline", CTXFont.headline), ("body", CTXFont.body),
        ("bodyMedium", CTXFont.bodyMedium), ("callout", CTXFont.callout), ("subheadline", CTXFont.subheadline),
        ("subheadlineMedium", CTXFont.subheadlineMedium), ("subheadlineSemibold", CTXFont.subheadlineSemibold),
        ("footnote", CTXFont.footnote), ("footnoteMedium", CTXFont.footnoteMedium), ("caption", CTXFont.caption),
        ("captionBold", CTXFont.captionBold), ("caption2", CTXFont.caption2), ("caption2Bold", CTXFont.caption2Bold),
    ]

    var body: some View {
        CatalogPage {
            Sample(caption: "CTXTint") { swatches(tints) }
            Sample(caption: "CTXTint · documents") { swatches(documents) }
            Sample(caption: "CTXColor · text and accent") {
                ForEach(texts, id: \.0) { name, color in
                    Text(name).font(CTXFont.body).foregroundStyle(color)
                }
            }
            Sample(caption: "CTXFont") {
                ForEach(fonts, id: \.0) { name, font in
                    Text(name).font(font).foregroundStyle(CTXColor.textPrimary)
                }
            }
            Sample(caption: "ctxCard / ctxTintedSurface") {
                HStack(spacing: CTXSpacing.s3) {
                    Text("Card").font(CTXFont.body).padding(CTXSpacing.s4).ctxCard()
                    Text("Tinted").font(CTXFont.body).padding(CTXSpacing.s4).ctxTintedSurface(.blue)
                }
            }
        }
    }

    private func swatches(_ tints: [(String, CTXTint)]) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: CTXSpacing.s3) {
            ForEach(tints, id: \.0) { name, tint in
                VStack(spacing: CTXSpacing.s1) {
                    CTXRadius.shape(CTXRadius.md).fill(tint.color).frame(height: CTXSize.tap)
                    Text(name).font(CTXFont.footnote).foregroundStyle(CTXColor.textSecondary)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { ContextGuardUIKitCatalog() }
}
#endif
