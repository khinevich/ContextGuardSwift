//
//  AISetupView.swift
//  ContextGuard
//

import SwiftUI

/// Shown instead of the import and scan cards while the on-device AI can't be used.
struct AISetupView: View {
    let problem: AIProblem

    @Environment(\.openURL) private var openURL

    var body: some View {
        SetupGuide(model: .init(problem: problem)) {
            // iOS has no public link to the Apple Intelligence section: this opens the app's own page.
            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
        } onLinkTap: {
            openURL(AIProblem.supportURL)
        }
    }
}

#Preview("AI Setup") {
    ScrollView {
        VStack(spacing: CTXSpacing.s8) {
            ForEach(AIProblem.allCases, id: \.self) { AISetupView(problem: $0) }
        }
        .padding(CTXSpacing.s5)
    }
}
