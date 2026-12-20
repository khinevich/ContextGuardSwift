//
//  AnalyzingView.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 27.02.26.
//

import SwiftUI

/// Progress screen shown while documents are analyzed.
/// Used full-screen by `ContentView` and inside the demo's scroll view;
/// the spacers expand on a full screen and collapse to 40 pt in a scroll view.
struct AnalyzingView: View {
    let documents: [Document]
    /// Shows a Cancel button when set (the demo's simulated analysis has none).
    var onCancel: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 40)

            ProgressView()
                .controlSize(.large)

            Text("Analyzing ^[\(documents.count) document](inflect: true)…")
                .font(.title2.weight(.medium))

            Text("The on-device AI is cross-referencing your documents for contradictions.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            VStack(spacing: 8) {
                ForEach(documents) { doc in
                    HStack(spacing: 8) {
                        Image(systemName: "doc.text.fill")
                            .foregroundStyle(.blue)
                            .font(.caption)
                            .accessibilityHidden(true)

                        Text(doc.title)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.top, 16)

            if let onCancel {
                Button("Cancel", role: .cancel, action: onCancel)
                    .buttonStyle(.bordered)
                    .padding(.top, 8)
            }

            Spacer(minLength: 40)
        }
        .padding(.horizontal, 24)
    }
}

#Preview("Analyzing") {
    NavigationStack {
        AnalyzingView(documents: [
            Document(id: UUID(), title: "DocA_Penguins.txt", content: ""),
            Document(id: UUID(), title: "DocB_Penguins.txt", content: "")
        ])
        .navigationTitle("Context Guard")
    }
}
