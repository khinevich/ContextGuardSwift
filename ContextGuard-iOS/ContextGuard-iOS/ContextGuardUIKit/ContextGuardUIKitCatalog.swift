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
        ("largeTitle", CTXFont.largeTitle), ("title2", CTXFont.title2),
        ("title3", CTXFont.title3), ("headline", CTXFont.headline), ("body", CTXFont.body),
        ("bodyMedium", CTXFont.bodyMedium), ("subheadline", CTXFont.subheadline),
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
                    Text(name).font(CTXFont.footnote).foregroundStyle(tint.text)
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
            Sample(caption: "IconTile (demo on Home)") { IconTile(model: .previewDemo) }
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
            Sample(caption: "PrimaryButton · inline (demo steps)") { PrimaryButton(model: .previewInline) }
            Sample(caption: "SecondaryButton") { SecondaryButton(model: .previewPlain) }
            Sample(caption: "SecondaryButton · symbol (On-device AI)") { SecondaryButton(model: .previewSymbol) }
            Sample(caption: "InfoButton · about (Home)") { InfoButton(model: .previewAbout) }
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
            Sample(caption: "ActionRow · demo (Home)") { ActionRow(model: .previewDemo) }
            Sample(caption: "InfoCard · card") { InfoCard(model: .previewCard) }
            Sample(caption: "InfoCard · card with title, detail and link") { InfoCard(model: .previewFull) }
            Sample(caption: "InfoCard · compact (notes)") { InfoCard(model: .previewCompact) }
            Sample(caption: "PassageBlock · paragraph with the quote") { PassageBlock(model: .previewQuote) }
            Sample(caption: "PassageBlock · quote, not found in the document") { PassageBlock(model: .previewNoParagraph) }
            Sample(caption: "SuggestedFix") {
                SuggestedFix(text: "Verify the correct habitat. Emperor penguins are native to Antarctica.")
            }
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
            Sample(caption: "DocumentLegend") { DocumentLegend(model: .previewTwo) }
            Sample(caption: "IssueRow · open / selected (iPad) / solved") {
                VStack(spacing: 0) {
                    IssueRow(model: .previewOpen)
                    IssueRow(model: .previewSelected)
                    IssueRow(model: .previewSolved)
                }
                .ctxCard()
            }
            Sample(caption: "IssueRow · very large text") {
                IssueRow(model: .previewOpen).ctxCard().dynamicTypeSize(.accessibility3)
            }
        }
    }
}

private struct FeedbackPage: View {
    @State private var isSheetShown = false

    var body: some View {
        CatalogPage {
            Sample(caption: "StatusMessage · nothing found") { StatusMessage(model: .previewSuccess) }
            Sample(caption: "StatusMessage · check failed") { StatusMessage(model: .previewError) }
            Sample(caption: "SetupGuide · with steps (Apple Intelligence is off)") { SetupGuide(model: .previewSteps) }
            Sample(caption: "SetupGuide · nothing to do (device not supported)") { SetupGuide(model: .previewNoSteps) }
            Sample(caption: "AnalysisProgress · comparing") { AnalysisProgress(model: .previewComparing) }
            Sample(caption: "AnalysisProgress · checking again") { AnalysisProgress(model: .previewConfirming) }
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
            Sample(caption: "StepProgress · first step / third step (demo)") {
                StepProgress(model: .previewStart)
                StepProgress(model: .previewMiddle)
            }
            Sample(caption: "HeroHeader · step (demo)") { HeroHeader(model: .previewStep) }
            Sample(caption: "HeroHeader · step with message") { HeroHeader(model: .previewStepMessage) }
        }
    }
}

#Preview {
    NavigationStack { ContextGuardUIKitCatalog() }
}
#endif
