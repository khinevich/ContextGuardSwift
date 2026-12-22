//
//  ContextSizeSpec.swift
//  ContextGuard-iOSTests
//

import Quick
import Nimble
@testable import ContextGuard_iOS

final class ContextSizeSpec: AsyncSpec {
    override class func spec() {
        it("asks again while the system still reports 0") { @MainActor in
            var answers = [0, 0, 8192]
            let size = await ContextSize.current(read: { answers.removeFirst() }, retryDelay: .milliseconds(1))
            expect(size).to(equal(8192))
        }

        it("is unknown when the system never reports a size") { @MainActor in
            let size = await ContextSize.current(read: { 0 }, retryDelay: .milliseconds(1))
            expect(size).to(beNil())
        }
    }
}
