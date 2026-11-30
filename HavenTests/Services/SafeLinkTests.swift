import XCTest
@testable import Haven

final class SafeLinkTests: XCTestCase {
    func testOnlyWebAndMailLinksOpen() {
        for allowed in ["https://havennotes.app", "http://example.com/a", "mailto:support@havennotes.app", "HTTPS://EXAMPLE.COM"] {
            XCTAssertTrue(SafeLink.isAllowed(URL(string: allowed)!), allowed)
        }
        for blocked in ["file:///etc/passwd", "smb://server/share", "shortcuts://run-shortcut?name=x", "javascript:alert(1)", "tel:123", "haven-other://x"] {
            XCTAssertFalse(SafeLink.isAllowed(URL(string: blocked)!), blocked)
        }
    }

    func testTitlesCannotBreakOutOfTheLink() {
        XCTAssertEqual(SafeLink.cleanTitle("x](file:///etc) ["), "x file:///etc")
        XCTAssertEqual(SafeLink.cleanTitle("Line one\nLine  two"), "Line one Line two")
        XCTAssertEqual(SafeLink.cleanTitle("Plain title"), "Plain title")
    }
}
