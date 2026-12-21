#if DEBUG
import SwiftUI

/// DEBUG-only catalog of every component, grouped like the folders. Needs a surrounding `NavigationStack`.
struct ContextGuardUIKitCatalog: View {
    private enum Page: String, CaseIterable, Identifiable {
        case foundation = "Foundation"
        case indicators = "Indicators"
        case media = "Media"
        case buttons = "Buttons"
        case cards = "Cards"
        case lists = "Lists"
        case feedback = "Feedback"
        case navigation = "Navigation"

        var id: String { rawValue }

        @ViewBuilder var destination: some View {
            switch self {
            case .foundation: FoundationPage()
            case .indicators: IndicatorsPage()
            case .media: MediaPage()
            case .buttons: ButtonsPage()
            case .cards: CardsPage()
            case .lists: ListsPage()
            case .feedback: FeedbackPage()
            case .navigation: NavigationPage()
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

private struct IndicatorsPage: View {
    var body: some View {
        CatalogPage {
            Sample(caption: "SeverityBadge · high / medium / low") {
                HStack(spacing: CTXSpacing.s3) {
                    SeverityBadge(model: .previewHigh)
                    SeverityBadge(model: .previewMedium)
                    SeverityBadge(model: .previewLow)
                }
            }
            Sample(caption: "IconTile · solid (issue card)") { IconTile(model: .previewSolid) }
            Sample(caption: "IconTile · tinted (tips)") { IconTile(model: .previewTinted) }
        }
    }
}

private struct MediaPage: View {
    var body: some View {
        CatalogPage {
            Sample(caption: "PageThumbnail · small (iPad row)") { PageThumbnail(model: .previewSmall) }
            Sample(caption: "PageThumbnail · small, tinted") { PageThumbnail(model: .previewTinted) }
            Sample(caption: "PageThumbnail · large (iPad grid)") { PageThumbnail(model: .previewLarge) }
        }
    }
}

private struct ButtonsPage: View {
    var body: some View {
        CatalogPage {
            Sample(caption: "PrimaryButton · large, symbol (Home)") { PrimaryButton(model: .previewCheck) }
            Sample(caption: "PrimaryButton · large (end of the demo)") { PrimaryButton(model: .previewPlain) }
            Sample(caption: "PrimaryButton · inline (demo steps)") { PrimaryButton(model: .previewInline) }
            Sample(caption: "SecondaryButton · neutral") { SecondaryButton(model: .previewNeutral) }
            Sample(caption: "SecondaryButton · highlighted (demo on Home)") { SecondaryButton(model: .previewHighlighted) }
        }
    }
}

private struct CardsPage: View {
    var body: some View {
        CatalogPage {
            Sample(caption: "ActionCard · import / scan") {
                ActionCard(model: .previewImport)
                ActionCard(model: .previewScan)
            }
            Sample(caption: "ActionCard · limit reached") { ActionCard(model: .previewDisabled) }
            Sample(caption: "InfoCard · card") { InfoCard(model: .previewCard) }
            Sample(caption: "InfoCard · card with title, detail and link") { InfoCard(model: .previewFull) }
            Sample(caption: "InfoCard · compact (limit note)") { InfoCard(model: .previewCompact) }
            Sample(caption: "InfoCard · plain (AI disclaimer)") { InfoCard(model: .previewPlain) }
            Sample(caption: "PassageBlock · quote") { PassageBlock(model: .previewQuote) }
            Sample(caption: "PassageBlock · quote, not found in the document") { PassageBlock(model: .previewNoParagraph) }
            Sample(caption: "PassageBlock · suggested fix") { PassageBlock(model: .previewSuggestion) }
            Sample(caption: "IssueCard · high, tap to collapse") { ToggledIssueCard(model: .previewHigh) }
            Sample(caption: "IssueCard · medium") { ToggledIssueCard(model: .previewMedium) }
            Sample(caption: "IssueCard · low") { ToggledIssueCard(model: .previewLow) }
            Sample(caption: "IssueCard · collapsed") { ToggledIssueCard(model: .previewCollapsed) }
            Sample(caption: "IssueCard · iPad layout") {
                ToggledIssueCard(model: .previewHigh).environment(\.horizontalSizeClass, .regular)
            }
            Sample(caption: "IssueCard · very large text") {
                ToggledIssueCard(model: .previewHigh).dynamicTypeSize(.accessibility3)
            }
        }
    }
}

/// `IssueCard` is stateless, so the catalog holds the open/closed state.
private struct ToggledIssueCard: View {
    @State var model: IssueCard.Model

    var body: some View {
        IssueCard(model: model) {
            withAnimation(.easeInOut(duration: 0.25)) { model.isExpanded.toggle() }
        }
    }
}

private struct ListsPage: View {
    var body: some View {
        CatalogPage {
            Sample(caption: "DocumentRow · iPhone: plain / tinted / long name") {
                VStack(spacing: CTXSpacing.s2) {
                    DocumentRow(model: .previewPlain)
                    DocumentRow(model: .previewTinted)
                    DocumentRow(model: .previewLongTitle)
                }
                .environment(\.horizontalSizeClass, .compact)
            }
            Sample(caption: "DocumentRow · iPad: plain / tinted") {
                VStack(spacing: CTXSpacing.s2) {
                    DocumentRow(model: .previewPlain)
                    DocumentRow(model: .previewTinted)
                }
                .environment(\.horizontalSizeClass, .regular)
            }
            Sample(caption: "DocumentGridItem · normal / long name (iPad)") {
                HStack(alignment: .top, spacing: CTXSpacing.s5) {
                    DocumentGridItem(model: .previewDocument)
                    DocumentGridItem(model: .previewLongTitle)
                }
            }
            Sample(caption: "TipRow · last demo step") { TipRow(model: .previewScan) }
        }
    }
}

private struct FeedbackPage: View {
    @State private var isSheetShown = false

    var body: some View {
        CatalogPage {
            Sample(caption: "ResultBanner · issues found") { ResultBanner(model: .previewIssues) }
            Sample(caption: "ResultBanner · nothing found") { ResultBanner(model: .previewNoIssues) }
            Sample(caption: "StatusMessage · success") { StatusMessage(model: .previewSuccess) }
            Sample(caption: "StatusMessage · error") { StatusMessage(model: .previewError) }
            Sample(caption: "AnalysisProgress · real check") { AnalysisProgress(model: .previewCancellable) }
            Sample(caption: "AnalysisProgress · demo") { AnalysisProgress(model: .previewDemo) }
            Sample(caption: "DocumentSheet · tap to open") {
                Button("Open DocumentSheet") { isSheetShown = true }
            }
        }
        .sheet(isPresented: $isSheetShown) {
            DocumentSheet(model: .previewDocument) { isSheetShown = false }
        }
    }
}

private struct NavigationPage: View {
    var body: some View {
        CatalogPage {
            Sample(caption: "HeroHeader · screen (Home)") { HeroHeader(model: .previewScreen) }
            Sample(caption: "HeroHeader · step (demo)") { HeroHeader(model: .previewStep) }
            Sample(caption: "HeroHeader · step with message") { HeroHeader(model: .previewStepMessage) }
        }
    }
}

#Preview {
    NavigationStack { ContextGuardUIKitCatalog() }
}
#endif
