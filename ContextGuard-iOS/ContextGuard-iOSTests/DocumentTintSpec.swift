//
//  DocumentTintSpec.swift
//  ContextGuard-iOSTests
//

import SwiftUI
import Quick
import Nimble
@testable import ContextGuard_iOS

final class DocumentTintSpec: QuickSpec {
    override class func spec() {
        it("numbers documents in order") {
            let titles = ["a.txt", "b.txt", "c.txt"]
            expect(titles.map { DocumentTint.tint(for: $0, among: titles) })
                .to(equal([.document(0), .document(1), .document(2)]))
        }

        it("ignores duplicate titles when counting") {
            expect(DocumentTint.tint(for: "b.txt", among: ["a.txt", "a.txt", "b.txt"])).to(equal(.document(1)))
        }

        it("uses gray for a title that isn't loaded") {
            expect(DocumentTint.tint(for: "other.txt", among: ["a.txt"])).to(equal(.gray))
        }

        it("starts over when there are more documents than colors") {
            let count = CTXColor.documents.count
            expect(CTXTint.document(count).color).to(equal(CTXTint.document(0).color))
            expect(CTXTint.document(1).color).toNot(equal(CTXTint.document(0).color))
        }
    }
}
