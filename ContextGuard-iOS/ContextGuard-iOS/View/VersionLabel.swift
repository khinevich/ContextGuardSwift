//
//  VersionLabel.swift
//  ContextGuard
//

import SwiftUI

/// "Version 3.0 (1)", read from the bundle. Used at the bottom of Home and of About.
/// In Debug builds, five taps open the debug menu.
struct VersionLabel: View {
    /// Called after five taps. Debug builds only.
    var onDebugMenu: () -> Void = {}

    #if DEBUG
    @State private var taps = 0
    @State private var lastTap = Date.distantPast
    #endif

    var body: some View {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"

        Text("Version \(version) (\(build))")
            .font(CTXFont.caption)
            .foregroundStyle(CTXColor.textSecondary)
            .frame(maxWidth: .infinity, minHeight: CTXSize.tap)
            .contentShape(Rectangle())
            #if DEBUG
            .onTapGesture(perform: countTap)
            #endif
            .accessibilityLabel("Version \(version), build \(build)")
    }

    #if DEBUG
    /// Five taps, each within a second of the last, open the debug menu.
    private func countTap() {
        let now = Date.now
        taps = now.timeIntervalSince(lastTap) < 1 ? taps + 1 : 1
        lastTap = now
        if taps >= 5 {
            taps = 0
            onDebugMenu()
        }
    }
    #endif
}

#Preview("Version") {
    VersionLabel()
}
