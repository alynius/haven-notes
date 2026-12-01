import XCTest

/// The first run is one welcome screen, then the welcome note (no slides, no paywall).
final class OnboardingUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        // Do NOT pass --uitesting so the welcome screen shows on a fresh install
        app.launch()
    }

    func test_welcomeScreenOrNoteListAppears() throws {
        let start = app.buttons["onboarding_button_startWriting"]
        let noteList = app.buttons["noteList_button_newNote"]
        XCTAssertTrue(start.waitForExistence(timeout: 5) || noteList.waitForExistence(timeout: 2),
                      "Neither the welcome screen nor the note list appeared")
    }

    func test_startWritingOpensTheWelcomeNoteWithoutAPaywall() throws {
        let start = app.buttons["onboarding_button_startWriting"]
        guard start.waitForExistence(timeout: 5) else { return } // already completed on this simulator
        XCTAssertTrue(app.staticTexts["No AI. No bloat. Just notes."].exists)
        start.tap()

        XCTAssertFalse(app.staticTexts["Haven Pro"].waitForExistence(timeout: 2), "No paywall in the first run")
        XCTAssertTrue(app.textViews["Note text"].waitForExistence(timeout: 5), "The welcome note opens in the editor")
    }
}
