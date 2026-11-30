import XCTest
@testable import Haven

final class ReviewPromptPolicyTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_780_000_000)
    private func days(_ n: Double) -> Date { start.addingTimeInterval(n * 86_400) }

    func testWaitsForEnoughNotesAndDays() {
        XCTAssertFalse(ReviewPromptPolicy.shouldAsk(editedNotes: 4, firstLaunch: start, now: days(10),
                                                    lastAskedVersion: nil, currentVersion: "1.2"))
        XCTAssertFalse(ReviewPromptPolicy.shouldAsk(editedNotes: 9, firstLaunch: start, now: days(2),
                                                    lastAskedVersion: nil, currentVersion: "1.2"))
        XCTAssertTrue(ReviewPromptPolicy.shouldAsk(editedNotes: 5, firstLaunch: start, now: days(3),
                                                   lastAskedVersion: nil, currentVersion: "1.2"))
    }

    func testAsksAtMostOncePerVersion() {
        XCTAssertFalse(ReviewPromptPolicy.shouldAsk(editedNotes: 50, firstLaunch: start, now: days(30),
                                                    lastAskedVersion: "1.2", currentVersion: "1.2"))
        XCTAssertTrue(ReviewPromptPolicy.shouldAsk(editedNotes: 50, firstLaunch: start, now: days(30),
                                                   lastAskedVersion: "1.1.1", currentVersion: "1.2"))
    }

    func testPrompterCountsAndRemembersTheVersion() {
        let defaults = UserDefaults(suiteName: "ReviewPromptPolicyTests")!
        defaults.removePersistentDomain(forName: "ReviewPromptPolicyTests")
        ReviewPrompter.recordFirstLaunchIfNeeded(defaults: defaults, now: start)
        var asked = 0
        for _ in 1...4 {
            ReviewPrompter.noteEditingFinished(defaults: defaults, now: days(5), currentVersion: "1.2") { asked += 1 }
        }
        XCTAssertEqual(asked, 0)
        ReviewPrompter.noteEditingFinished(defaults: defaults, now: days(5), currentVersion: "1.2") { asked += 1 }
        XCTAssertEqual(asked, 1)
        ReviewPrompter.noteEditingFinished(defaults: defaults, now: days(6), currentVersion: "1.2") { asked += 1 }
        XCTAssertEqual(asked, 1, "not twice in one version")
        XCTAssertEqual(defaults.integer(forKey: ReviewPrompter.Key.editedNotes), 6)
    }

    func testFeedbackMailCarriesTheVersion() {
        let url = HavenLinks.feedbackMail(appVersion: "1.2", build: "9", system: "iOS 27.0.0")
        XCTAssertEqual(url.scheme, "mailto")
        XCTAssertTrue(url.absoluteString.hasPrefix("mailto:support@havennotes.app?subject=Haven%20feedback"))
        XCTAssertTrue(url.absoluteString.contains("Haven%201.2%20(9)"))
    }
}
