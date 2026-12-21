import SwiftUI
internal import UniformTypeIdentifiers

struct ContentView: View {
    @State private var checker = ConsistencyChecker()
    @State private var showFileImporter = false
    @State private var showScanner = false
    @State private var isReadingScan = false
    @State private var showDemo = false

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
                    AnalysisProgress(model: .init(documents: checker.documents, canCancel: true)) {
                        withAnimation { checker.cancelCheck() }
                    }
                    .padding(.horizontal, CTXSpacing.s6)
                    .frame(maxHeight: .infinity)
                case .completed:
                    ResultsView(checker: checker)
                case .failed(let message):
                    StatusMessage(model: .failure(message)) {
                        withAnimation { checker.returnToDocuments() }
                    }
                    .padding(.horizontal, CTXSpacing.s8)
                    .frame(maxHeight: .infinity)
                }
            }
            .navigationTitle(checker.state == .idle ? "" : "Context Guard")
            .toolbar(checker.state == .idle ? .hidden : .visible, for: .navigationBar)
            .toolbar {
                if checker.state != .idle && checker.state != .analyzing {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Reset") {
                            withAnimation { checker.clear() }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.accentColor)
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
        .fullScreenCover(isPresented: $showScanner) {
            DocumentScannerView(
                onScan: { pages in
                    showScanner = false
                    readScannedText(from: pages)
                },
                onCancel: {
                    showScanner = false
                }
            )
        }
        // MARK: - Demo
        .fullScreenCover(isPresented: $showDemo) {
            DemoFlowView()
        }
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
