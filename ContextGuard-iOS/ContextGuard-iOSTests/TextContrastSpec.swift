//
//  TextContrastSpec.swift
//  ContextGuard-iOSTests
//

import SwiftUI
import Quick
import Nimble
@testable import ContextGuard_iOS

final class TextContrastSpec: QuickSpec {
    override class func spec() {
        let tints: [CTXTint] = [.blue, .green, .orange, .purple, .indigo, .teal, .leaf, .red, .gold, .gray]
            + CTXColor.documents.indices.map(CTXTint.document)

        for style in [UIUserInterfaceStyle.light, .dark] {
            let mode = style == .light ? "light" : "dark"
            // What `ctxCard()` looks like on the page, measured from screenshots.
            let card = rgb(CTXColor.adaptive(light: 0xF5F5F5, dark: 0x1F1F1F), style)
            let page = rgb(CTXColor.page, style)

            it("keeps tinted words readable in \(mode) mode") {
                for tint in tints {
                    let text = rgb(tint.text, style)
                    let badge = blend(rgb(tint.color, style), alpha: CTXOpacity.badge, over: card)
                    for background in [page, card, badge] {
                        expect(contrast(text, background)).to(beGreaterThanOrEqualTo(4.5), description: "\(tint)")
                    }
                }
            }

            it("keeps secondary text readable in \(mode) mode") {
                let color = UIColor(CTXColor.textSecondary).resolvedColor(with: .init(userInterfaceStyle: style))
                for background in [page, card] {
                    let text = blend(rgb(CTXColor.textSecondary, style), alpha: color.cgColor.alpha, over: background)
                    expect(contrast(text, background)).to(beGreaterThanOrEqualTo(4.5))
                }
            }
        }
    }

    private static func rgb(_ color: Color, _ style: UIUserInterfaceStyle) -> [CGFloat] {
        var (r, g, b, a): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        UIColor(color).resolvedColor(with: .init(userInterfaceStyle: style)).getRed(&r, green: &g, blue: &b, alpha: &a)
        return [r, g, b]
    }

    private static func blend(_ top: [CGFloat], alpha: CGFloat, over bottom: [CGFloat]) -> [CGFloat] {
        zip(top, bottom).map { $0 * alpha + $1 * (1 - alpha) }
    }

    /// Contrast ratio as WCAG 2 defines it.
    private static func contrast(_ first: [CGFloat], _ second: [CGFloat]) -> CGFloat {
        let (a, b) = (luminance(first), luminance(second))
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    private static func luminance(_ color: [CGFloat]) -> CGFloat {
        let linear = color.map { $0 <= 0.03928 ? $0 / 12.92 : pow(($0 + 0.055) / 1.055, 2.4) }
        return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]
    }
}
