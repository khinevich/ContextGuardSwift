//
//  PrivacyPolicyView.swift
//  ContextGuard
//

import SwiftUI

/// The app's privacy policy, readable offline. App Review requires it inside the app
/// (guideline 5.1.1). Keep it in line with the policy page linked in App Store Connect.
struct PrivacyPolicyView: View {
    var body: some View {
        InfoPage(title: "Privacy Policy") {
            InfoSection(
                title: "No data is collected",
                text: "Context Guard does not collect, store on a server, sell or share any personal data. It has no accounts, ads, analytics or tracking."
            )
            InfoSection(
                title: "Your documents",
                text: "Imported files and scanned pages are read and checked on this device with Apple Intelligence. Their text is kept in memory only while you use the app. It is never sent to the developer or to anyone else."
            )
            InfoSection(
                title: "Camera",
                text: "The camera is used only when you tap Scan Files, to read the text on paper documents. The app does not save the pictures. You can turn off camera access at any time in Settings."
            )
            InfoSection(
                title: "Reports",
                text: "After a check, the app writes one temporary report file on this device so that you can share it. The app deletes it when you leave the result or start another check. If you close the app first, iOS removes it later. A report leaves your device only if you share it."
            )
            InfoSection(
                title: "Links",
                text: "Links in the app open websites in your browser. The privacy policies of those websites apply there."
            )

            VStack(alignment: .leading, spacing: CTXSpacing.s2) {
                InfoSection(
                    title: "Contact",
                    text: "Questions about privacy? Contact the developer, Mikhail Khinevich, on GitHub:"
                )
                Link("github.com/khinevich", destination: URL(string: "https://github.com/khinevich")!)
                    .font(CTXFont.subheadline)
                    .tint(CTXTint.blue.text)
            }

            Text("Last updated: December 22, 2026")
                .font(CTXFont.caption)
                .foregroundStyle(CTXColor.textSecondary)
        }
    }
}

#Preview("Privacy Policy") {
    NavigationStack { PrivacyPolicyView() }
}
