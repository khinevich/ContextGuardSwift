//
//  ImportSpec.swift
//  ContextGuard-iOSTests
//

import Foundation
import Quick
import Nimble
@testable import ContextGuard_iOS

final class ImportSpec: QuickSpec {
    override class func spec() {
        var checker: ConsistencyChecker!
        var folder: URL!

        beforeEach {
            checker = ConsistencyChecker()
            folder = makeTemporaryFolder()
        }
        afterEach { try? FileManager.default.removeItem(at: folder) }

        func write(_ name: String, _ data: Data) -> URL {
            let url = folder.appendingPathComponent(name)
            try? data.write(to: url)
            return url
        }

        it("reads a UTF-8 text file") {
            let url = write("Notes.txt", Data("Café opens at 9.\nClosed on Sunday.".utf8))
            expect(checker.importFiles(from: [url])).to(beEmpty())
            expect(checker.documents.first?.title).to(equal("Notes.txt"))
            expect(checker.documents.first?.content).to(contain("Café"))
        }

        it("reads a Windows-1252 text file") {
            let url = write("Windows note.txt", "Café – 5 €".data(using: .windowsCP1252)!)
            expect(checker.importFiles(from: [url])).to(beEmpty())
            expect(checker.documents.first?.content).to(equal("Café – 5 €"))
        }

        it("reads a UTF-16 text file") {
            let url = write("Exported.txt", "Café opens at 9.".data(using: .utf16)!)
            expect(checker.importFiles(from: [url])).to(beEmpty())
            expect(checker.documents.first?.content).to(equal("Café opens at 9."))
        }

        it("reports a damaged PDF") {
            let url = write("Broken.pdf", Data("not a pdf".utf8))
            expect(checker.importFiles(from: [url])).to(equal(["Broken.pdf: the text could not be read."]))
        }

        it("reads the text of a PDF") {
            let url = writePDF(named: "Guide.pdf", in: folder, text: "The library opens at 9 AM.")
            expect(checker.importFiles(from: [url])).to(beEmpty())
            expect(checker.documents.first?.content).to(contain("library opens at 9 AM"))
        }

        it("reports a PDF without selectable text and doesn't add it") {
            let url = writePDF(named: "Scan.pdf", in: folder, text: nil)
            let problems = checker.importFiles(from: [url])
            expect(checker.documents).to(beEmpty())
            expect(problems).to(haveCount(1))
            expect(problems.first).to(contain("Scan.pdf", "no selectable text", "Scan Files"))
        }

        it("reports a password-protected PDF as such") {
            let url = writePDF(named: "Locked.pdf", in: folder, text: "Secret.", password: "1234")
            expect(checker.importFiles(from: [url])).to(equal(["Locked.pdf: the PDF is password-protected."]))
            expect(checker.documents).to(beEmpty())
        }

        it("reports a text file with only blank lines and doesn't add it") {
            let url = write("Blank.txt", Data(" \n\n\t\n".utf8))
            expect(checker.importFiles(from: [url])).to(equal(["Blank.txt: the file has no text."]))
            expect(checker.documents).to(beEmpty())
        }

        it("reports a file that can't be read and keeps the slot free") {
            let missing = folder.appendingPathComponent("Missing.txt")
            let good = write("Good.txt", Data("Fine.".utf8))
            let problems = checker.importFiles(from: [missing, good])
            expect(problems).to(equal(["Missing.txt: the text could not be read."]))
            expect(checker.documents.map(\.title)).to(equal(["Good.txt"]))
        }

        it("imports up to the limit and reports the rest in one message") {
            let urls = (1...5).map { write("\($0).txt", Data("Doc \($0).".utf8)) }
            let problems = checker.importFiles(from: urls)
            expect(checker.documents).to(haveCount(ConsistencyChecker.maxDocuments))
            expect(problems).to(haveCount(1))
            expect(problems.first).to(beginWith("2 files not imported"))
        }

        it("uses the singular for one file over the limit") {
            let urls = (1...4).map { write("\($0).txt", Data("Doc \($0).".utf8)) }
            expect(checker.importFiles(from: urls).first).to(beginWith("1 file not imported"))
        }
    }
}
