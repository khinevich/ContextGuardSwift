import CoreGraphics

enum CTXSize {
    /// 44: smallest tap target.
    static let tap: CGFloat = 44
    /// 30: label of an inline button. The system style adds 7 above and below, which makes 44.
    static let inlineButtonLabel: CGFloat = 30
    /// 14: space above and below the label of a large button.
    static let largeButtonPadding: CGFloat = 14
    /// 32: square behind a symbol.
    static let iconTile: CGFloat = 32
    /// 28: column of the symbol in an `InfoCard`.
    static let infoSymbolColumn: CGFloat = 28
    /// 28: space above and below the content of an `ActionCard`.
    static let actionCardPadding: CGFloat = 28
    /// 32: symbol of an `ActionCard`.
    static let actionSymbol: CGFloat = 32
    /// 3: colored line before a quote.
    static let quoteBar: CGFloat = 3
    /// 8: colored dot before a document name.
    static let legendDot: CGFloat = 8
    /// 4: one step in a `StepProgress`.
    static let stepBar: CGFloat = 4
    /// 420: widest card with the steps of a check.
    static let stepsWidth: CGFloat = 420
    /// 340: list next to the open contradiction on iPad.
    static let resultsList: CGFloat = 340
    /// 280: narrowest passage before the two move below each other.
    static let passageWidth: CGFloat = 280
    /// 88: app icon on Home and at the start of the demo.
    static let appIcon: CGFloat = 88
    /// 48: symbol of a `StatusMessage`.
    static let statusSymbol: CGFloat = 48
    /// 56: symbol of the last demo step and of a `SetupGuide`.
    static let heroSymbol: CGFloat = 56
    /// 80: smallest document row on iPad.
    static let documentRowRegular: CGFloat = 80
    /// 140: document in the iPad grid.
    static let gridItem: CGFloat = 140
    static let pageSmall = CGSize(width: 44, height: 56)
    static let pageLarge = CGSize(width: 120, height: 160)
    /// 16: folded corner of a large page.
    static let pageFold: CGFloat = 16
}
