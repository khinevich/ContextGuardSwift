import SwiftUI
internal import UniformTypeIdentifiers

struct ContentView: View {
    @State private var checker = ConsistencyChecker()
    @State private var showFileImporter = false
    @State private var showScanner = false
    @State private var isReadingScan = false
    /// What the scanner returned. Handled once the scanner is closed, because an alert
    /// can't be shown while it is still closing.
    @State private var scanResult: Result<[CGImage], any Error>?
    @State private var showDemo = false
    /// What to open once the demo is closed.
    @State private var demoExit: DemoFlowView.Exit?

    /// Files that were not imported (over the limit or unreadable), shown in one alert.
    @State private var importProblems: [String] = []
    @State private var showImportProblems = false

    var body: some View {
        NavigationStack {
            Group {
                switch checker.state {
                case .idle:
                    HomeView(
                        checker: checker,
                        showFileImporter: $showFileImporter,
                        showScanner: $showScanner,
                        showDemo: $showDemo
                    )
                case .analyzing:
                    centered {
                        AnalysisProgress(model: .init(documents: checker.documents, progress: checker.progress)) {
                            withAnimation { checker.cancelCheck() }
                        }
                        .padding(.horizontal, CTXSpacing.s6)
                    }
                case .completed:
                    ResultsView(checker: checker)
                case .failed(let failure):
                    centered {
                        StatusMessage(model: .failure(failure)) {
                            withAnimation { checker.returnToDocuments() }
                        }
                        .padding(.horizontal, CTXSpacing.s8)
                    }
                }
            }
            .navigationTitle(checker.state == .completed ? "Results" : "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(checker.state == .completed ? .visible : .hidden, for: .navigationBar)
            .toolbar {
                if checker.state == .completed {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Back to Documents", systemImage: CTXSymbol.back) {
                            withAnimation { checker.returnToDocuments() }
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        if let fileURL = checker.reportURL {
                            ShareLink(
                                item: fileURL,
                                preview: SharePreview("Context Guard Report", image: Image(systemName: "doc.text"))
                            )
                        }
                    }
                }
            }
        }
        // MARK: - File Importer
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: [.plainText, .pdf],
            allowsMultipleSelection: checker.remainingSlots > 1
        ) { result in
            var problems: [String] = []
            switch result {
            case .success(let urls):
                problems = checker.importFiles(from: urls)
            case .failure(let error):
                problems = [error.localizedDescription]
            }
            reportImportProblems(problems)
        }
        // MARK: - Scanner
        .fullScreenCover(isPresented: $showScanner, onDismiss: handleScanResult) {
            DocumentScannerView(
                onScan: { pages in
                    scanResult = .success(pages)
                    showScanner = false
                },
                onCancel: {
                    showScanner = false
                },
                onError: { error in
                    scanResult = .failure(error)
                    showScanner = false
                }
            )
        }
        // MARK: - Demo
        .fullScreenCover(isPresented: $showDemo, onDismiss: handleDemoExit) {
            DemoFlowView(canAddMore: checker.canAddMore) { exit in
                demoExit = exit
                showDemo = false
            }
        }
        // The scan needs a free slot when it is done, so nothing else can be started meanwhile.
        .disabled(isReadingScan)
        .overlay {
            if isReadingScan {
                ProgressView("Reading scanned text…")
                    .padding(CTXSpacing.s6)
                    .background(.regularMaterial, in: CTXRadius.shape(CTXRadius.lg))
            }
        }
        // MARK: - Import Problems Alert
        .alert("Some Files Were Not Imported", isPresented: $showImportProblems) {
            Button("OK") {}
        } message: {
            Text(importProblems.joined(separator: "\n\n"))
        }
    }

    /// Centers the content, but scrolls when it doesn't fit (large text, landscape),
    /// so its button can always be reached.
    private func centered(@ViewBuilder _ content: () -> some View) -> some View {
        ScrollView { content() }
            .defaultScrollAnchor(.center, for: .alignment)
            .scrollBounceBehavior(.basedOnSize)
    }

    private func handleDemoExit() {
        defer { demoExit = nil }
        switch demoExit {
        case .importFiles: showFileImporter = true
        case .scan: showScanner = true
        case nil: break
        }
    }

    private func handleScanResult() {
        defer { scanResult = nil }
        switch scanResult {
        case .success(let pages): readScannedText(from: pages)
        case .failure(let error): reportImportProblems(["The scan failed. \(error.localizedDescription)"])
        case nil: break   // cancelled
        }
    }

    private func readScannedText(from pages: [CGImage]) {
        isReadingScan = true
        Task {
            let text = await TextRecognizer.text(in: pages)
            isReadingScan = false
            if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                reportImportProblems(["Scanned document: no text was recognized. Try again with the page flat and well lit."])
            } else {
                checker.addDocument(Document(id: UUID(), title: "Scanned Document", content: text))
            }
        }
    }

    private func reportImportProblems(_ problems: [String]) {
        guard !problems.isEmpty else { return }
        importProblems = problems
        showImportProblems = true
    }
}

#Preview("Content View") {
    ContentView()
}
