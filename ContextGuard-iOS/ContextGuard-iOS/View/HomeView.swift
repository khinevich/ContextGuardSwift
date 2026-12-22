//
//  HomeView.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 27.02.26.
//

import SwiftUI
import FoundationModels
import VisionKit

struct HomeView: View {
    var checker: ConsistencyChecker
    @Binding var showFileImporter: Bool
    @Binding var showScanner: Bool
    @Binding var showDemo: Bool

    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var previewDocument: Document? = nil
    @State private var useGridView: Bool = false
    @State private var showClearConfirmation = false
    @State private var showAbout = false
    /// Measured height of the document list's content, so the non-scrolling list
    /// grows with Dynamic Type and long titles instead of clipping rows.
    @State private var listContentHeight: CGFloat?
    /// Visible height of the scroll view.
    @State private var viewportHeight: CGFloat?
    #if DEBUG
    /// Set in About. The debug menu can only open once About is closed.
    @State private var opensDebugMenu = false
    #endif

    private var layout: AppLayout { AppLayout.current(for: sizeClass) }
    private var isCompact: Bool { sizeClass == .compact }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: layout.sectionSpacing) {
                headerSection
                availabilityNotice

                // On iPhone, the check button follows the list, so it is visible without scrolling.
                if !checker.documents.isEmpty {
                    loadedDocumentsSection
                    if isCompact { runCheckButton }
                }

                actionButtonsSection

                if !checker.documents.isEmpty && !isCompact {
                    runCheckButton
                }

                demoCard

                Spacer(minLength: 0)
                footerSection
            }
            .padding(.vertical, layout.sectionSpacing)
            // At least as tall as the screen, so the footer sits at the bottom of an empty Home.
            .frame(minHeight: viewportHeight)
        }
        .onGeometryChange(for: CGFloat.self) { geometry in
            geometry.size.height
        } action: { viewportHeight = $0 }
        .sheet(item: $previewDocument) { doc in
            DocumentSheet(model: .init(document: doc)) { previewDocument = nil }
        }
        .sheet(isPresented: $showAbout, onDismiss: openDebugMenuIfRequested) {
            AboutView {
                #if DEBUG
                opensDebugMenu = true
                #endif
                showAbout = false
            }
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

    // MARK: - Apple Intelligence Status

    /// Shown only while the AI check can't run, so users know before they import documents.
    @ViewBuilder
    private var availabilityNotice: some View {
        if let failure = AnalysisErrorMessage.failure(for: SystemLanguageModel.default.availability) {
            InfoCard(model: .init(
                symbol: CTXSymbol.warning,
                tint: .orange,
                title: "AI Check Not Available",
                paragraphs: [.detail("\(failure.message) You can still try the Interactive Demo.")],
                style: .compact
            ))
            .padding(.horizontal, layout.horizontalPadding)
        }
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

    // MARK: - Action Buttons

    private var actionButtonsSection: some View {
        Group {
            // Half an iPhone's width is too narrow for the accessibility text sizes.
            if isCompact && dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: layout.cardSpacing) { actionCards }
            } else {
                HStack(spacing: layout.cardSpacing) { actionCards }
                    .fixedSize(horizontal: false, vertical: true)   // both as tall as the taller one
            }
        }
        .padding(.horizontal, layout.horizontalPadding)
    }

    @ViewBuilder
    private var actionCards: some View {
        let limitText = "Limit reached (\(ConsistencyChecker.maxDocuments) docs)"
        // False without a document camera, e.g. when the iPad app runs on a Mac.
        let canScan = VNDocumentCameraViewController.isSupported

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
            subtitle: !canScan ? "Not available on this device" : checker.canAddMore ? "Use iPhone/iPad camera" : limitText,
            tint: .green,
            isEnabled: canScan && checker.canAddMore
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

    private var demoCard: some View {
        ActionRow(model: .init(
            symbol: CTXSymbol.play,
            title: "Interactive Demo",
            subtitle: "See a check with sample documents",
            tint: .orange
        )) { showDemo = true }
        .padding(.horizontal, layout.horizontalPadding)
    }

    // MARK: - Footer

    private var footerSection: some View {
        VStack(spacing: 0) {
            Text(AIDisclaimerView.summary)
                .font(CTXFont.footnote)
                .foregroundStyle(CTXColor.textSecondary)
                .multilineTextAlignment(.center)

            InfoButton(model: .init(symbol: CTXSymbol.info, title: "About Context Guard", tint: .blue)) {
                showAbout = true
            }
        }
        .padding(.horizontal, layout.horizontalPadding)
    }

    private func openDebugMenuIfRequested() {
        #if DEBUG
        guard opensDebugMenu else { return }
        opensDebugMenu = false
        NotificationCenter.default.post(name: .openDebugMenu, object: nil)
        #endif
    }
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
