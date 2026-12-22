//
//  TextRecognizerSpec.swift
//  ContextGuard-iOSTests
//

import UIKit
import Quick
import Nimble
@testable import ContextGuard_iOS

final class TextRecognizerSpec: AsyncSpec {
    override class func spec() {
        /// A white page with the text in black, like a clean scan.
        @MainActor func page(_ text: String) -> CGImage {
            let bounds = CGRect(x: 0, y: 0, width: 1000, height: 400)
            return UIGraphicsImageRenderer(bounds: bounds).image { context in
                UIColor.white.setFill()
                context.fill(bounds)
                (text as NSString).draw(
                    in: bounds.insetBy(dx: 40, dy: 40),
                    withAttributes: [.font: UIFont.systemFont(ofSize: 48), .foregroundColor: UIColor.black]
                )
            }.cgImage!
        }

        it("reads the pages in order, separated by a blank line") { @MainActor in
            let text = await TextRecognizer.text(in: [page("The library opens at nine."), page("Closed on Sunday.")])
            expect(text).to(equal("The library opens at nine.\n\nClosed on Sunday."))
        }

        it("is empty when there is no text") { @MainActor in
            await expect { await TextRecognizer.text(in: [page("")]) }.to(equal(""))
            await expect { await TextRecognizer.text(in: []) }.to(equal(""))
        }
    }
}
