import SwiftUI
import VisionKit

/// The two ways to add documents. On Home and at the end of the demo.
struct ImportCards: View {
    let canAddMore: Bool
    let onImport: () -> Void
    let onScan: () -> Void

    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let spacing = AppLayout.current(for: sizeClass).cardSpacing
        // Half an iPhone's width is too narrow for the accessibility text sizes.
        if sizeClass == .compact && typeSize.isAccessibilitySize {
            VStack(spacing: spacing) { cards }
        } else {
            HStack(spacing: spacing) { cards }
                .fixedSize(horizontal: false, vertical: true)   // both as tall as the taller one
        }
    }

    @ViewBuilder
    private var cards: some View {
        let limitText = "Limit reached (\(ConsistencyChecker.maxDocuments) docs)"
        // False without a document camera, e.g. when the iPad app runs on a Mac.
        let canScan = VNDocumentCameraViewController.isSupported

        ActionCard(model: .init(
            symbol: CTXSymbol.importFiles,
            title: "Import Files",
            subtitle: canAddMore ? "Select .txt or .pdf" : limitText,
            tint: .blue,
            isEnabled: canAddMore
        ), onTap: onImport)

        ActionCard(model: .init(
            symbol: CTXSymbol.scan,
            title: "Scan Files",
            subtitle: !canScan ? "Not available on this device" : canAddMore ? "Use iPhone/iPad camera" : limitText,
            tint: .green,
            isEnabled: canScan && canAddMore
        ), onTap: onScan)
    }
}

/// Tells users that their documents stay on the device. Below the `ImportCards`.
struct PrivacyNote: View {
    var body: some View {
        InfoCard(model: .init(
            symbol: CTXSymbol.lock,
            tint: .blue,
            paragraphs: [.detail("The check runs on this device. Your documents never leave your iPhone or iPad.")],
            style: .compact
        ))
    }
}
