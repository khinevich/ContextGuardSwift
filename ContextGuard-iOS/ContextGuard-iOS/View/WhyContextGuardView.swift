//
//  WhyContextGuardView.swift
//  ContextGuard
//

import SwiftUI

/// Why the app exists and where the idea comes from. Opened from `AboutView`.
struct WhyContextGuardView: View {
    static let title = "Why Context Guard?"
    private static let thesisURL = URL(string: "https://github.com/khinevich/Bachelor_Thesis_Khinevich")!

    var body: some View {
        InfoPage(title: Self.title) {
            VStack(alignment: .leading, spacing: CTXSpacing.s3) {
                InfoSection(title: "The problem", text: Motivation.inconsistency)
                InfoSection(text: Motivation.cognitiveLoad)
            }

            VStack(alignment: .leading, spacing: CTXSpacing.s3) {
                InfoSection(
                    title: "Where the idea comes from",
                    text: "The idea was inspired by a **scientific paper** on finding inconsistencies in programming exercises with AI. The paper was also the foundation of my **bachelor's thesis** at the Technical University of Munich."
                )
                InfoSection(text: "Contradictions are not only a problem in programming exercises. That's why I built Context Guard: it brings the same idea to everyday documents.")
                VStack(alignment: .leading, spacing: 0) {
                    InfoLink(title: "Paper: Dietrich et al., Koli Calling 2025", url: Motivation.paperURL)
                    InfoLink(title: "My bachelor's thesis on GitHub", url: Self.thesisURL)
                }
            }

            VStack(alignment: .leading, spacing: CTXSpacing.s3) {
                InfoSection(title: "Sustainability", text: Motivation.materialWaste)
                InfoSection(text: Motivation.networkEnergy)
            }

            InfoSection(title: "Accessibility", text: Motivation.accessibility)

            InfoSection(
                title: "Swift Student Challenge 2026",
                text: "Context Guard started as my submission to the **Swift Student Challenge 2026**, Apple's coding competition for students."
            )
        }
    }
}

/// Texts that `WhyContextGuardView` and the first demo step share.
enum Motivation {
    static let paperURL = URL(string: "https://dl.acm.org/doi/10.1145/3769994.3770042")!
    static let inconsistency = "An inconsistency is an unintentional contradiction where the **same entity or concept is described with conflicting facts** — across multiple documents or within a single one. For example, one letter says the school trip goes to a Science Museum, while another says it goes to a Water Park."
    static let cognitiveLoad = "Research shows that contradictions create **Extraneous Cognitive Load** (Mayer's Coherence Principle) — readers waste mental energy reconciling conflicting information instead of focusing on actual content."
    static let materialWaste = "Context Guard helps reduce **material waste** — catching contradictions before documents are printed, distributed, or published prevents recall and reprinting of flawed materials."
    static let networkEnergy = "Unlike cloud AI tools, this app uses **zero network energy**: no servers, no data centers, no transmission costs. Every check runs locally on your device."
    static let accessibility = "Contradictions in educational materials create **cognitive barriers** that disproportionately affect learners with disabilities, who may struggle more to reconcile conflicting information. By surfacing inconsistencies automatically, Context Guard helps educators create more **accessible, inclusive materials** for all learners."
}

#Preview("Why Context Guard?") {
    NavigationStack { WhyContextGuardView() }
}
