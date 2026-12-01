import XCTest

extension XCUIApplication {
    /// `pro`: start as a Haven Pro subscriber (debug builds only), for the Sync and Encryption screens.
    static func launchForTesting(pro: Bool = false) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = pro ? ["--uitesting", "--uitesting-pro"] : ["--uitesting"]
        app.launch()
        return app
    }
}

extension XCUIElement {
    func waitAndTap(timeout: TimeInterval = 5, file: StaticString = #file, line: UInt = #line) {
        XCTAssertTrue(waitForExistence(timeout: timeout), "Element \(identifier) did not appear", file: file, line: line)
        tap()
    }
}

func scrollToElement(_ element: XCUIElement, in scrollView: XCUIElement, maxSwipes: Int = 5) {
    var swipes = 0
    while !element.isHittable && swipes < maxSwipes {
        scrollView.swipeUp()
        swipes += 1
    }
}
