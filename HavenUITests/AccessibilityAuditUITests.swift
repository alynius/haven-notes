import XCTest

/// Runs Apple's automated accessibility audit (contrast, Dynamic Type clipping, element labels, hit
/// areas, traits) on Haven's main screens. ops/a11y-app.md records the results and what's accepted.
final class AccessibilityAuditUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = true
        app = XCUIApplication.launchForTesting()
    }

    /// Runs the audit and prints each issue with its element, so the log says what to fix.
    private func audit() throws {
        try app.performAccessibilityAudit { issue in
            let element = issue.element.map { "\($0.elementType.rawValue) id=\($0.identifier) label=\($0.label)" } ?? "none"
            print("AUDIT \(self.name): \(issue.compactDescription) | \(element)")
            return false
        }
    }

    func test_audit_noteList() throws {
        XCTAssertTrue(app.buttons["noteList_button_settings"].waitForExistence(timeout: 10))
        try audit()
    }

    func test_audit_settings() throws {
        app.buttons["noteList_button_settings"].waitAndTap(timeout: 10)
        XCTAssertTrue(app.buttons["settings_button_exportNotes"].waitForExistence(timeout: 5))
        try audit()
    }

    func test_audit_newNoteEditor() throws {
        app.buttons["noteList_button_newNote"].waitAndTap(timeout: 10)
        sleep(1)
        try audit()
    }

    func test_audit_search() throws {
        app.buttons["noteList_button_search"].waitAndTap(timeout: 10)
        sleep(1)
        try audit()
    }

    func test_audit_graph() throws {
        app.buttons["noteList_button_graph"].waitAndTap(timeout: 10)
        sleep(1)
        try audit()
    }
}
