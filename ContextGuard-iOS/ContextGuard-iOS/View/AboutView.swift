//
//  AboutView.swift
//  ContextGuard
//

import SwiftUI

/// Everything about the app that isn't needed for a check: the AI, privacy, the developer and the version.
struct AboutView: View {
    /// Called after five taps on the version. Debug builds only.
    var onDebugMenu: () -> Void = {}

    @Environment(\.dismiss) private var dismiss

    #if DEBUG
    @State private var versionTaps = 0
    @State private var lastVersionTap = Date.distantPast
    #endif

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink { OnDeviceAIView() } label: {
                        label("On-device AI", symbol: CTXSymbol.info, tint: .blue)
                    }
                    NavigationLink { AIDisclaimerView() } label: {
                        label("AI Disclaimer", symbol: CTXSymbol.warningFilled, tint: .orange)
                    }
                    NavigationLink { PrivacyPolicyView() } label: {
                        label("Privacy Policy", symbol: CTXSymbol.lock, tint: .green)
                    }
                }

                Section {
                    link("LinkedIn", symbol: CTXSymbol.person, url: "https://www.linkedin.com/in/mikhail-khinevich-a56399219/")
                    link("GitHub", symbol: CTXSymbol.code, url: "https://github.com/khinevich")
                } header: {
                    Text("Created by Mikhail Khinevich")
                        .foregroundStyle(CTXColor.textSecondary)
                } footer: {
                    version
                }
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func label(_ title: String, symbol: String, tint: CTXTint) -> some View {
        Label {
            Text(title)
                .foregroundStyle(CTXColor.textPrimary)
        } icon: {
            Image(systemName: symbol)
                .foregroundStyle(tint.color)
        }
    }

    private func link(_ title: String, symbol: String, url: String) -> some View {
        Link(destination: URL(string: url)!) {
            HStack {
                label(title, symbol: symbol, tint: .gray)
                Spacer()
                Image(systemName: CTXSymbol.external)
                    .font(CTXFont.caption)
                    .foregroundStyle(CTXColor.textTertiary)
                    .accessibilityHidden(true)
            }
        }
    }

    // MARK: - Version

    /// "Version 2.1 (1)", read from the bundle. In Debug builds, five taps open the debug menu.
    private var version: some View {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"

        return Text("Version \(version) (\(build))")
            .font(CTXFont.caption)
            .foregroundStyle(CTXColor.textSecondary)
            .frame(maxWidth: .infinity, minHeight: CTXSize.tap)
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
            onDebugMenu()
        }
    }
    #endif
}

#Preview("About") {
    AboutView()
}
