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
    /// Each test waits for its screen to settle first (the push animation, the keyboard, the graph
    /// layout): audited mid-animation, steady text was reported as clipped, low-contrast or
    /// uncovered and the results changed from run to run (1 Dec 2026).
    private func audit() throws {
        try app.performAccessibilityAudit { issue in
            let element = issue.element.map { "\($0.elementType.rawValue) id=\($0.identifier) label=\($0.label)" } ?? "none"
            if let reason = Self.acceptedReason(for: issue) {
                print("AUDIT ACCEPTED \(self.name): \(issue.compactDescription) | \(element) | \(reason)")
                return true
            }
            print("AUDIT \(self.name): \(issue.compactDescription) | \(element) | \(issue.detailedDescription)")
            return false
        }
    }

    /// Issues checked by hand and accepted (ops/a11y-app.md), matched by type and exact text.
    private static func acceptedReason(for issue: XCUIAccessibilityAuditIssue) -> String? {
        guard issue.auditType == .dynamicType, let label = issue.element?.label else { return nil }
        // Both grow with the text size: checked at the largest accessibility size on iOS 27,
        // 1 Dec 2026. The audit can't resize these List header and footer views in place.
        if label == "Help" { return "Settings' Help header scales (checked by hand)" }
        if label.hasPrefix("Export saves every note") { return "Settings' Export footer scales (checked by hand)" }
        return nil
    }

    func test_audit_noteList() throws {
        XCTAssertTrue(app.buttons["noteList_button_settings"].waitForExistence(timeout: 10))
        sleep(2)
        try audit()
    }

    func test_audit_settings() throws {
        app.buttons["noteList_button_settings"].waitAndTap(timeout: 10)
        XCTAssertTrue(app.buttons["settings_button_exportNotes"].waitForExistence(timeout: 5))
        try audit()
    }

    func test_audit_newNoteEditor() throws {
        app.buttons["noteList_button_newNote"].waitAndTap(timeout: 10)
        // Audit the note without the keyboard: with it up, "Tags" and "Tasks" sit behind its
        // translucent background and were measured against that, not the page (1 Dec 2026).
        app.buttons["noteEditor_button_dismissKeyboard"].waitAndTap(timeout: 5)
        sleep(2)
        try audit()
    }

    func test_audit_search() throws {
        app.buttons["noteList_button_search"].waitAndTap(timeout: 10)
        sleep(1)
        try audit()
    }

    func test_audit_graph() throws {
        app.buttons["noteList_button_graph"].waitAndTap(timeout: 10)
        sleep(4) // the layout runs for 2.5 s and the camera follows it
        try audit()
    }
}
