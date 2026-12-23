//
//  AboutView.swift
//  ContextGuard
//

import SwiftUI

/// Everything about the app that isn't needed for a check: its motivation, the AI, privacy, the developer,
/// the source code and the version.
struct AboutView: View {
    /// Called after five taps on the version. Debug builds only.
    var onDebugMenu: () -> Void = {}

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink { OnDeviceAIView() } label: {
                        label("On-device AI", symbol: CTXSymbol.onDeviceAI, tint: .blue)
                    }
                    NavigationLink { AIDisclaimerView() } label: {
                        label("AI Disclaimer", symbol: CTXSymbol.warningFilled, tint: .orange)
                    }
                    NavigationLink { PrivacyPolicyView() } label: {
                        label("Privacy Policy", symbol: CTXSymbol.lock, tint: .green)
                    }
                }

                Section {
                    NavigationLink { WhyContextGuardView() } label: {
                        label(WhyContextGuardView.title, symbol: CTXSymbol.question, tint: .indigo)
                    }
                    link("LinkedIn", symbol: CTXSymbol.person, url: "https://www.linkedin.com/in/mikhail-khinevich-a56399219/")
                    link("GitHub", symbol: CTXSymbol.code, url: "https://github.com/khinevich")
                } header: {
                    Text("Created by Mikhail Khinevich")
                        .foregroundStyle(CTXColor.textSecondary)
                }

                Section {
                    link("Source Code on GitHub", symbol: CTXSymbol.code, url: "https://github.com/khinevich/ContextGuardSwift")
                } header: {
                    Text("Project")
                        .foregroundStyle(CTXColor.textSecondary)
                } footer: {
                    VersionLabel(onDebugMenu: onDebugMenu)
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
}

#Preview("About") {
    AboutView()
}
