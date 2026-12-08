import XCTest
@testable import SwiftSMTP

// Text sent inside SMTP DATA must use CRLF line breaks and dot-stuffing
// (RFC 5321 §2.3.8, §4.5.2). Postfix rejects bare LF with
// "521 5.5.2 Error: bare <LF> received".
final class TestSMTPWireFormat: XCTestCase {
    func testBareLFBecomesCRLF() {
        XCTAssertEqual("a\nb\nc".smtpWireFormat, "a\r\nb\r\nc")
    }

    func testExistingCRLFUnchanged() {
        XCTAssertEqual("a\r\nb\r\n".smtpWireFormat, "a\r\nb\r\n")
    }

    func testBareCRBecomesCRLF() {
        XCTAssertEqual("a\rb".smtpWireFormat, "a\r\nb")
    }

    func testMixedLineEndings() {
        XCTAssertEqual("a\r\nb\nc\rd".smtpWireFormat, "a\r\nb\r\nc\r\nd")
    }

    func testLeadingDotIsStuffed() {
        XCTAssertEqual(".hidden\nok\n.\n..x".smtpWireFormat, "..hidden\r\nok\r\n..\r\n...x")
    }

    func testDotInsideLineUntouched() {
        XCTAssertEqual("a.b\nc.".smtpWireFormat, "a.b\r\nc.")
    }

    func testPGPArmorHasNoBareLF() {
        let armor = "-----BEGIN PGP MESSAGE-----\n\nhQEMA1234\n=abcd\n-----END PGP MESSAGE-----\n"
        let wire = armor.smtpWireFormat
        XCTAssertFalse(wire.replacingOccurrences(of: "\r\n", with: "").contains("\n"))
        XCTAssertEqual(wire, armor.replacingOccurrences(of: "\n", with: "\r\n"))
    }
}
