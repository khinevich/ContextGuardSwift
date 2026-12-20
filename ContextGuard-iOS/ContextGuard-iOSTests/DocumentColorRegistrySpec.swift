//
//  DocumentColorRegistrySpec.swift
//  ContextGuard-iOSTests
//

import SwiftUI
import Quick
import Nimble
@testable import ContextGuard_iOS

final class DocumentColorRegistrySpec: QuickSpec {
    override class func spec() {
        let palette = DocumentColorRegistry.palette

        it("gives documents palette colors in order") {
            let titles = ["a.txt", "b.txt", "c.txt"]
            expect(titles.map { DocumentColorRegistry.color(for: $0, among: titles) })
                .to(equal(Array(palette.prefix(3))))
        }

        it("ignores duplicate titles when counting") {
            let titles = ["a.txt", "a.txt", "b.txt"]
            expect(DocumentColorRegistry.color(for: "b.txt", among: titles)).to(equal(palette[1]))
        }

        it("uses gray for a title that isn't loaded") {
            expect(DocumentColorRegistry.color(for: "other.txt", among: ["a.txt"])).to(equal(.gray))
        }
    }
}
