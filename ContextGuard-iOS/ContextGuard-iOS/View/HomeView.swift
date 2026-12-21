//
//  HomeView.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 27.02.26.
//

import SwiftUI
import FoundationModels

struct HomeView: View {
    var checker: ConsistencyChecker
    @Binding var showFileImporter: Bool
    @Binding var showScanner: Bool
    @Binding var showDemo: Bool

    @Environment(\.horizontalSizeClass) private var sizeClass

    @State private var previewDocument: Document? = nil
    @State private var useGridView: Bool = false
    @State private var showClearConfirmation = false
    /// Measured height of the document list's content, so the non-scrolling list
    /// grows with Dynamic Type and long titles instead of clipping rows.
    @State private var listContentHeight: CGFloat?
    #if DEBUG
    @State private var versionTaps = 0
    @State private var lastVersionTap = Date.distantPast
    #endif

    private var layout: AppLayout { AppLayout.current(for: sizeClass) }
    private var isCompact: Bool { sizeClass == .compact }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: layout.sectionSpacing) {
                headerSection

                if !checker.documents.isEmpty {
                    loadedDocumentsSection
                }

                // Token limit disclaimer — shown when documents are loaded
                if !checker.documents.isEmpty {
                    tokenLimitDisclaimer
                }

                actionButtonsSection

                if !checker.documents.isEmpty {
                    runCheckButton
                }

                Divider()
                    .padding(.horizontal, layout.horizontalPadding)

                demoSection
                footerSection
            }
            .padding(.vertical, layout.sectionSpacing)
        }
        .sheet(item: $previewDocument) { doc in
            DocumentSheet(model: .init(document: doc)) { previewDocument = nil }
        }
        .alert("Clear All Documents?", isPresented: $showClearConfirmation) {
            Button("Clear All", role: .destructive) {
                withAnimation { checker.clear() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will remove ^[\(checker.documents.count) loaded document](inflect: true).")
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HeroHeader(model: .init(
            symbol: CTXSymbol.app,
            tint: .blue,
            title: "Context Guard",
            message: "Check your documents for contradictions\nusing on-device AI — fully offline, fully private.",
            size: .screen
        ))
        .padding(.horizontal, layout.horizontalPadding)
    }

    // MARK: - Loaded Documents

    private var loadedDocumentsSection: some View {
        VStack(alignment: .leading, spacing: CTXSpacing.s3) {
            HStack {
                Text("Loaded Documents")
                    .font(CTXFont.headline)
                    .accessibilityAddTraits(.isHeader)

                Spacer()

                Text("\(checker.documents.count) of \(ConsistencyChecker.maxDocuments)")
                    .font(CTXFont.subheadline)
                    .foregroundStyle(CTXColor.textSecondary)
                    .accessibilityLabel("\(checker.documents.count) of \(ConsistencyChecker.maxDocuments) documents loaded")

                if !isCompact {
                    Picker("Layout", selection: $useGridView) {
                        Image(systemName: CTXSymbol.list)
                            .accessibilityLabel("List")
                            .tag(false)
                        Image(systemName: CTXSymbol.grid)
                            .accessibilityLabel("Grid")
                            .tag(true)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 100)
                }

                Button(role: .destructive) {
                    showClearConfirmation = true
                } label: {
                    Image(systemName: CTXSymbol.trash)
                        .font(CTXFont.subheadline)
                        .frame(minWidth: CTXSize.tap, minHeight: CTXSize.tap, alignment: .trailing)
                        .contentShape(Rectangle())
                }
                .tint(CTXTint.red.color)
                .accessibilityLabel("Clear all documents")
            }

            if useGridView && !isCompact {
                gridDocumentsView
            } else {
                listDocumentsView
            }
        }
        .padding(.horizontal, layout.horizontalPadding)
    }

    // MARK: - List View

    private var listDocumentsView: some View {
        // First-layout estimate only; replaced by the measured content height.
        let estimatedHeight = CGFloat(checker.documents.count) * (isCompact ? 86 : 105) + 8

        return List {
            ForEach(checker.documents, id: \.id) { doc in
                DocumentRow(model: .init(document: doc)) { previewDocument = doc }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) {
                        withAnimation { checker.removeDocument(id: doc.id) }
                    } label: {
                        Label("Delete", systemImage: CTXSymbol.trash)
                    }
                    Button { previewDocument = doc } label: {
                        Label("Preview", systemImage: CTXSymbol.preview)
                    }
                    .tint(CTXColor.accent)
                }
                .listRowInsets(EdgeInsets(top: CTXSpacing.s1, leading: 0, bottom: CTXSpacing.s1, trailing: 0))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            }
        }
        .listStyle(.plain)
        .scrollDisabled(true)
        .scrollContentBackground(.hidden)
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.contentSize.height + geometry.contentInsets.top + geometry.contentInsets.bottom
        } action: { _, newHeight in
            // The first report can arrive before any row is laid out.
            if newHeight > 1 { listContentHeight = newHeight }
        }
        .frame(height: listContentHeight ?? estimatedHeight)
    }

    // MARK: - Grid View (iPad)

    private var gridDocumentsView: some View {
        let columns = [GridItem(.adaptive(minimum: CTXSize.gridItem, maximum: 160), spacing: CTXSpacing.s5)]

        return LazyVGrid(columns: columns, spacing: CTXSpacing.s5) {
            ForEach(checker.documents, id: \.id) { doc in
                DocumentGridItem(model: .init(document: doc)) { previewDocument = doc }
                .accessibilityAction(named: "Delete") {
                    withAnimation { checker.removeDocument(id: doc.id) }
                }
                .contextMenu {
                    Button { previewDocument = doc } label: {
                        Label("Preview", systemImage: CTXSymbol.preview)
                    }
                    Button(role: .destructive) {
                        withAnimation { checker.removeDocument(id: doc.id) }
                    } label: {
                        Label("Delete", systemImage: CTXSymbol.trash)
                    }
                }
            }
        }
        .padding(.vertical, CTXSpacing.s2)
    }

    // MARK: - Token Limit Disclaimer

    /// The model's real context size: 4,096 on iOS 26, reported by the system on iOS 27.
    private var contextTokens: Int { SystemLanguageModel.default.contextSize }
    private var contextWords: Int { contextTokens * 3 / 4 / 100 * 100 }

    private var tokenLimitDisclaimer: some View {
        InfoCard(model: .init(
            symbol: CTXSymbol.info,
            tint: .blue,
            paragraphs: [.detail("The on-device AI reads about **\(contextTokens.formatted()) tokens** (~\(contextWords.formatted()) words) at once, including its instructions and answer. Imports are limited to **\(ConsistencyChecker.maxDocuments) files** of 1–3 pages each. If the text is too long, the check stops and tells you how much to remove.")],
            style: .compact
        ))
        .padding(.horizontal, layout.horizontalPadding)
    }

    // MARK: - Action Buttons

    private var actionButtonsSection: some View {
        Group {
            if isCompact {
                VStack(spacing: layout.cardSpacing) { actionCards }
            } else {
                HStack(spacing: layout.cardSpacing) { actionCards }
            }
        }
        .padding(.horizontal, layout.horizontalPadding)
    }

    @ViewBuilder
    private var actionCards: some View {
        let limitText = "Limit reached (\(ConsistencyChecker.maxDocuments) docs)"

        ActionCard(model: .init(
            symbol: CTXSymbol.importFiles,
            title: "Import Files",
            subtitle: checker.canAddMore ? "Select .txt or .pdf" : limitText,
            tint: .blue,
            isEnabled: checker.canAddMore
        )) { showFileImporter = true }

        ActionCard(model: .init(
            symbol: CTXSymbol.scan,
            title: "Scan Files",
            subtitle: checker.canAddMore ? "Use iPhone/iPad camera" : limitText,
            tint: .green,
            isEnabled: checker.canAddMore
        )) { showScanner = true }
    }

    // MARK: - Run Check

    private var runCheckButton: some View {
        PrimaryButton(model: .init(title: "Check for Contradictions", symbol: CTXSymbol.check)) {
            checker.startCheck()
        }
        .padding(.horizontal, layout.horizontalPadding)
    }

    // MARK: - Demo

    private var demoSection: some View {
        VStack(spacing: CTXSpacing.s3) {
            Text("First time? Try it out:")
                .font(CTXFont.subheadline)
                .foregroundStyle(CTXColor.textSecondary)

            SecondaryButton(model: .init(title: "Interactive Demo", symbol: CTXSymbol.play, style: .highlighted)) {
                showDemo = true
            }
        }
    }

    // MARK: - Footer

    private var footerSection: some View {
        VStack(spacing: CTXSpacing.s4) {
            Divider()
                .padding(.horizontal, layout.horizontalPadding)

            VStack(spacing: CTXSpacing.s2) {
                Text("Created by Mikhail Khinevich")
                    .font(CTXFont.footnoteMedium)
                    .foregroundStyle(CTXColor.textSecondary)

                HStack(spacing: CTXSpacing.s4) {
                    Link(destination: URL(string: "https://www.linkedin.com/in/mikhail-khinevich-a56399219/")!) {
                        Label("LinkedIn", systemImage: CTXSymbol.person)
                    }
                    Link(destination: URL(string: "https://github.com/khinevich")!) {
                        Label("GitHub", systemImage: CTXSymbol.code)
                    }
                }
                .font(CTXFont.footnote)
                .tint(CTXColor.accent)
            }

            Divider()
                .padding(.horizontal, layout.horizontalPadding)

            InfoCard(model: .init(
                symbol: CTXSymbol.warning,
                tint: .gray,
                paragraphs: [.detail("**AI Disclaimer.** Results are generated by an on-device Large Language Model and may contain inaccuracies or hallucinations. Always verify findings independently before acting on them. This tool is intended as a verification aid only and does not constitute legal, editorial, or factual authority. In accordance with the EU AI Act (Regulation (EU) 2024/1689), users are informed that AI-assisted output requires human oversight.")],
                style: .plain
            ))
            .padding(.horizontal, layout.horizontalPadding)

            versionRow
                .padding(.bottom, CTXSpacing.s2)
        }
    }

    // MARK: - Version

    /// "Version 2.0 (2)", read from the bundle. In Debug builds, five taps open the debug menu.
    private var versionRow: some View {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"

        return Text("Version \(version) (\(build))")
            .font(CTXFont.caption)
            .foregroundStyle(CTXColor.textTertiary)
            .frame(minWidth: CTXSize.tap, minHeight: CTXSize.tap)
            .contentShape(Rectangle())
            #if DEBUG
            .onTapGesture(perform: countVersionTap)
            #endif
            .accessibilityLabel("Version \(version), build \(build)")
    }

    #if DEBUG
    /// Five taps, each within a second of the last, open the debug menu.
    private func countVersionTap() {
        let now = Date.now
        versionTaps = now.timeIntervalSince(lastVersionTap) < 1 ? versionTaps + 1 : 1
        lastVersionTap = now
        if versionTaps >= 5 {
            versionTaps = 0
            NotificationCenter.default.post(name: .openDebugMenu, object: nil)
        }
    }
    #endif
}

// MARK: - Previews

#Preview("Home — Empty") {
    @Previewable @State var showFiles = false
    @Previewable @State var showScanner = false
    @Previewable @State var showDemo = false
    let checker = ConsistencyChecker()

    NavigationStack {
        HomeView(checker: checker, showFileImporter: $showFiles, showScanner: $showScanner, showDemo: $showDemo)
    }
}

#Preview("Home — With Documents") {
    @Previewable @State var showFiles = false
    @Previewable @State var showScanner = false
    @Previewable @State var showDemo = false
    let checker = ConsistencyChecker()

    NavigationStack {
        HomeView(checker: checker, showFileImporter: $showFiles, showScanner: $showScanner, showDemo: $showDemo)
            .onAppear {
                checker.addDocument(Document(id: UUID(), title: "DocA_Penguins.txt", content: "Emperor penguins are native to Antarctica..."))
                checker.addDocument(Document(id: UUID(), title: "DocB_Penguins.txt", content: "Emperor penguins are found in the Arctic..."))
            }
    }
}
